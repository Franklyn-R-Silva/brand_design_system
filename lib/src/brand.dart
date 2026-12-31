// Pure Dart, without dart:ui: the generator reads the brand under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'design_tokens.dart';

/// The keys of a brand file. Each value's name is also its default key in the
/// JSON; a [BrandKeyMap] can rename it.
enum BrandKey {
  /// A short identifier, such as `acme`, and the name of the brand's flavor with
  /// `--brands`, which then takes only letters, digits and `_`. Required.
  id,

  /// The app's display name. Required.
  name,

  /// The name under the launcher icon. Defaults to [name].
  shortName,

  /// The name of the company behind the app. Defaults to [name].
  company,

  /// The app's ID on Android, such as `com.example.acme`. Defaults to none;
  /// `--app-id` and `--brands` need it.
  applicationId,

  /// The app's bundle ID on iOS, such as `com.example.acme`. Defaults to
  /// [applicationId], unless that has an underscore, which iOS does not accept.
  bundleId,

  /// A W3C Design Tokens (DTCG) file, relative to the brand folder. With it,
  /// any color below can be a reference to one of its tokens, such as
  /// `{color.brand.600}`, instead of `#rrggbb`. Defaults to none.
  tokens,

  /// The lightest color of the brand scale, `#rrggbb`. Required.
  brand50,

  /// A color of the brand scale, `#rrggbb`. Required.
  brand100,

  /// A color of the brand scale, `#rrggbb`. Defaults to an even step between
  /// the closest colors of the scale that the file has.
  brand200,

  /// A color of the brand scale, `#rrggbb`. Defaults to an even step between
  /// the closest colors of the scale that the file has.
  brand300,

  /// A color of the brand scale, `#rrggbb`. Defaults to an even step between
  /// the closest colors of the scale that the file has.
  brand400,

  /// A color of the brand scale, `#rrggbb`. Required.
  brand500,

  /// A color of the brand scale, `#rrggbb`. Required.
  brand600,

  /// The darkest color of the brand scale, `#rrggbb`. Required.
  brand700,

  /// The accent color, `#rrggbb`. Required.
  accent,

  /// The navigation background, `#rrggbb`. Defaults to [brand600].
  navigationBackground,

  /// The background of the active navigation item, `#rrggbb`. Defaults to
  /// [navigationBackground].
  navigationActive,

  /// The background of the hovered navigation item, `#rrggbb`. Defaults to
  /// [navigationBackground].
  navigationHover,

  /// The splash background in light mode, `#rrggbb`. Defaults to [brand50].
  splashBackground,

  /// The splash background in dark mode, `#rrggbb`. Defaults to [brand700].
  splashBackgroundDark,

  /// The logo for light backgrounds, relative to the brand folder. Required.
  logoLight,

  /// The logo for dark backgrounds, relative to the brand folder. Defaults to
  /// [logoLight].
  logoDark,

  /// The horizontal logo for dark backgrounds, such as a menu's header,
  /// relative to the brand folder. Defaults to [logoDark].
  logoHorizontalDark,

  /// The logo for documents, such as a PDF: a `.png`, `.jpg` or `.jpeg`
  /// relative to the brand folder. Defaults to [logoLight] when it is one of
  /// these, and to no logo when it is not.
  logoDocument,

  /// The symbol of the logo alone, such as for a loading animation, a collapsed
  /// menu or an avatar, relative to the brand folder. Defaults to none.
  logoSymbol,

  /// The symbol for dark backgrounds, relative to the brand folder. Defaults to
  /// [logoSymbol].
  logoSymbolDark,

  /// The launcher icon, a square `.png` relative to the brand folder, as
  /// `flutter_launcher_icons` needs. The generator warns when it is not square
  /// or is smaller than 512x512 pixels, or 1024x1024 if the app has an `ios/`
  /// folder. Required.
  appIcon,

  /// The foreground of the adaptive icon of Android 8 and newer, a square
  /// `.png` relative to the brand folder, with a transparent background.
  /// Defaults to [appIcon].
  appIconForeground,

