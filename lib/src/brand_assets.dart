// Pure Dart, without dart:ui: the generator runs under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'brand.dart';

/// The app folder the generator owns: emptied and refilled with the chosen
/// brand's logos, icons, splash images and fonts on every run.
const String brandAssetsDir = 'assets/brand';

/// The family name of the title font, the same for every brand.
const String titleFontFamily = 'BrandTitle';

/// The family name of the body font, the same for every brand.
const String bodyFontFamily = 'BrandBody';

const _fontsBegin = '# BEGIN brand_design_system fonts';
const _fontsEnd = '# END brand_design_system fonts';

const _yamlHeader = '# Written by `dart run brand_design_system:generate`';

// Only image extensions, and no dot before the name: `.loading_logo.hidden` in
// CSS and `loading_logo.remove()` in a script are not the file.
final _loadingLogoName = RegExp(
  r'(?<![\w.-])loading_logo\.(png|jpe?g|webp|svg|gif|avif|apng|bmp|ico)\b',
  caseSensitive: false,
);

final _percentCode = RegExp('%([0-9a-fA-F]{2})');

/// [html], read as Latin-1, with the loading logo it names changed to [name]. A
/// file of the same name on another host, in the `assets` folder that Flutter
/// adds in the build, or in a subfolder of [web], is not the brand's.
String _nameLoadingLogo(String html, String name, {required String web}) =>
    html.replaceAllMapped(_loadingLogoName, (match) {
      var start = match.start;
      while (start > 0 && !' \t\r\n"\'`()<>=,'.contains(html[start - 1])) {
        start--;
      }
      final bytes = html
          .substring(start, match.start)
          .replaceAllMapped(
            _percentCode,
            (code) => String.fromCharCode(int.parse(code[1]!, radix: 16)),
          );
      final path = utf8.decode(latin1.encode(bytes), allowMalformed: true);
      final folders = path.split('/').where((s) => s.isNotEmpty && s != '.');
      final other =
          path.contains('//') ||
          folders.contains('assets') ||
          folders.isNotEmpty &&
              File('$web/${folders.join('/')}/${match[0]}').existsSync();
      return other ? match[0]! : name;
    });

/// [rgb] as `RRGGBB`.
String hexColor(int rgb) => rgb.toRadixString(16).padLeft(6, '0').toUpperCase();

/// The configuration file of [tool]: [settings], with the entries of [own]
/// added or in the place of the ones with the same key.
List<int> _toolYaml(
  String tool,
  Map<String, Object?> settings,
  Map<String, Object?> own,
) {
  final merged = {
    ...settings,
    for (final MapEntry(:key, :value) in own.entries)
      key: switch ((settings[key], value)) {
        (final Map<String, Object?> old, final Map<Object?, Object?> value) => {
          ...old,
          ...value,
        },
        _ => value,
      },
  };
  // Any JSON value is also valid YAML.
  String json(Object? key, Object? value) {
    try {
      return jsonEncode(value);
    } on JsonUnsupportedObjectError {
      throw FormatException('$tool: $key: not a JSON value: $value');
    }
  }

  String lines(Map<Object?, Object?> map, String indent) => [
    for (final MapEntry(:key, :value) in map.entries)
      value is Map && value.isNotEmpty
          ? '$indent$key:\n${lines(value, '$indent  ')}'
          : '$indent$key: ${json(key, value)}\n',
  ].join();
  return utf8.encode('''
$_yamlHeader or a script
# that calls it; edits are overwritten.
$tool:
${lines(merged, '  ')}''');
}

/// The entries of `flutter: fonts:` for [brand], between the pair of marker
/// comments that [updateFonts] looks for, to paste in `pubspec.yaml` once.
String fontsBlock(Brand brand) =>
    updateFonts(brand, '    $_fontsBegin\n    $_fontsEnd')!;

/// [pubspec] with the lines between its marker comments replaced by the fonts
/// of [brand], or null when it has no markers: the app did not opt in.
///
/// Throws a [FileSystemException] when the markers are not one pair in order.
String? updateFonts(Brand brand, String pubspec) {
  final lines = pubspec.split('\n');
  List<int> find(String marker) => [
    for (final (i, line) in lines.indexed)
      if (line.trim() == marker) i,
  ];
  final begin = find(_fontsBegin);
  final end = find(_fontsEnd);
  if (begin.isEmpty && end.isEmpty) return null;
  if (begin.length != 1 || end.length != 1 || end.single < begin.single) {
    throw const FileSystemException(
      'needs one "$_fontsBegin" line and, after it, one "$_fontsEnd" line',
      'pubspec.yaml',
    );
  }
  final marker = lines[begin.single];
  final indent = marker.substring(0, marker.indexOf('#'));
  final eol = marker.endsWith('\r') ? '\r' : '';
  // Flutter parses a font's path as a URI, unlike the other assets'.
  Uri asset(String file) =>
      Uri(pathSegments: '$brandAssetsDir/$file'.split('/'));
  lines.replaceRange(begin.single + 1, end.single, [
    for (final (name, fonts) in [
      (titleFontFamily, brand.titleFonts),
      (bodyFontFamily, brand.bodyFonts),
    ]) ...[
      '$indent- family: $name$eol',
      // Listed even without files: Flutter rejects a `fonts:` key left empty.
      '$indent  fonts:${fonts.isEmpty ? ' []' : ''}$eol',
      for (final (:file, :weight, :italic) in fonts) ...[
        '$indent    - asset: "${asset(file)}"$eol',
        '$indent      weight: $weight$eol',
        if (italic) '$indent      style: italic$eol',
      ],
    ],
  ]);
  return lines.join('\n');
}

