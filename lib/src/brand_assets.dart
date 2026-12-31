// Pure Dart, without dart:ui: the generator runs under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'package:yaml/yaml.dart';

import 'brand.dart';

/// The app folder the generator owns: emptied and refilled with the chosen
/// brand's logos, icons, splash images and fonts on every run.
const String brandAssetsDir = 'assets/brand';

/// The app folder with the files of [brand]: [brandAssetsDir], or its own folder
/// there when it is one [flavor] of the app.
String brandFolder(Brand brand, {required bool flavor}) =>
    flavor ? '$brandAssetsDir/${brand.id}' : brandAssetsDir;

/// The family name of the title font, the same for every brand.
const String titleFontFamily = 'BrandTitle';

/// The family name of the body font, the same for every brand.
const String bodyFontFamily = 'BrandBody';

const _assetsBegin = '# BEGIN brand_design_system assets';
const _assetsEnd = '# END brand_design_system assets';

const _fontsBegin = '# BEGIN brand_design_system fonts';
const _fontsEnd = '# END brand_design_system fonts';

const _flavorsBegin = '// BEGIN brand_design_system flavors';
const _flavorsEnd = '// END brand_design_system flavors';

// The pair with something in between.
final _filledFlavors = RegExp('$_flavorsBegin\\s+(?!$_flavorsEnd)\\S');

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

/// The files that name the app, each with the edit that puts the brand's names
/// in it. The text is read as Latin-1, which keeps every other byte.
const Map<String, String Function(String, Brand, void Function(String))>
_nameEdits = {
  'android/app/src/main/AndroidManifest.xml': _nameAndroid,
  'ios/Runner/Info.plist': _nameIos,
  'web/index.html': _namePage,
  'web/manifest.json': _nameManifest,
};

/// The native files that have the app's ID, as [_nameEdits].
const Map<String, String Function(String, Brand, void Function(String))>
_idEdits = {
  'android/app/build.gradle.kts': _idGradle,
  'android/app/build.gradle': _idGradle,
  'ios/Runner.xcodeproj/project.pbxproj': _idXcode,
};

// The first alternatives, here and below, skip what only looks like a match.
final _applicationTag = RegExp(
  r'''<!--[\s\S]*?-->|<application(?=\s)(?:[^>"']|"[^"]*"|'[^']*')*>''',
);

final _displayName = RegExp(
  r'<!--[\s\S]*?-->|'
  r'(<key>\s*CFBundleDisplayName\s*</key>\s*<string>)([^<]*)(?=</string>)',
);

final _titleOrMeta = RegExp(
  r'<!--[\s\S]*?-->|<(script|style|svg)\b[\s\S]*?</\1\s*>|'
  r'(<title\b[^>]*>)([\s\S]*?)(?=</title\s*>)|'
  r'''<meta\b(?:[^>"']|"[^"]*"|'[^']*')*>''',
  caseSensitive: false,
);

final _attribute = RegExp(
  r'''([^\s"'>/=]+)(\s*=\s*)("[^"]*"|'[^']*'|[^\s"'>]+)''',
);

final _jsonToken = RegExp(
  r'[{}[\]]|("(?:[^"\\]|\\.)*")(?:(\s*:\s*)"(?:[^"\\]|\\.)*")?',
);

final _entity = RegExp(
  '&(?:#([0-9]{1,6})|#[xX]([0-9a-fA-F]{1,5})|(amp|lt|gt|quot|apos|nbsp));',
);

// Kotlin or Groovy: what comes before the value, then a string alone (its quote
// and its text) or any other expression.
final _applicationId = RegExp(
  r'//[^\n]*|/\*[\s\S]*?\*/|'
  r'"""[\s\S]*?"""|"(?:[^"\\\n]|\\.)*"|'
  r"'(?:[^'\\\n]|\\.)*'|"
  r'(\bapplicationId(?:\s*=(?!=)\s*|\s*\(\s*|[ \t]+))'
  r'''(?:(["'])([^"'$\s]*)\2(?=\s*\)?[ \t]*(?:[;}\r\n]|//|/\*|$))|'''
  r'''(?=([\w"'(][^\r\n]*)))''',
);