  /// The background of the adaptive icon, `#rrggbb`. Defaults to [brand50].
  appIconBackground,

  /// The splash image, except on Android 12 and newer: a `.png` relative to the
  /// brand folder. Defaults to [appIcon].
  splashImage,

  /// The splash image of Android 12 and newer, which crop it to a circle: a
  /// `.png` relative to the brand folder. Defaults to none, and Android then
  /// shows the launcher icon.
  splashImageAndroid12,

  /// The logo the web page shows while the app loads, relative to the brand
  /// folder. Defaults to [logoLight].
  webLoadingLogo,

  /// The fonts: an object with two optional lists, `title` and `body`, of
  /// `{"file": "fonts/Lumen-Bold.ttf", "weight": 700, "italic": false}`. The
  /// file is relative to the brand folder; the weight defaults to 400 and
  /// `italic` to false. Defaults to none.
  fonts,

  /// The space between elements: an object with the optional steps
  /// `extraSmall`, `small`, `medium`, `large` and `extraLarge`, in logical
  /// pixels. They default to 4, 8, 16, 24 and 32, on Material's 4 dp grid.
  spacing,

  /// The corner radius: an object with the same steps as [spacing]. They
  /// default to Material 3's 4, 8, 12, 16 and 28.
  radius,

  /// The elevation: an object with the optional steps `level1` to `level5`, in
  /// logical pixels. They default to Material 3's 1, 3, 6, 8 and 12.
  elevation,
}

/// The keys inside [BrandKey.fonts]. Each value's name is also its default key
/// in the JSON; a [BrandKeyMap] can rename it.
enum BrandFontKey {
  /// The list of files of the title family.
  title,

  /// The list of files of the body family.
  body,

  /// The path of a font file.
  file,

  /// The weight of a font file.
  weight,

  /// Whether a font file is italic.
  italic,
}

/// The name of the brand file inside a brand folder, and where the file has
/// each [BrandKey].
///
/// The default reads `brand.json` with the [BrandKey] names. An app that
/// already has its own brand file lists only what differs. A dot goes into an
/// object: `colors.primary` is the key `primary` of the object `colors`.
///
/// ```dart
/// const BrandKeyMap(
///   fileName: 'company.json',
///   keys: {
///     BrandKey.name: 'title',
///     BrandKey.brand600: 'colors.primary',
///     BrandKey.fonts: 'typefaces',
///   },
///   fontKeys: {BrandFontKey.title: 'heading.files'},
///   ignoredKeys: {'notes', 'colors.chart'},
/// )
/// ```
class BrandKeyMap {
  /// A key map that reads [fileName], renames the [keys] and [fontKeys] it
  /// lists and accepts the [ignoredKeys].
  const BrandKeyMap({
    this.fileName = 'brand.json',
    this.keys = const {},
    this.fontKeys = const {},
    this.ignoredKeys = const {},
  });

  /// The brand file inside a brand folder.
  final String fileName;

  /// The JSON key for each renamed [BrandKey]; the others keep their name.
  final Map<BrandKey, String> keys;

  /// The JSON key for each renamed [BrandFontKey]; the others keep their name.
  /// [BrandFontKey.title] and [BrandFontKey.body] start from the object in
  /// [BrandKey.fonts], and the other three from each entry of their lists.
  final Map<BrandFontKey, String> fontKeys;

  /// The keys the app has in its brand file for other uses, which are skipped
  /// with everything inside them. In a list, such as the font files, a path
  /// has no index and covers every entry: `fonts.title.format`. Any other
  /// unknown key is still an error, so a typo is caught.
  final Set<String> ignoredKeys;

  /// The JSON key for [key].
  String operator [](BrandKey key) => keys[key] ?? key.name;

  /// The JSON key for [key], inside the fonts.
  String font(BrandFontKey key) => fontKeys[key] ?? key.name;
}

