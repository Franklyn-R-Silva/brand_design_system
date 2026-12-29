// Pure Dart, without dart:ui: the generator reads the brand under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'design_tokens.dart';

/// The keys of a brand file. Each value's name is also its default key in the
/// JSON; a [BrandKeyMap] can rename it.
enum BrandKey {
  /// A short identifier, such as `acme`. Required.
  id,

  /// The app's display name. Required.
  name,

  /// The name under the launcher icon. Defaults to [name].
  shortName,

  /// A W3C Design Tokens (DTCG) file, relative to the brand folder. With it,
  /// any color below can be a reference to one of its tokens, such as
  /// `{color.brand.600}`, instead of `#rrggbb`. Defaults to none.
  tokens,

  /// The lightest color of the brand scale, `#rrggbb`. Required.
  brand50,

  /// A color of the brand scale, `#rrggbb`. Required.
  brand100,

  /// A color of the brand scale, `#rrggbb`. Required.
  brand200,

  /// A color of the brand scale, `#rrggbb`. Required.
  brand300,

  /// A color of the brand scale, `#rrggbb`. Required.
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

  /// The logo for light backgrounds, relative to the brand folder. Required.
  logoLight,

  /// The logo for dark backgrounds, relative to the brand folder. Defaults to
  /// [logoLight].
  logoDark,

  /// The launcher and splash icon, a square `.png` relative to the brand
  /// folder, as `flutter_launcher_icons` and `flutter_native_splash` need.
  /// Required.
  appIcon,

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

/// The name of the brand file inside a brand folder, and the JSON key for each
/// [BrandKey].
///
/// The default reads `brand.json` with the [BrandKey] names. An app that
/// already has its own brand file renames only what differs:
/// `BrandKeyMap(fileName: 'marca.json', keys: {BrandKey.name: 'nome'})`.
class BrandKeyMap {
  /// A key map that reads [fileName] and renames the [keys] it lists.
  const BrandKeyMap({this.fileName = 'brand.json', this.keys = const {}});

  /// The brand file inside a brand folder.
  final String fileName;

  /// The JSON key for each renamed [BrandKey]; the others keep their name.
  final Map<BrandKey, String> keys;

  /// The JSON key for [key].
  String operator [](BrandKey key) => keys[key] ?? key.name;
}

/// A brand file that breaks a rule, and the key that breaks it.
class BrandException implements Exception {
  /// An error in [key]: [message].
  const BrandException(this.key, this.message);

  /// The key as written in the file, such as `brand600` or
  /// `fonts.title[1].weight`.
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
    required this.colors,
    required this.logoLight,
    required this.logoDark,
    required this.appIcon,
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
  /// object, a file it names is not in [dir], a font family repeats a weight and
  /// style or has no upright file, or a step of a scale is not a number from 0
  /// up.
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
      for (final key in object.keys) {
        if (!known.contains(key)) {
          throw BrandException('$prefix$key', 'not one of ${known.join(', ')}');
        }
      }
    }

    checkKeys(json, [r'$schema', for (final key in BrandKey.values) keys[key]]);

    String? optional(BrandKey key) {
      final value = json[keys[key]];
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

    final colors = {
      for (final key in _requiredColors) key: color(key, required(key)),
    };
    final navigation = optional(BrandKey.navigationBackground);
    colors[BrandKey.navigationBackground] = navigation == null
        ? colors[BrandKey.brand600]!
        : color(BrandKey.navigationBackground, navigation);

    final name = required(BrandKey.name);
    final logoLight = file(
      keys[BrandKey.logoLight],
      required(BrandKey.logoLight),
    );
    final logoDark = optional(BrandKey.logoDark);
    final webLoadingLogo = optional(BrandKey.webLoadingLogo);
    final appIcon = required(BrandKey.appIcon);
    if (!appIcon.toLowerCase().endsWith('.png')) {
      throw BrandException(keys[BrandKey.appIcon], 'not a .png: $appIcon');
    }

    final fontsKey = keys[BrandKey.fonts];
    final fonts = json[fontsKey] ?? const <String, Object?>{};
    if (fonts is! Map<String, Object?>) {
      throw BrandException(fontsKey, 'not an object with "title" and "body"');
    }
    checkKeys(fonts, const ['title', 'body'], prefix: '$fontsKey.');
    List<BrandFont> family(String role) {
      final key = '$fontsKey.$role';
      final entries = fonts[role] ?? const <Object?>[];
      if (entries is! List<Object?>) {
        throw BrandException(key, 'not a list of fonts');
      }
      final family = <BrandFont>[];
      for (final (i, entry) in entries.indexed) {
        final entryKey = '$key[$i]';
        if (entry is! Map<String, Object?>) {
          throw BrandException(entryKey, 'not an object with a "file"');
        }
        checkKeys(entry, const [
          'file',
          'weight',
          'italic',
        ], prefix: '$entryKey.');
        final path = entry['file'];
        if (path is! String || path.trim().isEmpty) {
          throw BrandException('$entryKey.file', 'not a file path');
        }
        final weight = entry['weight'] ?? 400;
        if (weight is! num ||
            weight < 100 ||
            weight > 900 ||
            weight % 100 != 0) {
          throw BrandException(
            '$entryKey.weight',
            'not one of 100, 200, ... 900: $weight',
          );
        }
        final italic = entry['italic'] ?? false;
        if (italic is! bool) {
          throw BrandException('$entryKey.italic', 'not true or false');
        }
        if (family.any((f) => f.weight == weight && f.italic == italic)) {
          throw BrandException(
            entryKey,
            'a second ${italic ? 'italic' : 'upright'} file of weight $weight',
          );
        }
        family.add((
          file: file('$entryKey.file', path.trim()),
          weight: weight.toInt(),
          italic: italic,
        ));
      }
      if (family.isNotEmpty && family.every((f) => f.italic)) {
        throw BrandException(key, 'no upright file, only italic ones');
      }
      return List.unmodifiable(family);
    }

    final titleFonts = family('title');
    final bodyFonts = family('body');

    Map<String, double> scale(BrandKey key, Map<String, double> defaults) {
      final steps = json[keys[key]] ?? const <String, Object?>{};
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

    return Brand._(
      id: required(BrandKey.id),
      name: name,
      shortName: optional(BrandKey.shortName) ?? name,
      colors: Map.unmodifiable(colors),
      logoLight: logoLight,
      logoDark: logoDark == null
          ? logoLight
          : file(keys[BrandKey.logoDark], logoDark),
      appIcon: file(keys[BrandKey.appIcon], appIcon),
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

  static const _requiredColors = [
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

  /// Every color as `0xRRGGBB`, keyed from [BrandKey.brand50] to
  /// [BrandKey.navigationBackground].
  final Map<BrandKey, int> colors;

  /// The logo for light backgrounds, relative to the brand folder.
  final String logoLight;

  /// The logo for dark backgrounds, relative to the brand folder.
  final String logoDark;

  /// The launcher and splash icon, a `.png` relative to the brand folder.
  final String appIcon;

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