final _buildSettings = RegExp(r'buildSettings = \{[\s\S]*?\};');

// Not GENERATE_INFOPLIST_FILE, which a target without a file has.
final _infoPlist = RegExp(r'(?<!\w)INFOPLIST_FILE\s*=');

// What comes before the value of the setting [name], then the value.
RegExp _xcodeSetting(String name) => RegExp(
  '(?<!\\w)($name'
  r'(?:\[[^\]]*\])*"?\s*=\s*)("[^"]*"|[^\s;"]+)(?=\s*;)',
);

final _bundleId = _xcodeSetting('PRODUCT_BUNDLE_IDENTIFIER');

// Also a watch app's reference to its app, which is not an ID of its own.
final _bundleIdOrReference = _xcodeSetting(
  '(?:PRODUCT_BUNDLE_IDENTIFIER|INFOPLIST_KEY_WKCompanionAppBundleIdentifier)',
);

/// The text that [markup], read as Latin-1, stands for.
String _plainText(String markup) => utf8
    .decode(latin1.encode(markup), allowMalformed: true)
    .replaceAllMapped(
      _entity,
      (match) => switch (match[3]) {
        'amp' => '&',
        'lt' => '<',
        'gt' => '>',
        'quot' => '"',
        'apos' => "'",
        'nbsp' => '\u00A0',
        _ => String.fromCharCode(
          match[1] != null
              ? int.parse(match[1]!)
              : int.parse(match[2]!, radix: 16),
        ),
      },
    );

/// [text] escaped for XML and HTML, or [old] when it already says the same:
/// `flutter_native_splash` escapes in its own way when it rewrites a file.
String _markup(String old, String text) => _plainText(old) == text
    ? old
    : latin1.decode(
        utf8.encode(const HtmlEscape(HtmlEscapeMode.attribute).convert(text)),
      );

/// [tag] with the value of its attribute [name], if it has one, changed by
/// [edit].
String _editAttribute(
  String tag,
  String name,
  String Function(String old) edit,
) => tag.replaceAllMapped(_attribute, (match) {
  if (match[1]!.toLowerCase() != name) return match[0]!;
  final value = match[3]!;
  final quoted = value.startsWith('"') || value.startsWith("'");
  final old = quoted ? value.substring(1, value.length - 1) : value;
  final text = edit(old);
  return text == old ? match[0]! : '${match[1]}${match[2]}"$text"';
});

/// The name of [brand] as an `android:label`, where Android reads \ as an escape
/// and a first @ or ? as a reference, and Gradle reads ${ as a placeholder.
String _androidLabel(Brand brand) => brand.shortName.replaceAllMapped(
  RegExp(r'\\|^[@?]|\$(?=\{)'),
  (match) => match[0] == r'$' ? r'\u0024' : '\\${match[0]}',
);

String _nameAndroid(String xml, Brand brand, void Function(String) warn) {
  final label = _androidLabel(brand);
  var found = false;
  final after = xml.replaceAllMapped(_applicationTag, (match) {
    final tag = match[0]!;
    if (tag.startsWith('<!--')) return tag;
    return _editAttribute(tag, 'android:label', (old) {
      found = true;
      final current = _plainText(old);
      if (!current.startsWith(RegExp('[@?]')) && !current.contains(r'${')) {
        return _markup(old, label);
      }
      warn(
        'Warning: android/app/src/main/AndroidManifest.xml: android:label is '
        'the reference $current, which was left alone. Set the name where it '
        'points to.',
      );
      return old;
    });
  });
  if (!found) {
    warn(
      'Warning: android/app/src/main/AndroidManifest.xml: <application> has no '
      "android:label, so the app does not get the brand's name. Add one.",
    );
  }
  return after;
}