/// Copies [brand], read from the brand folder [dir], into the app at [app].
///
/// Its logos, icon, splash images and fonts go to [brandAssetsDir], keeping
/// their paths, so the other brands never reach the binary. Its web loading
/// logo goes to `web/loading_logo.<ext>` when the app has a `web/` folder, and
/// `web/index.html` gets the new extension where it names that file. Its icon
/// replaces `web/icons/apple-touch-icon.png`, when the app has one, whatever
/// [launcherIcons] says about the web. Then it writes
/// `flutter_launcher_icons.yaml` and `flutter_native_splash.yaml` from the
/// images and the colors, with the app's own [launcherIcons] and
/// [nativeSplash] on top, and updates the fonts in a `pubspec.yaml` with the
/// markers, as [updateFonts] does.
///
/// Throws a [FileSystemException], before anything is written, when [dir] or
/// a file the brand names is inside [brandAssetsDir], which this empties, when
/// one of the two yaml files is the app's own, or when the markers are broken.
void writeBrandAssets(
  Brand brand, {
  required String dir,
  required String app,
  Map<String, Object?> nativeSplash = const {},
  Map<String, Object?> launcherIcons = const {},
}) {
  final (:files, :old) = _plan(
    brand,
    dir: dir,
    app: app,
    nativeSplash: nativeSplash,
    launcherIcons: launcherIcons,
  );
  final out = Directory('$app/$brandAssetsDir');
  if (out.existsSync()) out.deleteSync(recursive: true);
  for (final entity in old) {
    // What was in the assets folder is already gone.
    if (entity.existsSync()) entity.deleteSync();
  }
  for (final MapEntry(key: path, value: bytes) in files.entries) {
    File('$app/$path')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }
}

/// The paths, relative to [app], that [writeBrandAssets] would create, change
/// or delete, sorted. Empty when the app is up to date. Writes nothing.
///
/// Throws a [FileSystemException] when [writeBrandAssets] would.
List<String> staleBrandAssets(
  Brand brand, {
  required String dir,
  required String app,
  Map<String, Object?> nativeSplash = const {},
  Map<String, Object?> launcherIcons = const {},
}) {
  final (:files, :old) = _plan(
    brand,
    dir: dir,
    app: app,
    nativeSplash: nativeSplash,
    launcherIcons: launcherIcons,
  );
  bool upToDate(String path, List<int> bytes) {
    final file = File('$app/$path');
    if (!file.existsSync()) return false;
    var current = file.readAsBytesSync();
    // The two yaml files, alone in the root: a Windows checkout may turn their
    // LF into CRLF. The brand's own files are compared byte by byte.
    if (!path.contains('/')) {
      current = latin1.encode(latin1.decode(current).replaceAll('\r\n', '\n'));
    }
    return current.length == bytes.length &&
        current.indexed.every((e) => e.$2 == bytes[e.$1]);
  }

  return [
    for (final MapEntry(key: path, value: bytes) in files.entries)
      if (!upToDate(path, bytes)) path,
    for (final entity in old)
      if (entity.path
              .substring(app.length + 1)
              .replaceAll(Platform.pathSeparator, '/')
          case final path when !files.containsKey(path))
        path,
  ]..sort();
}