/// A brand file that breaks a rule, and the key that breaks it.
class BrandException implements Exception {
  /// An error in [key]: [message].
  const BrandException(this.key, this.message);

  /// The key as written in the file, with the objects it is in, such as
  /// `brand600` or `fonts.title[1].weight`.
  final String key;

  /// What is wrong with the key.
  final String message;

  @override
  String toString() => '$key: $message';
}

/// A font file, relative to the brand folder, and what it holds.
typedef BrandFont = ({String file, int weight, bool italic});

/// One brand, read from a brand folder and validated.
class Brand {
  Brand._({
    required this.id,
    required this.name,
    required this.shortName,
    required this.company,
    required this.applicationId,
    required this.bundleId,
    required this.colors,
    required this.logoLight,
    required this.logoDark,
    required this.logoHorizontalDark,
    required this.logoDocument,
    required this.logoSymbol,
    required this.logoSymbolDark,
    required this.appIcon,
    required this.appIconForeground,
    required this.appIconBackground,
    required this.splashImage,
    required this.splashImageAndroid12,
    required this.webLoadingLogo,
    required this.titleFonts,
    required this.bodyFonts,
    required this.scales,
  });

  /// Reads the [BrandKeyMap.fileName] file in the brand folder [dir], as
  /// [Brand.fromJson] does.
  ///
  /// Throws a [FileSystemException] when the file is missing and a
  /// [FormatException] when it is not a JSON object.
  factory Brand.load(String dir, {BrandKeyMap keys = const BrandKeyMap()}) {
    final path = '$dir/${keys.fileName}';
    final json = jsonDecode(File(path).readAsStringSync());
    if (json is! Map<String, Object?>) {
      throw FormatException('$path does not hold a JSON object');
    }
    return Brand.fromJson(json, dir: dir, keys: keys);
  }