String _nameIos(String plist, Brand brand, void Function(String) warn) {
  final reference = RegExp(r'\$[({]');
  // Written, it would also look like the app's own reference to the next run.
  if (brand.shortName.contains(reference)) {
    warn(
      'Warning: ios/Runner/Info.plist: Xcode would read a variable in the name '
      '${brand.shortName}, so CFBundleDisplayName was left alone.',
    );
    return plist;
  }
  var found = false;
  final after = plist.replaceAllMapped(_displayName, (match) {
    final old = match[2];
    if (old == null) return match[0]!;
    found = true;
    final current = _plainText(old);
    if (!current.contains(reference)) {
      return '${match[1]}${_markup(old, brand.shortName)}';
    }
    warn(
      'Warning: ios/Runner/Info.plist: CFBundleDisplayName is the reference '
      '$current, which was left alone. Set the name where it points to.',
    );
    return match[0]!;
  });
  if (!found) {
    warn(
      'Warning: ios/Runner/Info.plist: no CFBundleDisplayName, so the app does '
      "not get the brand's name. Add one.",
    );
  }
  return after;
}

String _namePage(String html, Brand brand, void Function(String) _) {
  final contents = {
    'apple-mobile-web-app-title': brand.shortName,
    'theme-color': '#${hexColor(brand.colors[BrandKey.brand600]!)}',
  };
  return html.replaceAllMapped(_titleOrMeta, (match) {
    final tag = match[0]!;
    if (match[2] != null) return '${match[2]}${_markup(match[3]!, brand.name)}';
    if (!tag.toLowerCase().startsWith('<meta')) return tag;
    String? content;
    _editAttribute(tag, 'name', (name) {
      content = contents[name.toLowerCase()];
      return name;
    });
    return content == null
        ? tag
        : _editAttribute(tag, 'content', (old) => _markup(old, content!));
  });
}

String _nameManifest(String json, Brand brand, void Function(String) _) {
  final names = {'"name"': brand.name, '"short_name"': brand.shortName};
  var depth = 0;
  return json.replaceAllMapped(_jsonToken, (match) {
    final token = match[0]!;
    if (token == '{' || token == '[') depth++;
    if (token == '}' || token == ']') depth--;
    // Deeper, a shortcut of the app has a name too.
    final name = depth == 1 && match[2] != null ? names[match[1]] : null;
    return name == null
        ? token
        : '${match[1]}${match[2]}'
              '${latin1.decode(utf8.encode(jsonEncode(name)))}';
  });
}

String _idGradle(String gradle, Brand brand, void Function(String) warn) {
  const file = 'Warning: android/app/build.gradle(.kts)';
  final found = [
    for (final match in _applicationId.allMatches(gradle))
      if (match[1] != null) match,
  ];
  if (found.length != 1) {
    warn(
      found.isEmpty
          ? "$file: no applicationId, so the app does not get the brand's ID. "
                'Add one.'
          : '$file: more than one applicationId, as in an app with its own '
                'flavors, so they were left alone. Set the ID of each flavor '
                'there.',
    );
    return gradle;
  }
  final match = found.single;
  if (match[3] == null) {
    warn(
      '$file: applicationId is not a plain string, so it was left alone: '
      '${match[4]!.trim()}. Set the ID where it comes from.',
    );
    return gradle;
  }
  return gradle.replaceRange(
    match.start,
    match.end,
    '${match[1]}${match[2]}${brand.applicationId}${match[2]}',
  );
}

String _idXcode(String project, Brand brand, void Function(String) warn) {
  const file = 'Warning: ios/Runner.xcodeproj/project.pbxproj';
  String unquoted(Match match) => match[2]!.replaceAll('"', '');
  final targets = [
    for (final settings in _buildSettings.allMatches(project))
      // Only the ID of a test bundle may have nothing to do with the app's.
      if (!settings[0]!.contains(RegExp('TEST_HOST|TEST_TARGET_NAME')))
        settings[0]!,
  ];
  final ids = {
    for (final target in targets)
      for (final match in _bundleId.allMatches(target)) unquoted(match),
  };
  // An ID from an .xcconfig: without it, an extension could pass for the app.
  // shortcut: an app whose INFOPLIST_FILE is also there is not noticed, until
  // one needs it: then find its configurations from its PBXNativeTarget.
  final missing =
      ids.isEmpty ||
      targets.any((e) => e.contains(_infoPlist) && !e.contains(_bundleId));
  final variables = ids.where((id) => id.contains(r'$'));
  // An extension's ID is the app's and a suffix.
  final apps = ids.where((id) => !ids.any((app) => id.startsWith('$app.')));
  if (missing || variables.isNotEmpty || apps.length > 1) {
    warn(
      missing
          ? '$file: no PRODUCT_BUNDLE_IDENTIFIER in at least one target, so the '
                'IDs were left alone. Add it there.'
          : variables.isNotEmpty
          ? '$file: PRODUCT_BUNDLE_IDENTIFIER has a variable, so the IDs were '
                'left alone: ${variables.join(', ')}. Set the ID where it '
                'comes from.'
          : '$file: more than one app ID in PRODUCT_BUNDLE_IDENTIFIER, so they '
                'were left alone: ${apps.join(', ')}. Set each one there.',
    );
    return project;
  }
  final app = apps.single;
  return project.replaceAllMapped(_bundleIdOrReference, (match) {
    final old = unquoted(match);
    if (old != app && !old.startsWith('$app.')) return match[0]!;
    final id = '${brand.bundleId}${old.substring(app.length)}';
    if (id == old) return match[0]!;
    // As Xcode writes it: quoted only when it has a character such as `-`.
    return '${match[1]}${id.contains(RegExp(r'[^\w.]')) ? '"$id"' : id}';
  });
}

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