/// What a run leaves in [app]: the content of each file, by its path relative
/// to [app], and the old files, from an earlier run, to delete before that.
({Map<String, List<int>> files, List<FileSystemEntity> old}) _plan(
  Brand brand, {
  required String dir,
  required String app,
  required Map<String, Object?> nativeSplash,
  required Map<String, Object?> launcherIcons,
}) {
  final files = <String, List<int>>{};
  final old = <FileSystemEntity>[];
  final assets = {
    brand.logoLight,
    brand.logoDark,
    brand.logoHorizontalDark,
    ?brand.logoDocument,
    ?brand.logoSymbol,
    ?brand.logoSymbolDark,
    brand.appIcon,
    brand.appIconForeground,
    brand.splashImage,
    ?brand.splashImageAndroid12,
    ...brand.fontFiles,
  };
  final out = Directory('$app/$brandAssetsDir');
  if (out.existsSync()) {
    final sep = Platform.pathSeparator;
    final outPath = '${out.resolveSymbolicLinksSync()}$sep';
    for (final path in [
      dir,
      for (final file in {...assets, brand.webLoadingLogo}) '$dir/$file',
    ]) {
      if ('${File(path).resolveSymbolicLinksSync()}$sep'.startsWith(outPath)) {
        throw FileSystemException(
          '$brandAssetsDir is emptied, so the brand must be outside it',
          path,
        );
      }
    }
    old.addAll(
      out
          .listSync(recursive: true, followLinks: false)
          .where((e) => e is! Directory),
    );
  }
  for (final path in assets) {
    files['$brandAssetsDir/$path'] = File('$dir/$path').readAsBytesSync();
  }

  // An app without the web platform has no web/ folder, and gets none.
  final web = Directory('$app/web');
  if (web.existsSync()) {
    final logo = brand.webLoadingLogo;
    final dot = logo.lastIndexOf('.');
    final ext = dot > logo.lastIndexOf('/') ? logo.substring(dot) : '';
    files['web/loading_logo$ext'] = File('$dir/$logo').readAsBytesSync();
    // A logo with another extension, left by an earlier brand, would ship too.
    for (final file in web.listSync().whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (name == 'loading_logo' || name.startsWith('loading_logo.')) {
        old.add(file);
      }
    }
    // flutter_launcher_icons does not write this one.
    const touchIcon = 'web/icons/apple-touch-icon.png';
    if (File('$app/$touchIcon').existsSync()) {
      files[touchIcon] = File('$dir/${brand.appIcon}').readAsBytesSync();
    }
    final index = File('${web.path}/index.html');
    // shortcut: a logo without an image extension leaves index.html alone,
    // until a brand needs one that _loadingLogoName does not have.
    if (index.existsSync() && _loadingLogoName.hasMatch('loading_logo$ext')) {
      // Latin-1 keeps every byte of the rest, whatever the encoding is.
      final before = latin1.decode(index.readAsBytesSync());
      final after = _nameLoadingLogo(before, 'loading_logo$ext', web: web.path);
      if (after != before) files['web/index.html'] = latin1.encode(after);
    }
  }

  // flutter_launcher_icons crashes on a platform the app does not have.
  bool has(String platform) => Directory('$app/$platform').existsSync();
  String asset(String path) => '$brandAssetsDir/$path';
  String color(BrandKey key) => '#${hexColor(brand.colors[key]!)}';
  files['flutter_launcher_icons.yaml'] = _toolYaml('flutter_launcher_icons', {
    'android': has('android'),
    'ios': has('ios'),
    'remove_alpha_ios': true,
    'image_path': asset(brand.appIcon),
    // Without these two, Android 8 and newer keep the last brand's icon.
    'adaptive_icon_foreground': asset(brand.appIconForeground),
    'adaptive_icon_background': '#${hexColor(brand.appIconBackground)}',
    'web': {
      'generate': true,
      'image_path': asset(brand.appIcon),
      'background_color': color(BrandKey.brand600),
      'theme_color': color(BrandKey.brand600),
    },
  }, launcherIcons);
  final splashImageAndroid12 = brand.splashImageAndroid12;
  files['flutter_native_splash.yaml'] = _toolYaml('flutter_native_splash', {
    'color': color(BrandKey.splashBackground),
    'image': asset(brand.splashImage),
    'color_dark': color(BrandKey.splashBackgroundDark),
    'android_12': {
      'color': color(BrandKey.splashBackground),
      if (splashImageAndroid12 != null) 'image': asset(splashImageAndroid12),
      'color_dark': color(BrandKey.splashBackgroundDark),
    },
  }, nativeSplash);
  for (final name in [
    'flutter_launcher_icons.yaml',
    'flutter_native_splash.yaml',
  ]) {
    final file = File('$app/$name');
    final current = file.existsSync() ? file.readAsStringSync() : '';
    if (current.isNotEmpty && !current.startsWith(_yamlHeader)) {
      throw FileSystemException(
        'not a file this wrote; move or delete it, to be replaced',
        name,
      );
    }
  }
  final pubspec = File('$app/pubspec.yaml');
  if (pubspec.existsSync()) {
    final before = pubspec.readAsStringSync();
    final after = updateFonts(brand, before);
    // Left out when up to date: a newer pubspec.yaml makes pub resolve again.
    if (after != null && after != before) {
      files['pubspec.yaml'] = utf8.encode(after);
    }
  }
  return (files: files, old: old);
}