  /// Validates [json], a brand file of the folder [dir], read with [keys].
  ///
  /// Throws a [BrandException] that names the wrong key when a required key
  /// is missing or empty, a key is unknown, a color is neither `#rrggbb` nor a
  /// reference to an opaque color in the tokens file, that file is not a JSON
  /// object, a file it names is not in [dir], an application ID or a bundle ID
  /// has a wrong format, a font family repeats a weight and style or has no
  /// upright file, or a step of a scale is not a number from 0 up.
  /// Optional keys that are missing or empty get their default.
  factory Brand.fromJson(
    Map<String, Object?> json, {
    required String dir,
    BrandKeyMap keys = const BrandKeyMap(),
  }) {
    // Optional keys have defaults, so nothing else would reveal a typo.
    void checkKeys(
      Map<String, Object?> object,
      Iterable<String> known, {
      String prefix = '',
    }) {
      // Without the `[0]` of a list, so one path covers all of its entries.
      final parent = prefix.replaceAll(RegExp(r'\[\d+\]'), '');
      Iterable<String> within(Iterable<String> paths) => [
        for (final path in paths)
          if (path.startsWith(parent)) path.substring(parent.length),
      ];
      final ignored = within(keys.ignoredKeys);
      final paths = {
        ...known,
        // An app may map a key into an object that another key reads.
        ...within([for (final key in BrandKey.values) keys[key]]),
        ...ignored,
      };
      for (final MapEntry(:key, :value) in object.entries) {
        if (ignored.contains(key)) continue;
        final inside = [
          for (final path in paths)
            if (path.startsWith('$key.')) path.substring(key.length + 1),
        ];
        // A dot in the file's own key is not a path, so it is never read.
        if (key.contains('.')) {
          throw BrandException(
            '$prefix$key',
            'a key cannot have a dot; write "${key.split('.').last}" inside '
                'an object instead',
          );
        }
        if (!paths.contains(key) && inside.isEmpty) {
          throw BrandException('$prefix$key', 'not one of ${paths.join(', ')}');
        }
        if (paths.contains(key) || value == null) continue;
        if (value is! Map<String, Object?>) {
          throw BrandException('$prefix$key', 'not an object');
        }
        checkKeys(value, inside, prefix: '$prefix$key.');
      }
    }

    checkKeys(json, const [r'$schema']);

    Object? valueAt(Map<String, Object?> object, String path) {
      // The app's own key may have the name of a key the package reads.
      if (identical(object, json) && keys.ignoredKeys.contains(path)) {
        return null;
      }
      Object? value = object;
      for (final key in path.split('.')) {
        value = value is Map<String, Object?> ? value[key] : null;
      }
      return value;
    }

    String? optional(BrandKey key) {
      final value = valueAt(json, keys[key]);
      if (value == null) return null;
      if (value is! String) throw BrandException(keys[key], 'not a string');
      return value.trim().isEmpty ? null : value.trim();
    }

    String required(BrandKey key) =>
        optional(key) ?? (throw BrandException(keys[key], 'required'));

    String file(String key, String path) {
      // Checked by name, so a symlink placed in the folder on purpose works.
      if (File(path).isAbsolute ||
          path.split(RegExp(r'[/\\]')).contains('..')) {
        throw BrandException(key, 'not in the brand folder: $path');
      }
      if (!File('$dir/$path').existsSync()) {
        throw BrandException(key, 'file not found: $dir/$path');
      }
      // Flutter matches asset keys as text: ./a//b.png must become a/b.png.
      return (Platform.isWindows ? path.replaceAll(r'\', '/') : path)
          .split('/')
          .where((s) => s.isNotEmpty && s != '.')
          .join('/');
    }

    Map<String, Object?> readTokens(String path) {
      final key = keys[BrandKey.tokens];
      final bytes = File('$dir/${file(key, path)}').readAsBytesSync();
      try {
        if (jsonDecode(utf8.decode(bytes))
            case final Map<String, Object?> json) {
          return json;
        }
      } on FormatException catch (e) {
        // Not UTF-8 or not JSON: `e` says where.
        throw BrandException(key, 'not a JSON object: $dir/$path: $e');
      }
      throw BrandException(key, 'not a JSON object: $dir/$path');
    }

    final tokensPath = optional(BrandKey.tokens);
    final tokens = tokensPath == null ? null : readTokens(tokensPath);

    int color(BrandKey key, String text) {
      final token = referencedToken(text);
      if (token == null) {
        return parseHexColor(text) ??
            (throw BrandException(keys[key], 'not a #rrggbb color: "$text"'));
      }
      if (tokens == null) {
        throw BrandException(
          keys[key],
          'token $token needs the tokens file in "${keys[BrandKey.tokens]}"',
        );
      }
      try {
        return tokenColor(tokens, token);
      } on FormatException catch (e) {
        throw BrandException(keys[key], e.message);
      }
    }

    final given = {
      for (final key in _scaleAndAccent)
        key: switch (_optionalColors.contains(key)
            ? optional(key)
            : required(key)) {
          null => null,
          final text => color(key, text),
        },
    };
    final colors = <BrandKey, int>{};
    for (final (i, key) in _scaleAndAccent.indexed) {
      // Ends at brand500 at the latest, which is required.
      var next = i;
      while (given[_scaleAndAccent[next]] == null) {
        next++;
      }
      final end = given[_scaleAndAccent[next]]!;
      colors[key] = next == i
          ? end
          : _step(colors[_scaleAndAccent[i - 1]]!, end, next - i + 1);
    }
    for (final MapEntry(:key, value: defaultKey) in _defaultColors.entries) {
      final text = optional(key);
      colors[key] = text == null ? colors[defaultKey]! : color(key, text);
    }

    final name = required(BrandKey.name);
    final logoLight = file(
      keys[BrandKey.logoLight],
      required(BrandKey.logoLight),
    );
    final logoDark = optional(BrandKey.logoDark);
    final logoHorizontalDark = optional(BrandKey.logoHorizontalDark);
    final logoDocument = optional(BrandKey.logoDocument);
    if (logoDocument != null && !_documentImage.hasMatch(logoDocument)) {
      throw BrandException(
        keys[BrandKey.logoDocument],
        'not a .png or .jpg: $logoDocument',
      );
    }
    final logoSymbol = optional(BrandKey.logoSymbol);
    final logoSymbolDark = optional(BrandKey.logoSymbolDark);
    final webLoadingLogo = optional(BrandKey.webLoadingLogo);
    String png(BrandKey key, String path) {
      if (!path.toLowerCase().endsWith('.png')) {
        throw BrandException(keys[key], 'not a .png: $path');
      }
      return file(keys[key], path);
    }

    final appIcon = png(BrandKey.appIcon, required(BrandKey.appIcon));
    final appIconForeground = optional(BrandKey.appIconForeground);
    final appIconBackground = optional(BrandKey.appIconBackground);
    final applicationId = optional(BrandKey.applicationId);
    if (applicationId != null && !_applicationId.hasMatch(applicationId)) {
      throw BrandException(
        keys[BrandKey.applicationId],
        'not an ID such as com.example.acme, with two or more parts of '
        'letters, digits and _ that start with a letter: $applicationId',
      );
    }
    final bundleId = optional(BrandKey.bundleId);
    if (bundleId != null && !_bundleId.hasMatch(bundleId)) {
      throw BrandException(
        keys[BrandKey.bundleId],
        'not an ID such as com.example.acme, with two or more parts of '
        'letters, digits and -: $bundleId',
      );
    }
    final splashImage = optional(BrandKey.splashImage);
    final splashImageAndroid12 = optional(BrandKey.splashImageAndroid12);

    final fontsKey = keys[BrandKey.fonts];
    final titleKey = keys.font(BrandFontKey.title);
    final bodyKey = keys.font(BrandFontKey.body);
    final fileKey = keys.font(BrandFontKey.file);
    final weightKey = keys.font(BrandFontKey.weight);
    final italicKey = keys.font(BrandFontKey.italic);
    final fonts = valueAt(json, fontsKey) ?? const <String, Object?>{};
    if (fonts is! Map<String, Object?>) {
      throw BrandException(
        fontsKey,
        'not an object with "$titleKey" and "$bodyKey"',
      );
    }
    checkKeys(fonts, [titleKey, bodyKey], prefix: '$fontsKey.');
    List<BrandFont> family(String role) {
      final key = '$fontsKey.$role';
      final entries = valueAt(fonts, role) ?? const <Object?>[];
      if (entries is! List<Object?>) {
        throw BrandException(key, 'not a list of fonts');
      }
      final family = <BrandFont>[];
      for (final (i, entry) in entries.indexed) {
        final entryKey = '$key[$i]';
        if (entry is! Map<String, Object?>) {
          throw BrandException(entryKey, 'not an object with a "$fileKey"');
        }
        checkKeys(entry, [fileKey, weightKey, italicKey], prefix: '$entryKey.');
        final path = valueAt(entry, fileKey);
        if (path is! String || path.trim().isEmpty) {
          throw BrandException('$entryKey.$fileKey', 'not a file path');
        }
        final weight = valueAt(entry, weightKey) ?? 400;
        if (weight is! num ||
            weight < 100 ||
            weight > 900 ||
            weight % 100 != 0) {
          throw BrandException(
            '$entryKey.$weightKey',
            'not one of 100, 200, ... 900: $weight',
          );
        }
        final italic = valueAt(entry, italicKey) ?? false;
        if (italic is! bool) {
          throw BrandException('$entryKey.$italicKey', 'not true or false');
        }
        if (family.any((f) => f.weight == weight && f.italic == italic)) {
          throw BrandException(
            entryKey,
            'a second ${italic ? 'italic' : 'upright'} file of weight $weight',
          );
        }
        family.add((
          file: file('$entryKey.$fileKey', path.trim()),
          weight: weight.toInt(),
          italic: italic,
        ));
      }
      if (family.isNotEmpty && family.every((f) => f.italic)) {
        throw BrandException(key, 'no upright file, only italic ones');
      }
      return List.unmodifiable(family);
    }

    final titleFonts = family(titleKey);
    final bodyFonts = family(bodyKey);

    Map<String, double> scale(BrandKey key, Map<String, double> defaults) {
      final steps = valueAt(json, keys[key]) ?? const <String, Object?>{};
      if (steps is! Map<String, Object?>) {
        throw BrandException(keys[key], 'not an object with numbers');
      }
      checkKeys(steps, defaults.keys, prefix: '${keys[key]}.');
      double step(String name, double defaultValue) {
        final value = steps[name] ?? defaultValue;
        // JSON's 1e999 is read as infinity.
        if (value is! num || value < 0 || value.isInfinite) {
          throw BrandException(
            '${keys[key]}.$name',
            'not a number from 0 up: ${value is String ? '"$value"' : value}',
          );
        }
        return value.toDouble();
      }

      return Map.unmodifiable({
        for (final MapEntry(key: name, :value) in defaults.entries)
          name: step(name, value),
      });
    }

    final dark = logoDark == null
        ? logoLight
        : file(keys[BrandKey.logoDark], logoDark);
    final symbol = logoSymbol == null
        ? null
        : file(keys[BrandKey.logoSymbol], logoSymbol);

    return Brand._(
      id: required(BrandKey.id),
      name: name,
      shortName: optional(BrandKey.shortName) ?? name,
      company: optional(BrandKey.company) ?? name,
      applicationId: applicationId,
      bundleId:
          bundleId ??
          (_bundleId.hasMatch(applicationId ?? '') ? applicationId : null),
      colors: Map.unmodifiable(colors),
      logoLight: logoLight,
      logoDark: dark,
      logoHorizontalDark: logoHorizontalDark == null
          ? dark
          : file(keys[BrandKey.logoHorizontalDark], logoHorizontalDark),
      logoDocument: logoDocument != null
          ? file(keys[BrandKey.logoDocument], logoDocument)
          : _documentImage.hasMatch(logoLight)
          ? logoLight
          : null,
      logoSymbol: symbol,
      logoSymbolDark: logoSymbolDark == null
          ? symbol
          : file(keys[BrandKey.logoSymbolDark], logoSymbolDark),
      appIcon: appIcon,
      appIconForeground: appIconForeground == null
          ? appIcon
          : png(BrandKey.appIconForeground, appIconForeground),
      appIconBackground: appIconBackground == null
          ? colors[BrandKey.brand50]!
          : color(BrandKey.appIconBackground, appIconBackground),
      splashImage: splashImage == null
          ? appIcon
          : png(BrandKey.splashImage, splashImage),
      splashImageAndroid12: splashImageAndroid12 == null
          ? null
          : png(BrandKey.splashImageAndroid12, splashImageAndroid12),
      webLoadingLogo: webLoadingLogo == null
          ? logoLight
          : file(keys[BrandKey.webLoadingLogo], webLoadingLogo),
      titleFonts: titleFonts.isEmpty ? bodyFonts : titleFonts,
      bodyFonts: bodyFonts.isEmpty ? titleFonts : bodyFonts,
      scales: Map.unmodifiable({
        for (final MapEntry(:key, :value) in _defaultScales.entries)
          key: scale(key, value),
      }),
    );
  }

  static const _scaleAndAccent = [
    BrandKey.brand50,
    BrandKey.brand100,
    BrandKey.brand200,
    BrandKey.brand300,
    BrandKey.brand400,
    BrandKey.brand500,
    BrandKey.brand600,
    BrandKey.brand700,
    BrandKey.accent,
  ];

  static const _optionalColors = {
    BrandKey.brand200,
    BrandKey.brand300,
    BrandKey.brand400,
  };

  // In the order they are read: a default comes before the color that uses it.
  static const _defaultColors = {
    BrandKey.navigationBackground: BrandKey.brand600,
    BrandKey.navigationActive: BrandKey.navigationBackground,
    BrandKey.navigationHover: BrandKey.navigationBackground,
    BrandKey.splashBackground: BrandKey.brand50,
    BrandKey.splashBackgroundDark: BrandKey.brand700,
  };

  static final _applicationId = RegExp(r'^[a-zA-Z]\w*(\.[a-zA-Z]\w*)+$');

  static final _bundleId = RegExp(r'^[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$');

  static final _documentImage = RegExp(r'\.(png|jpe?g)$', caseSensitive: false);

  // The color after [from] on a way of [steps] even steps to [to].
  static int _step(int from, int to, int steps) {
    var rgb = 0;
    for (final shift in const [16, 8, 0]) {
      final start = from >> shift & 0xFF;
      final end = to >> shift & 0xFF;
      rgb |= start + ((end - start) / steps).round() << shift;
    }
    return rgb;
  }

  // `BrandScales` has the same defaults; a test compares them.
  static const _defaultScales = <BrandKey, Map<String, double>>{
    BrandKey.spacing: {
      'extraSmall': 4,
      'small': 8,
      'medium': 16,
      'large': 24,
      'extraLarge': 32,
    },
    BrandKey.radius: {
      'extraSmall': 4,
      'small': 8,
      'medium': 12,
      'large': 16,
      'extraLarge': 28,
    },
    BrandKey.elevation: {
      'level1': 1,
      'level2': 3,
      'level3': 6,
      'level4': 8,
      'level5': 12,
    },
  };

  /// The brand's short identifier, such as `acme`.
  final String id;

  /// The app's display name.
  final String name;

  /// The name under the launcher icon.
  final String shortName;

  /// The name of the company behind the app.
  final String company;

  /// The app's ID on Android, or null when the brand has none.
  final String? applicationId;

  /// The app's bundle ID on iOS, or null when the brand has none and its
  /// [applicationId] cannot be one.
  final String? bundleId;

  /// Every color of the app as `0xRRGGBB`, keyed from [BrandKey.brand50] to
  /// [BrandKey.splashBackgroundDark].
  final Map<BrandKey, int> colors;

  /// The logo for light backgrounds, relative to the brand folder.
  final String logoLight;

  /// The logo for dark backgrounds, relative to the brand folder.
  final String logoDark;

  /// The horizontal logo for dark backgrounds, relative to the brand folder.
  final String logoHorizontalDark;

  /// The logo for documents, a `.png` or `.jpg` relative to the brand folder,
  /// or null when the brand has none.
  final String? logoDocument;

  /// The symbol of the logo alone, relative to the brand folder, or null when
  /// the brand has none.
  final String? logoSymbol;

  /// The symbol for dark backgrounds, relative to the brand folder, or null
  /// when the brand has none.
  final String? logoSymbolDark;

  /// The launcher icon, a `.png` relative to the brand folder.
  final String appIcon;

  /// The foreground of Android's adaptive icon, a `.png` relative to the brand
  /// folder.
  final String appIconForeground;

  /// The background of Android's adaptive icon, as `0xRRGGBB`.
  final int appIconBackground;

  /// The splash image, a `.png` relative to the brand folder.
  final String splashImage;

  /// The splash image of Android 12 and newer, a `.png` relative to the brand
  /// folder, or null when the brand has none.
  final String? splashImageAndroid12;

  /// The logo the web page shows while the app loads, relative to the brand
  /// folder.
  final String webLoadingLogo;

  /// The font family for titles; [bodyFonts] when the brand lists only those,
  /// and empty when it has no fonts.
  final List<BrandFont> titleFonts;

  /// The font family for body text; [titleFonts] when the brand lists only
  /// those, and empty when it has no fonts.
  final List<BrandFont> bodyFonts;

  /// Every step of [BrandKey.spacing], [BrandKey.radius] and
  /// [BrandKey.elevation], in logical pixels.
  final Map<BrandKey, Map<String, double>> scales;

  /// Every font file once, relative to the brand folder.
  Set<String> get fontFiles => {
    for (final font in [...titleFonts, ...bodyFonts]) font.file,
  };
}