/// The images of [brand] that `AppBrand` names, by their path in its folder.
Set<String> _images(Brand brand) => {
  brand.logoLight,
  brand.logoDark,
  brand.logoHorizontalDark,
  ?brand.logoDocument,
  ?brand.logoSymbol,
  ?brand.logoSymbolDark,
  brand.appIcon,
};

/// The entries of `flutter: assets:` for [brand], between the pair of marker
/// comments that [updateAssets] looks for, to paste in `pubspec.yaml` once.
/// With [flavors], as [updateAssets].
String assetsBlock(Brand brand, {List<Brand>? flavors}) => updateAssets(
  brand,
  '    $_assetsBegin\n    $_assetsEnd',
  flavors: flavors,
)!;

/// [pubspec] with the lines between its marker comments replaced by the images
/// of [brand] that `AppBrand` names, or null when it has no markers: the app
/// did not opt in. With [flavors], they are the images of all of these brands,
/// each only for its own flavor.
///
/// Throws a [FileSystemException] when the markers are not one pair in order.
String? updateAssets(
  Brand brand,
  String pubspec, {
  List<Brand>? flavors,
}) => _updateBlock(pubspec, _assetsBegin, _assetsEnd, [
  // Every Flutter reads a `path:` as it is. A plain string is a URI for the
  // newer ones only, so a name with a `#` would not work in all of them.
  for (final brand in flavors ?? [brand])
    for (final image in _images(brand)) ...[
      '- path: ${jsonEncode('${brandFolder(brand, flavor: flavors != null)}/$image')}',
      if (flavors != null) '  flavors: ["${brand.id}"]',
    ],
]);

/// The `flutter:` section of [pubspec].
///
/// Throws a [FormatException] when [pubspec] is not valid YAML.
Object? _flutterSection(String pubspec) {
  final yaml = loadYaml(pubspec, sourceUrl: Uri(path: 'pubspec.yaml'));
  return yaml is Map ? yaml['flutter'] : null;
}

/// The flavor of a build without `--flavor`, which [pubspec] sets.
///
/// Throws a [FormatException] when [pubspec] is not valid YAML.
Object? defaultFlavor(String pubspec) => switch (_flutterSection(pubspec)) {
  final Map<Object?, Object?> flutter => flutter['default-flavor'],
  _ => null,
};

/// The paths in `AppBrand` for [brand] that [pubspec] does not declare, by file
/// or by folder, in its `flutter:` section. For a [flavor], a path counts only
/// if it is declared for that flavor alone.
///
/// Throws a [FormatException] when [pubspec] is not valid YAML.
List<String> undeclaredAssets(
  Brand brand,
  String pubspec, {
  bool flavor = false,
}) {
  final flutter = _flutterSection(pubspec);
  List<Object?> list(Object? map, String key) =>
      switch (map is Map ? map[key] : null) {
        final List<Object?> list => list,
        _ => const [],
      };
  final declared = <(String, List<Object?>)>[
    for (final entry in list(flutter, 'assets'))
      if (entry is Map ? entry['path'] : entry case final String path)
        (path, list(entry, 'flavors')),
    for (final family in list(flutter, 'fonts'))
      for (final font in list(family, 'fonts'))
        if (font is Map)
          if (font['asset'] case final String path) (path, const []),
  ];
  bool isDeclared(String path) {
    final paths = {path, path.substring(0, path.lastIndexOf('/') + 1)};
    final uris = {for (final e in paths) Uri(pathSegments: e.split('/'))};
    final found = declared.where(
      (e) => paths.contains(e.$1) || uris.contains(Uri.tryParse(e.$1)),
    );
    return found.isNotEmpty &&
        (!flavor ||
            found.every((e) => e.$2.length == 1 && e.$2.single == brand.id));
  }

  final folder = brandFolder(brand, flavor: flavor);
  return [
    for (final file in {..._images(brand), ...brand.fontFiles})
      if (!isDeclared('$folder/$file')) '$folder/$file',
  ];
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
  // Flutter parses a font's path as a URI.
  Uri asset(String file) =>
      Uri(pathSegments: '$brandAssetsDir/$file'.split('/'));
  return _updateBlock(pubspec, _fontsBegin, _fontsEnd, [
    for (final (name, fonts) in [
      (titleFontFamily, brand.titleFonts),
      (bodyFontFamily, brand.bodyFonts),
    ]) ...[
      '- family: $name',
      // Listed even without files: Flutter rejects a `fonts:` key left empty.
      '  fonts:${fonts.isEmpty ? ' []' : ''}',
      for (final (:file, :weight, :italic) in fonts) ...[
        '    - asset: "${asset(file)}"',
        '      weight: $weight',
        if (italic) '      style: italic',
      ],
    ],
  ]);
}

/// [pubspec] with both blocks of [brand], [updateAssets] and [updateFonts],
/// where it has their markers. With [flavors], as [updateAssets].
String updatePubspec(Brand brand, String pubspec, {List<Brand>? flavors}) {
  final updated = updateAssets(brand, pubspec, flavors: flavors) ?? pubspec;
  return updateFonts(brand, updated) ?? updated;
}

// With both, Gradle reads the first.
const _gradleFiles = [
  'android/app/build.gradle',
  'android/app/build.gradle.kts',
];

/// The path in [app] of the app's Gradle file.
///
/// Throws a [FileSystemException] without one.
String gradleFile(String app) => _gradleFiles.firstWhere(
  (path) => File('$app/$path').existsSync(),
  orElse: () => throw const FileSystemException(
    'not found, and --brands is for Android only',
    'android/app/build.gradle(.kts)',
  ),
);

/// The flavors of [brands] between the pair of marker comments that
/// [updateFlavors] looks for, to paste in the `android` block of a Gradle file
/// once.
String flavorsBlock(List<Brand> brands) =>
    updateFlavors(brands, '    $_flavorsBegin\n    $_flavorsEnd', path: '')!;

/// [gradle], the Gradle file at [path], with the lines between its marker
/// comments replaced by one flavor for each of [brands], with its ID and its
/// name, or null when it has no markers.
///
/// Throws a [FileSystemException] when the markers are not one pair in order.
String? updateFlavors(
  List<Brand> brands,
  String gradle, {
  required String path,
}) => _updateBlock(gradle, _flavorsBegin, _flavorsEnd, path: path, [
  // Both Kotlin and Groovy.
  'flavorDimensions += "brand"',
  'productFlavors {',
  for (final brand in brands) ...[
    '    create("${brand.id}") {',
    '        dimension = "brand"',
    '        applicationId = "${brand.applicationId}"',
    // JSON escapes are valid in both, which also need $ escaped.
    '        manifestPlaceholders["appName"] = '
        '${jsonEncode(_androidLabel(brand)).replaceAll(r'$', r'\$')}',
    '    }',
  ],
  '}',
]);

/// [text], the file at [path], with the lines between the comments
/// [beginMarker] and [endMarker] replaced by [block], at their indentation, or
/// null when it has neither.
String? _updateBlock(
  String text,
  String beginMarker,
  String endMarker,
  List<String> block, {
  String path = 'pubspec.yaml',
}) {
  final lines = text.split('\n');
  List<int> find(String marker) => [
    for (final (i, line) in lines.indexed)
      if (line.trim() == marker) i,
  ];
  final begin = find(beginMarker);
  final end = find(endMarker);
  if (begin.isEmpty && end.isEmpty) return null;
  if (begin.length != 1 || end.length != 1 || end.single < begin.single) {
    throw FileSystemException(
      'needs one "$beginMarker" line and, after it, one "$endMarker" line',
      path,
    );
  }
  final marker = lines[begin.single];
  final indent = marker.substring(0, marker.indexOf(beginMarker));
  final eol = marker.endsWith('\r') ? '\r' : '';
  lines.replaceRange(begin.single + 1, end.single, [
    for (final line in block) '$indent$line$eol',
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
/// [nativeSplash] on top, and updates the images and the fonts in a
/// `pubspec.yaml` with the markers, as [updatePubspec] does.
///
/// With [appName], it also puts the brand's names, and `brand600` as the theme
/// color, in the files of [app] that name it on Android, iOS and the web. With
/// [appId], which needs a [brand] with the ID of each platform of [app], it puts
/// them in the Gradle file and in the Xcode project.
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
  bool appName = false,
  bool appId = false,
}) {
  _apply(
    app,
    _plan(
      brand,
      dir: dir,
      app: app,
      nativeSplash: nativeSplash,
      launcherIcons: launcherIcons,
      appName: appName,
      appId: appId,
    ),
  );
}

/// Copies [brands], by their brand folder, into the app at [app], one flavor
/// for each, on Android only.
///
/// The files of each brand go to its [brandFolder], and it gets its own
/// `flutter_launcher_icons-<id>.yaml` and `flutter_native_splash-<id>.yaml`,
/// with [launcherIcons] and [nativeSplash] on top. The ones that an earlier run
/// wrote for another brand, or for one brand alone, are deleted. The images go
/// to a `pubspec.yaml` with the markers, as [updatePubspec] does, and the
/// flavors to a Gradle file with them, as [updateFlavors] does.
///
/// Throws a [FileSystemException] when [writeBrandAssets] would.
void writeFlavorAssets(
  Map<String, Brand> brands, {
  required String app,
  Map<String, Object?> nativeSplash = const {},
  Map<String, Object?> launcherIcons = const {},
}) => _apply(
  app,
  _planFlavors(
    brands,
    app: app,
    nativeSplash: nativeSplash,
    launcherIcons: launcherIcons,
  ),
);

/// Leaves in [app] what [plan] has.
void _apply(String app, _Plan plan) {
  final (:files, :old) = plan;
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
/// [warn] gets a message for each label that [appName] leaves alone, and [warnId]
/// for each ID that [appId] does, which is not in the list.
///
/// Throws a [FileSystemException] when [writeBrandAssets] would.
List<String> staleBrandAssets(
  Brand brand, {
  required String dir,
  required String app,
  Map<String, Object?> nativeSplash = const {},
  Map<String, Object?> launcherIcons = const {},
  bool appName = false,
  bool appId = false,
  void Function(String warning)? warn,
  void Function(String warning)? warnId,
}) => _stale(
  app,
  _plan(
    brand,
    dir: dir,
    app: app,
    nativeSplash: nativeSplash,
    launcherIcons: launcherIcons,
    appName: appName,
    appId: appId,
    warn: warn,
    warnId: warnId,
  ),
);

/// The paths, relative to [app], that [writeFlavorAssets] would create, change
/// or delete, as [staleBrandAssets].
List<String> staleFlavorAssets(
  Map<String, Brand> brands, {
  required String app,
  Map<String, Object?> nativeSplash = const {},
  Map<String, Object?> launcherIcons = const {},
}) => _stale(
  app,
  _planFlavors(
    brands,
    app: app,
    nativeSplash: nativeSplash,
    launcherIcons: launcherIcons,
  ),
);

/// The paths, relative to [app], that differ from [plan], sorted.
List<String> _stale(String app, _Plan plan) {
  final (:files, :old) = plan;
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

/// What a run leaves in the app: the content of each file, by its path relative
/// to the app, and the old files, from an earlier run, to delete before that.
typedef _Plan = ({Map<String, List<int>> files, List<FileSystemEntity> old});

/// The content of the files of [brand], from the folder [dir], that the app and
/// the two tools read, by their path in [folder], a folder of the app at [app].
///
/// Throws a [FileSystemException] when one is inside [brandAssetsDir].
Map<String, List<int>> _brandFiles(
  Brand brand, {
  required String dir,
  required String app,
  required String folder,
}) {
  final assets = {
    ..._images(brand),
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
  }
  return {
    for (final path in assets)
      '$folder/$path': File('$dir/$path').readAsBytesSync(),
  };
}

/// Every file in [brandAssetsDir] of [app], which a run empties.
Iterable<FileSystemEntity> _oldAssets(String app) {
  final out = Directory('$app/$brandAssetsDir');
  return out.existsSync()
      ? out
            .listSync(recursive: true, followLinks: false)
            .where((e) => e is! Directory)
      : const [];
}

_Plan _plan(
  Brand brand, {
  required String dir,
  required String app,
  required Map<String, Object?> nativeSplash,
  required Map<String, Object?> launcherIcons,
  required bool appName,
  required bool appId,
  void Function(String warning)? warn,
  void Function(String warning)? warnId,
}) {
  final files = _brandFiles(brand, dir: dir, app: app, folder: brandAssetsDir);
  final old = [..._oldAssets(app)];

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

  for (final (edits, warn) in [
    if (appName) (_nameEdits, warn),
    if (appId) (_idEdits, warnId),
  ]) {
    for (final MapEntry(key: path, value: edit) in edits.entries) {
      final file = File('$app/$path');
      if (!file.existsSync()) continue;
      // The loading logo may have changed index.html above.
      final before = latin1.decode(files[path] ?? file.readAsBytesSync());
      final after = edit(before, brand, warn ?? (_) {});
      if (after != before) files[path] = latin1.encode(after);
    }
  }

  bool has(String platform) => Directory('$app/$platform').existsSync();
  if (appId) {
    for (final platform in ['android', 'ios']) {
      final paths = _idEdits.keys.where((e) => e.startsWith('$platform/'));
      if (has(platform) && !paths.any((e) => File('$app/$e').existsSync())) {
        warnId?.call(
          'Warning: ${paths.join(' or ')}: not found, so the app does not get '
          "the brand's ID on this platform. Set it by hand.",
        );
      }
    }
  }

  // flutter_launcher_icons crashes on a platform the app does not have.
  final color = '#${hexColor(brand.colors[BrandKey.brand600]!)}';
  files['flutter_launcher_icons.yaml'] = _toolYaml('flutter_launcher_icons', {
    'android': has('android'),
    'ios': has('ios'),
    'remove_alpha_ios': true,
    ..._icons(brand, brandAssetsDir),
    'web': {
      'generate': true,
      'image_path': '$brandAssetsDir/${brand.appIcon}',
      'background_color': color,
      'theme_color': color,
    },
  }, launcherIcons);
  files['flutter_native_splash.yaml'] = _toolYaml(
    'flutter_native_splash',
    _splash(brand, brandAssetsDir),
    nativeSplash,
  );
  _checkToolYamls(files, app);
  _edit(files, app, 'pubspec.yaml', (yaml) => updatePubspec(brand, yaml));
  return (files: files, old: old);
}

final _toolYamlName = RegExp(
  r'^flutter_(launcher_icons|native_splash)(-.*)?\.yaml$',
);

/// Whether [file], a configuration file of the two tools, is the app's own.
bool _isOwn(File file) {
  final text = file.existsSync() ? file.readAsStringSync() : '';
  return text.isNotEmpty && !text.startsWith(_yamlHeader);
}

/// Throws a [FileSystemException] when [files] would replace a configuration
/// file of the two tools that is the app's own.
void _checkToolYamls(Map<String, List<int>> files, String app) {
  for (final name in files.keys.where(_toolYamlName.hasMatch)) {
    if (_isOwn(File('$app/$name'))) {
      throw FileSystemException(
        'not a file this wrote; move or delete it, to be replaced',
        name,
      );
    }
  }
}

/// Adds to [files] the text file of [app] at [path], if it has one, changed by
/// [edit], which returns null to leave it alone.
void _edit(
  Map<String, List<int>> files,
  String app,
  String path,
  String? Function(String text) edit,
) {
  final file = File('$app/$path');
  if (!file.existsSync()) return;
  final before = file.readAsStringSync();
  final after = edit(before) ?? before;
  // Left out when up to date: a newer pubspec.yaml makes pub resolve again.
  if (after != before) files[path] = utf8.encode(after);
}

/// The entries of `flutter_launcher_icons` that every mode has for [brand], whose
/// files are in [folder].
Map<String, Object?> _icons(Brand brand, String folder) => {
  'image_path': '$folder/${brand.appIcon}',
  // Without these two, Android 8 and newer keep the last brand's icon.
  'adaptive_icon_foreground': '$folder/${brand.appIconForeground}',
  'adaptive_icon_background': '#${hexColor(brand.appIconBackground)}',
};

/// The entries of `flutter_native_splash` for [brand], whose files are in
/// [folder].
Map<String, Object?> _splash(Brand brand, String folder) {
  final light = '#${hexColor(brand.colors[BrandKey.splashBackground]!)}';
  final dark = '#${hexColor(brand.colors[BrandKey.splashBackgroundDark]!)}';
  final android12 = brand.splashImageAndroid12;
  return {
    'color': light,
    'image': '$folder/${brand.splashImage}',
    'color_dark': dark,
    'android_12': {
      'color': light,
      if (android12 != null) 'image': '$folder/$android12',
      'color_dark': dark,
    },
  };
}

/// What [writeFlavorAssets] leaves in [app].
_Plan _planFlavors(
  Map<String, Brand> brands, {
  required String app,
  required Map<String, Object?> nativeSplash,
  required Map<String, Object?> launcherIcons,
}) {
  final flavors = [...brands.values];
  final files = <String, List<int>>{};
  for (final MapEntry(key: dir, value: brand) in brands.entries) {
    final folder = brandFolder(brand, flavor: true);
    files.addAll(_brandFiles(brand, dir: dir, app: app, folder: folder));
    // Android only: every flavor would write the same files of the web.
    files['flutter_launcher_icons-${brand.id}.yaml'] = _toolYaml(
      'flutter_launcher_icons',
      {'android': true, 'ios': false, ..._icons(brand, folder)},
      launcherIcons,
    );
    files['flutter_native_splash-${brand.id}.yaml'] = _toolYaml(
      'flutter_native_splash',
      {'ios': false, 'web': false, ..._splash(brand, folder)},
      nativeSplash,
    );
  }
  _checkToolYamls(files, app);
  _edit(
    files,
    app,
    'pubspec.yaml',
    (yaml) => updatePubspec(flavors.first, yaml, flavors: flavors),
  );
  final gradle = gradleFile(app);
  _edit(
    files,
    app,
    gradle,
    (text) => updateFlavors(flavors, text, path: gradle),
  );
  return (
    files: files,
    old: [
      ..._oldAssets(app),
      for (final file in Directory(app).listSync().whereType<File>())
        if (_toolYamlName.hasMatch(file.uri.pathSegments.last) && !_isOwn(file))
          file,
    ],
  );
}

/// The `android:label` of the `<application>` in the Android manifest [xml], or
/// null without one.
String? androidLabel(String xml) {
  String? found;
  for (final match in _applicationTag.allMatches(xml)) {
    if (match[0]!.startsWith('<!--')) continue;
    _editAttribute(match[0]!, 'android:label', (label) => found = label);
  }
  return found;
}

/// The files of [app] with the flavors of an earlier run of `--brands`, by
/// their path relative to [app], sorted.
List<String> flavorFiles(String app) => [
  for (final file in Directory(app).listSync().whereType<File>())
    if (file.uri.pathSegments.last case final name
        when _toolYamlName.firstMatch(name)?[2] != null && !_isOwn(file))
      name,
  for (final path in _gradleFiles)
    if (File('$app/$path') case final file
        when file.existsSync() &&
            _filledFlavors.hasMatch(latin1.decode(file.readAsBytesSync())))
      path,
]..sort();
