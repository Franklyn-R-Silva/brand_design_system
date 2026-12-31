import 'dart:convert';
import 'dart:io';

import 'package:brand_design_system/src/brand.dart';
import 'package:brand_design_system/src/brand_scales.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('brand_test_');
    for (final f in [
      'logo.svg',
      'logo_dark.svg',
      'icon.png',
      'loading.svg',
      'Sans-Regular.ttf',
      'Sans-Italic.ttf',
      'Serif-Bold.ttf',
    ]) {
      File('${dir.path}/$f').writeAsStringSync('');
    }
  });

  tearDown(() => dir.deleteSync(recursive: true));

  // A fictional brand with only the required keys.
  Map<String, Object?> minimal() => {
    'id': 'lumen',
    'name': 'Lumen Market',
    'brand50': '#E8F5E9',
    'brand100': '#C8E6C9',
    'brand200': '#A5D6A7',
    'brand300': '#81C784',
    'brand400': '#66BB6A',
    'brand500': '#4CAF50',
    'brand600': '#43a047',
    'brand700': '#388E3C',
    'accent': '#FFD600',
    'logoLight': 'logo.svg',
    'appIcon': 'icon.png',
  };

  Brand read(Map<String, Object?> json) => Brand.fromJson(json, dir: dir.path);

  Matcher failsOn(String key) =>
      throwsA(isA<BrandException>().having((e) => e.key, 'key', key));

  test('reads every key', () {
    for (final name in [
      'symbol.svg',
      'symbol_dark.svg',
      'front.png',
      'splash.png',
      'splash12.png',
    ]) {
      File('${dir.path}/$name').createSync();
    }
    final brand = read({
      ...minimal(),
      'shortName': 'Lumen',
      'company': 'Lumen Foods',
      'applicationId': 'com.example.lumen_market',
      'bundleId': 'com.example.lumen-market',
      'navigationBackground': '#1A237E',
      'navigationActive': '#303F9F',
      'navigationHover': '#283593',
      'splashBackground': '#FFFDE7',
      'splashBackgroundDark': '#10131F',
      'logoDark': 'logo_dark.svg',
      'logoHorizontalDark': 'loading.svg',
      'logoDocument': 'icon.png',
      'logoSymbol': 'symbol.svg',
      'logoSymbolDark': 'symbol_dark.svg',
      'appIconForeground': 'front.png',
      'appIconBackground': '#263238',
      'splashImage': 'splash.png',
      'splashImageAndroid12': 'splash12.png',
      'webLoadingLogo': 'loading.svg',
      'fonts': {
        'title': [
          {'file': 'Serif-Bold.ttf', 'weight': 700},
        ],
        'body': [
          {'file': 'Sans-Regular.ttf'},
          {'file': 'Sans-Italic.ttf', 'weight': 400, 'italic': true},
        ],
      },
      'spacing': {
        'extraSmall': 2,
        'small': 6,
        'medium': 12,
        'large': 20,
        'extraLarge': 40,
      },
      'radius': {
        'extraSmall': 0,
        'small': 2,
        'medium': 4.5,
        'large': 6,
        'extraLarge': 10,
      },
      'elevation': {
        'level1': 0,
        'level2': 1,
        'level3': 2,
        'level4': 4,
        'level5': 6.5,
      },
    });

    expect(brand.id, 'lumen');
    expect(brand.name, 'Lumen Market');
    expect(brand.shortName, 'Lumen');
    expect(brand.company, 'Lumen Foods');
    expect(brand.applicationId, 'com.example.lumen_market');
    expect(brand.bundleId, 'com.example.lumen-market');
    expect(brand.colors[BrandKey.brand50], 0xE8F5E9);
    expect(brand.colors[BrandKey.brand600], 0x43A047);
    expect(brand.colors[BrandKey.accent], 0xFFD600);
    expect(brand.colors[BrandKey.navigationBackground], 0x1A237E);
    expect(brand.colors[BrandKey.navigationActive], 0x303F9F);
    expect(brand.colors[BrandKey.navigationHover], 0x283593);
    expect(brand.colors[BrandKey.splashBackground], 0xFFFDE7);
    expect(brand.colors[BrandKey.splashBackgroundDark], 0x10131F);
    expect(brand.colors, hasLength(14));
    expect(brand.logoLight, 'logo.svg');
    expect(brand.logoDark, 'logo_dark.svg');
    expect(brand.logoHorizontalDark, 'loading.svg');
    expect(brand.logoDocument, 'icon.png');
    expect(brand.logoSymbol, 'symbol.svg');
    expect(brand.logoSymbolDark, 'symbol_dark.svg');
    expect(brand.appIcon, 'icon.png');
    expect(brand.appIconForeground, 'front.png');
    expect(brand.appIconBackground, 0x263238);
    expect(brand.splashImage, 'splash.png');
    expect(brand.splashImageAndroid12, 'splash12.png');
    expect(brand.webLoadingLogo, 'loading.svg');
    expect(brand.titleFonts, [
      (file: 'Serif-Bold.ttf', weight: 700, italic: false),
    ]);
    expect(brand.bodyFonts, [
      (file: 'Sans-Regular.ttf', weight: 400, italic: false),
      (file: 'Sans-Italic.ttf', weight: 400, italic: true),
    ]);
    expect(brand.fontFiles, [
      'Serif-Bold.ttf',
      'Sans-Regular.ttf',
      'Sans-Italic.ttf',
    ]);
    expect(brand.scales.map((key, steps) => MapEntry(key, [...steps.values])), {
      BrandKey.spacing: [2, 6, 12, 20, 40],
      BrandKey.radius: [0, 2, 4.5, 6, 10],
      BrandKey.elevation: [0, 1, 2, 4, 6.5],
    });
  });

  test('gives a missing scale or step the default of BrandScales', () {
    const defaults = BrandScales();
    final scales = {
      BrandKey.spacing: {
        'extraSmall': defaults.spacingExtraSmall,
        'small': defaults.spacingSmall,
        'medium': defaults.spacingMedium,
        'large': defaults.spacingLarge,
        'extraLarge': defaults.spacingExtraLarge,
      },
      BrandKey.radius: {
        'extraSmall': defaults.radiusExtraSmall,
        'small': defaults.radiusSmall,
        'medium': defaults.radiusMedium,
        'large': defaults.radiusLarge,
        'extraLarge': defaults.radiusExtraLarge,
      },
      BrandKey.elevation: {
        'level1': defaults.elevationLevel1,
        'level2': defaults.elevationLevel2,
        'level3': defaults.elevationLevel3,
        'level4': defaults.elevationLevel4,
        'level5': defaults.elevationLevel5,
      },
    };

    expect(read(minimal()).scales, scales);
    expect(
      read({
        ...minimal(),
        'spacing': null,
        'radius': {'medium': 20, 'large': null},
      }).scales,
      {
        ...scales,
        BrandKey.radius: {...scales[BrandKey.radius]!, 'medium': 20},
      },
    );
  });

  test('rejects a wrong scale with its key', () {
    for (final MapEntry(key: scale, value: steps) in read(
      minimal(),
    ).scales.entries) {
      for (final bad in [8, '8', <Object?>[]]) {
        expect(
          () => read({...minimal(), scale.name: bad}),
          failsOn(scale.name),
        );
      }
      expect(
        () => read({
          ...minimal(),
          scale.name: {'meduim': 8},
        }),
        failsOn('${scale.name}.meduim'),
      );
      for (final step in steps.keys) {
        for (final bad in ['8', true, -1, -0.5, double.infinity]) {
          expect(
            () => read({
              ...minimal(),
              scale.name: {step: bad},
            }),
            failsOn('${scale.name}.$step'),
          );
        }
      }
    }
  });

  test('uses the only font family for both roles', () {
    for (final (role, other) in [('title', 'body'), ('body', 'title')]) {
      final brand = read({
        ...minimal(),
        'fonts': {
          role: [
            {'file': 'Sans-Regular.ttf'},
          ],
          other: <Object?>[],
        },
      });
      const family = [(file: 'Sans-Regular.ttf', weight: 400, italic: false)];
      expect(brand.titleFonts, family);
      expect(brand.bodyFonts, family);
      expect(brand.fontFiles, ['Sans-Regular.ttf']);
    }
  });

  test('rejects a wrong font entry with its key', () {
    const regular = {'file': 'Sans-Regular.ttf'};
    for (final (entries, key) in [
      ('a.ttf', ''),
      (['a.ttf'], '[0]'),
      ([<String, Object?>{}], '[0].file'),
      (
        [
          {'file': ' '},
        ],
        '[0].file',
      ),
      (
        [
          regular,
          {'file': 'missing.ttf', 'weight': 700},
        ],
        '[1].file',
      ),
      for (final weight in [0, 450, 1000, 400.5, '400'])
        (
          [
            regular,
            {'file': 'Serif-Bold.ttf', 'weight': weight},
          ],
          '[1].weight',
        ),
      (
        [
          {...regular, 'italic': 'yes'},
        ],
        '[0].italic',
      ),
      (
        [
          {...regular, 'wieght': 700},
        ],
        '[0].wieght',
      ),
      // The same weight and style twice.
      (
        [
          regular,
          {'file': 'Serif-Bold.ttf', 'weight': 400},
        ],
        '[1]',
      ),
      // No upright file.
      (
        [
          {'file': 'Sans-Italic.ttf', 'italic': true},
        ],
        '',
      ),
    ]) {
      for (final role in ['title', 'body']) {
        expect(
          () => read({
            ...minimal(),
            'fonts': {role: entries},
          }),
          failsOn('fonts.$role$key'),
        );
      }
    }
  });

  test('rejects an unknown key, such as a mistyped optional one', () {
    expect(
      () => read({...minimal(), 'navigationBackgruond': '#FFFFFF'}),
      failsOn('navigationBackgruond'),
    );
    expect(
      () => read({
        ...minimal(),
        'fonts': {'titel': <Object?>[]},
      }),
      failsOn('fonts.titel'),
    );
  });

  test('fills the optional keys with their defaults', () {
    final brand = read({...minimal(), 'shortName': ' ', 'logoDark': null});

    expect(brand.shortName, 'Lumen Market');
    expect(brand.colors[BrandKey.navigationBackground], 0x43A047);
    expect(brand.colors[BrandKey.navigationActive], 0x43A047);
    expect(brand.colors[BrandKey.navigationHover], 0x43A047);
    expect(brand.colors[BrandKey.splashBackground], 0xE8F5E9);
    expect(brand.colors[BrandKey.splashBackgroundDark], 0x388E3C);
    expect(brand.logoDark, 'logo.svg');
    expect(brand.company, 'Lumen Market');
    expect(brand.applicationId, isNull);
    expect(brand.bundleId, isNull);
    expect(brand.logoHorizontalDark, 'logo.svg');
    expect(brand.logoDocument, isNull);
    expect(brand.logoSymbol, isNull);
    expect(brand.logoSymbolDark, isNull);
    expect(brand.appIconForeground, 'icon.png');
    expect(brand.appIconBackground, 0xE8F5E9);
    expect(brand.splashImage, 'icon.png');
    expect(brand.splashImageAndroid12, isNull);
    expect(brand.webLoadingLogo, 'logo.svg');
    expect(brand.titleFonts, isEmpty);
    expect(brand.bodyFonts, isEmpty);
  });

  test('the navigation items default to a navigationBackground of its own', () {
    final colors = read({
      ...minimal(),
      'navigationBackground': '#1A237E',
      'navigationHover': '#283593',
    }).colors;

    expect(colors[BrandKey.navigationActive], 0x1A237E);
    expect(colors[BrandKey.navigationHover], 0x283593);
  });

  test('fills the middle of the scale from the closest colors', () {
    List<int?> middle(Map<String, Object?> colors) {
      final brand = read(
        {
          ...minimal(),
          'brand100': '#80FF00',
          'brand500': '#00FF80',
          'brand200': null,
          'brand300': ' ',
          ...colors,
        }..remove('brand400'),
      );
      // The generated class keeps the order of the scale.
      expect(brand.colors.keys, read(minimal()).colors.keys);
      return [
        for (final key in [
          BrandKey.brand200,
          BrandKey.brand300,
          BrandKey.brand400,
        ])
          brand.colors[key],
      ];
    }

    expect(middle({}), [0x60FF20, 0x40FF40, 0x20FF60]);
    expect(middle({'brand300': '#000000'}), [0x407F00, 0x000000, 0x008040]);
    expect(middle({'brand200': '#000040'}), [0x000040, 0x005555, 0x00AA6B]);
  });

  test('takes a document logo that is a .png or .jpg, or none', () {
    for (final name in ['a.png', 'b.JPG', 'c.jpeg', 'd.webp']) {
      File('${dir.path}/$name').createSync();
    }
    for (final name in ['a.png', 'b.JPG', 'c.jpeg']) {
      expect(read({...minimal(), 'logoLight': name}).logoDocument, name);
      expect(read({...minimal(), 'logoDocument': name}).logoDocument, name);
    }
    expect(read({...minimal(), 'logoLight': 'd.webp'}).logoDocument, isNull);
    for (final bad in ['d.webp', 'logo.svg', 'missing.png']) {
      expect(
        () => read({...minimal(), 'logoDocument': bad}),
        failsOn('logoDocument'),
      );
    }
  });

  test('the dark symbol defaults to the symbol, not the other way around', () {
    final light = read({...minimal(), 'logoSymbol': 'logo.svg'});
    expect(light.logoSymbolDark, 'logo.svg');

    final dark = read({...minimal(), 'logoSymbolDark': 'logo_dark.svg'});
    expect(dark.logoSymbol, isNull);
    expect(dark.logoSymbolDark, 'logo_dark.svg');

    for (final key in ['logoSymbol', 'logoSymbolDark']) {
      expect(() => read({...minimal(), key: 'missing.svg'}), failsOn(key));
    }
  });

  test('rejects a required key that is missing or empty', () {
    expect(() => read(minimal()..remove('id')), failsOn('id'));
    expect(() => read({...minimal(), 'name': '  '}), failsOn('name'));
    expect(() => read({...minimal(), 'brand500': ''}), failsOn('brand500'));
    expect(() => read(minimal()..remove('logoLight')), failsOn('logoLight'));
    expect(() => read(minimal()..remove('appIcon')), failsOn('appIcon'));
  });

  test('rejects a value of the wrong type', () {
    expect(() => read({...minimal(), 'name': 42}), failsOn('name'));
    expect(() => read({...minimal(), 'fonts': 'a.ttf'}), failsOn('fonts'));
    expect(
      () => read({
        ...minimal(),
        'fonts': ['a.ttf'],
      }),
      failsOn('fonts'),
    );
  });

  test('rejects an icon or a splash image that is not a .png', () {
    for (final key in [
      'appIcon',
      'appIconForeground',
      'splashImage',
      'splashImageAndroid12',
    ]) {
      for (final bad in ['logo.svg', 'missing.png']) {
        expect(() => read({...minimal(), key: bad}), failsOn(key));
      }
    }
  });

  test('rejects a color that is not #rrggbb', () {
    for (final bad in ['#FFF', 'FFD600', '#FFD6001', '#GGGGGG', 'yellow']) {
      expect(() => read({...minimal(), 'accent': bad}), failsOn('accent'));
    }
    expect(
      () => read({...minimal(), 'navigationBackground': '#12'}),
      failsOn('navigationBackground'),
    );
  });

  group('tokens:', () {
    // Reads `accent` from the token `color.a` of [tokens].
    Brand readAccent(
      Object? tokens, {
      String reference = '{color.a}',
      BrandKeyMap keys = const BrandKeyMap(),
    }) {
      File('${dir.path}/tokens.json').writeAsStringSync(jsonEncode(tokens));
      return Brand.fromJson(
        {
          ...minimal(),
          keys[BrandKey.tokens]: 'tokens.json',
          'accent': reference,
        },
        dir: dir.path,
        keys: keys,
      );
    }

    Map<String, Object?> srgb(List<Object?> components, [Object? alpha]) => {
      'colorSpace': 'srgb',
      'components': components,
      'alpha': ?alpha,
    };

    test('reads each form of a color', () {
      for (final (value, color) in [
        ('#00897b', 0x00897B),
        (srgb([1, 0.5, 0]), 0xFF8000),
        // The components win over the hex, which is only a fallback.
        (
          {
            ...srgb([0, 0.2, 'none'], 1),
            'hex': '#FFFFFF',
          },
          0x003300,
        ),
        (
          {
            'colorSpace': 'oklch',
            'components': [0.6, 0.1, 180],
            'alpha': 1.0,
            'hex': '#00897B',
          },
          0x00897B,
        ),
      ]) {
        final brand = readAccent({
          'color': {
            'a': {r'$type': 'color', r'$value': value},
          },
        });
        expect(brand.colors[BrandKey.accent], color, reason: '$value');
      }
    });

    test('takes the type from the token or the closest group', () {
      const token = {r'$value': '#00897B'};
      for (final tokens in [
        {
          r'$type': 'color',
          'color': {'a': token},
        },
        {
          r'$type': 'dimension',
          'color': {r'$type': 'color', 'a': token},
        },
        {
          'color': {
            r'$type': 'dimension',
            'a': {...token, r'$type': 'color'},
          },
        },
      ]) {
        expect(readAccent(tokens).colors[BrandKey.accent], 0x00897B);
      }
    });

    test('follows aliases to the end', () {
      final brand = readAccent({
        'color': {
          // An alias has its target's type, not its group's.
          r'$type': 'dimension',
          'a': {r'$value': '{color.b}'},
          'b': {r'$type': 'color', r'$value': r'{base.dark teal.$root}'},
        },
        'base': {
          r'$type': 'color',
          'dark teal': {
            r'$root': {r'$value': '#00897B'},
          },
        },
      });
      expect(brand.colors[BrandKey.accent], 0x00897B);
    });

    test('works in every color, and brand600 is still the default', () {
      File('${dir.path}/tokens.json').writeAsStringSync(
        jsonEncode({
          'a': {r'$type': 'color', r'$value': '#00897B'},
        }),
      );
      final json = {...minimal(), 'tokens': './tokens.json'};
      for (final key in read(minimal()).colors.keys) {
        final colors = read({...json, key.name: ' {a} '}).colors;
        expect(colors[key], 0x00897B);
      }
      final colors = read({...json, 'brand600': '{a}'}).colors;
      expect(colors[BrandKey.navigationBackground], 0x00897B);
    });

    test('reads a renamed key', () {
      final brand = readAccent({
        'color': {
          'a': {r'$type': 'color', r'$value': '#00897B'},
        },
      }, keys: const BrandKeyMap(keys: {BrandKey.tokens: 'cores'}));
      expect(brand.colors[BrandKey.accent], 0x00897B);
    });

    Matcher failsWith(String key, String message) => throwsA(
      isA<BrandException>()
          .having((e) => e.key, 'key', key)
          .having((e) => e.message, 'message', contains(message)),
    );

    test('rejects a token with the key and its path', () {
      for (final (token, message) in [
        (null, 'token color.a: not in the tokens file'),
        ('#00897B', 'token color.a: not in the tokens file'),
        (<String, Object?>{}, 'token color.a: a group'),
        ({r'$value': '{color.a}'}, 'token color.a: an alias cycle'),
        ({r'$value': '{color.b}'}, 'token color.a -> color.b: an alias cycle'),
        (
          {r'$value': '{color.c}'},
          'token color.a -> color.c: not in the tokens file',
        ),
        (
          {r'$type': 'dimension', r'$value': '{color.ok}'},
          r'token color.a: $type is dimension',
        ),
        ({r'$value': '{size}'}, r'token color.a -> size: $type is dimension'),
        ({r'$value': '{untyped}'}, r'token color.a -> untyped: no $type'),
        for (final (value, message) in [
          (null, 'not a color'),
          (1, 'not a color'),
          ('teal', 'not a #rrggbb color'),
          ('#00897B80', 'not a #rrggbb color'),
          (srgb([0, 0, 0], 0.5), 'not an opaque color'),
          (srgb([0, 0, 0], '1'), 'not an opaque color'),
          (srgb([0, 0]), 'not three srgb components'),
          ({'colorSpace': 'srgb', 'hex': '#00897B'}, 'not three srgb'),
          (srgb([0, 0, 1.1]), 'not an srgb component'),
          (srgb([0, -0.1, 0]), 'not an srgb component'),
          (srgb([0, '0', 0]), 'not an srgb component'),
          ({'hex': '#00897B'}, 'not a color: no colorSpace'),
          (
            {
              'colorSpace': 'display-p3',
              'components': [0, 0, 0],
            },
            'colorSpace display-p3 needs a #rrggbb "hex"',
          ),
          ({'colorSpace': 'oklch', 'hex': '#FFF'}, 'colorSpace oklch needs'),
        ])
          ({r'$value': value}, 'token color.a: $message'),
      ]) {
        expect(
          () => readAccent({
            'color': {
              r'$type': 'color',
              'a': token,
              'b': {r'$value': '{color.a}'},
              'ok': {r'$value': '#00897B'},
            },
            'size': {r'$type': 'dimension', r'$value': 4},
            'untyped': {r'$value': '#00897B'},
          }),
          failsWith('accent', message),
          reason: '$token',
        );
      }
    });

    test('does not take a property for a token', () {
      expect(
        () => readAccent({
          r'$extensions': {
            'a': {r'$type': 'color', r'$value': '#00897B'},
          },
        }, reference: r'{$extensions.a}'),
        failsWith('accent', r'token $extensions.a: not in the tokens file'),
      );
    });

    test('rejects a reference without a tokens file', () {
      expect(
        () => read({...minimal(), 'accent': '{color.a}'}),
        failsWith('accent', 'token color.a needs the tokens file in "tokens"'),
      );
    });

    test('rejects a file that is not a JSON object, even if unused', () {
      for (final text in ['', '{', '[]', 'null', '{"\xFF": 1}']) {
        // Latin-1, so the last one is not valid UTF-8.
        File(
          '${dir.path}/tokens.json',
        ).writeAsStringSync(text, encoding: latin1);
        expect(
          () => read({...minimal(), 'tokens': 'tokens.json'}),
          failsWith('tokens', 'not a JSON object'),
        );
      }
      File('${dir.path}/tokens.json').writeAsStringSync('{\n"a": 1,\n}');
      expect(
        () => read({...minimal(), 'tokens': 'tokens.json'}),
        failsWith('tokens', 'at line 3, character 1'),
      );
    });
  });

  test('rejects a file that is not in the brand folder', () {
    expect(
      () => read({...minimal(), 'logoLight': 'missing.svg'}),
      failsOn('logoLight'),
    );
    expect(
      () => read({...minimal(), 'logoDark': 'missing.svg'}),
      failsOn('logoDark'),
    );
    for (final key in ['appIcon', 'webLoadingLogo', 'tokens']) {
      expect(() => read({...minimal(), key: 'missing.png'}), failsOn(key));
    }
    // Another brand's file exists, but it is outside this brand's folder.
    final outside = File('${dir.path}_other.svg')..writeAsStringSync('');
    addTearDown(outside.deleteSync);
    for (final path in ['../${outside.uri.pathSegments.last}', outside.path]) {
      for (final key in ['logoLight', 'tokens']) {
        expect(() => read({...minimal(), key: path}), failsOn(key));
      }
    }
  });

  test('writes a file path the way Flutter writes an asset key', () {
    File('${dir.path}/logos/light.png').createSync(recursive: true);
    for (final path in [
      './logos/light.png',
      'logos//./light.png',
      if (Platform.isWindows) r'logos\light.png',
    ]) {
      final brand = read({
        ...minimal(),
        'logoLight': path,
        'fonts': {
          'body': [
            {'file': path},
          ],
        },
      });
      expect(brand.logoLight, 'logos/light.png');
      expect(brand.fontFiles, ['logos/light.png']);
    }
  });

  test('a read brand cannot be changed', () {
    final brand = read(minimal());
    expect(() => brand.colors[BrandKey.accent] = 0, throwsUnsupportedError);
    expect(() => brand.titleFonts.clear(), throwsUnsupportedError);
    expect(() => brand.scales.clear(), throwsUnsupportedError);
    expect(
      () => brand.scales[BrandKey.radius]!.clear(),
      throwsUnsupportedError,
    );
  });

  test('reads a brand file with another name and other keys', () {
    const keys = BrandKeyMap(
      fileName: 'marca.json',
      keys: {BrandKey.name: 'nome', BrandKey.accent: 'destaque'},
    );
    final json = minimal()
      ..['nome'] = minimal()['name']
      ..['destaque'] = '#ff0000'
      ..remove('name')
      ..remove('accent');
    File('${dir.path}/marca.json').writeAsStringSync(jsonEncode(json));

    final brand = Brand.load(dir.path, keys: keys);

    expect(brand.name, 'Lumen Market');
    expect(brand.colors[BrandKey.accent], 0xFF0000);
    // Errors name the key as written in the file.
    json.remove('destaque');
    expect(
      () => Brand.fromJson(json, dir: dir.path, keys: keys),
      failsOn('destaque'),
    );
  });

  group('a brand file with its own shape:', () {
    const keys = BrandKeyMap(
      keys: {
        BrandKey.name: 'title',
        BrandKey.brand50: 'colors.lightest',
        BrandKey.brand600: 'colors.primary',
        BrandKey.navigationBackground: 'colors.menu',
        BrandKey.logoLight: 'files.logos.light',
        BrandKey.fonts: 'typefaces',
        BrandKey.radius: 'shape.corners',
      },
      fontKeys: {
        BrandFontKey.title: 'heading.files',
        BrandFontKey.body: 'text.files',
        BrandFontKey.file: 'path',
        BrandFontKey.weight: 'thickness',
        BrandFontKey.italic: 'slanted',
      },
      ignoredKeys: {'notes', 'colors.chart', 'typefaces.heading.family'},
    );

    Map<String, Object?> json({
      Map<String, Object?> colors = const {},
      Map<String, Object?> heading = const {},
      Map<String, Object?> font = const {},
    }) => {
      for (final MapEntry(:key, :value) in minimal().entries)
        if (!{'name', 'brand50', 'brand600', 'logoLight'}.contains(key))
          key: value,
      'title': 'Lumen Market',
      'notes': {'anything': 1},
      'colors': {
        'lightest': '#E8F5E9',
        'primary': '#43A047',
        'chart': 'not a color',
        ...colors,
      },
      'files': {
        'logos': {'light': 'logo.svg'},
      },
      'typefaces': {
        'heading': {
          'family': 'Serif',
          'files': [
            {'path': 'Serif-Bold.ttf', 'thickness': 700},
            {'path': 'Sans-Italic.ttf', 'slanted': true, ...font},
          ],
          ...heading,
        },
      },
      'shape': {
        'corners': {'medium': 3},
      },
    };

    Brand readOwn(Map<String, Object?> json) =>
        Brand.fromJson(json, dir: dir.path, keys: keys);

    test('reads keys inside objects and skips the ignored ones', () {
      final brand = readOwn(json());

      expect(brand.name, 'Lumen Market');
      expect(brand.colors[BrandKey.brand50], 0xE8F5E9);
      expect(brand.colors[BrandKey.navigationBackground], 0x43A047);
      expect(brand.logoLight, 'logo.svg');
      expect(brand.titleFonts, [
        (file: 'Serif-Bold.ttf', weight: 700, italic: false),
        (file: 'Sans-Italic.ttf', weight: 400, italic: true),
      ]);
      expect(brand.scales[BrandKey.radius]!['medium'], 3);
    });

    test('skips an ignored key in every font and one with a dot', () {
      final fonts = {
        'title': [
          {'file': 'Serif-Bold.ttf', 'weight': 700, 'format': 'ttf'},
          {'file': 'Sans-Italic.ttf', 'format': 'ttf'},
          {'file': 'Sans-Regular.ttf', 'weight': 500, 'format': 'ttf'},
        ],
      };
      Brand readIgnoring(Set<String> ignoredKeys) => Brand.fromJson(
        {...minimal(), 'fonts': fonts, 'com.example': 1},
        dir: dir.path,
        keys: BrandKeyMap(ignoredKeys: ignoredKeys),
      );

      expect(
        readIgnoring({'fonts.title.format', 'com.example'}).titleFonts,
        hasLength(3),
      );
      expect(
        () => readIgnoring({'fonts.title.format'}),
        failsOn('com.example'),
      );
      expect(
        () => readIgnoring({'com.example'}),
        failsOn('fonts.title[0].format'),
      );
    });

    test('does not read an ignored key with the name of a brand key', () {
      final brand = Brand.fromJson(
        {
          ...minimal(),
          'logoSymbol': {'app': 'own'},
          'spacing': 'wide',
        },
        dir: dir.path,
        keys: const BrandKeyMap(ignoredKeys: {'logoSymbol', 'spacing'}),
      );

      expect(brand.logoSymbol, isNull);
      expect(brand.scales[BrandKey.spacing]!['medium'], 16);
    });

    test('reads a scale mapped into the fonts object', () {
      Brand readType(Map<String, Object?> type) => Brand.fromJson(
        {...minimal(), 'type': type},
        dir: dir.path,
        keys: const BrandKeyMap(
          keys: {BrandKey.fonts: 'type', BrandKey.spacing: 'type.scale'},
        ),
      );
      final brand = readType({
        'title': [
          {'file': 'Sans-Regular.ttf'},
        ],
        'scale': {'small': 9},
      });

      expect(brand.titleFonts, hasLength(1));
      expect(brand.scales[BrandKey.spacing]!['small'], 9);
      expect(() => readType({'scael': 1}), failsOn('type.scael'));
    });

    test('names a wrong key as the file writes it', () {
      for (final (bad, key) in [
        (json(colors: {'primary': 'green'}), 'colors.primary'),
        (json(colors: {'primary': null}), 'colors.primary'),
        (json(colors: {'mneu': '#FFFFFF'}), 'colors.mneu'),
        (json()..['colors'] = null, 'colors.lightest'),
        (json()..['colors'] = '#FFFFFF', 'colors'),
        (json()..['note'] = 'x', 'note'),
        // Not the path: it would be accepted here and never read.
        (json()..['colors.menu'] = '#FFFFFF', 'colors.menu'),
        (json(heading: {'famly': 'x'}), 'typefaces.heading.famly'),
        (json(heading: {'files': 1}), 'typefaces.heading.files'),
        (json(font: {'thickness': 1}), 'typefaces.heading.files[1].thickness'),
        (json(font: {'slanted': 1}), 'typefaces.heading.files[1].slanted'),
        (json(font: {'path': 'no.ttf'}), 'typefaces.heading.files[1].path'),
        (json(font: {'file': 'x'}), 'typefaces.heading.files[1].file'),
      ]) {
        expect(() => readOwn(bad), failsOn(key));
      }
      expect(
        () => readOwn(json()..['colors.menu'] = '#FFFFFF'),
        throwsA(
          isA<BrandException>().having(
            (e) => e.message,
            'message',
            contains('write "menu" inside an object'),
          ),
        ),
      );
    });
  });

  test('defaults the bundle ID to an application ID that can be one', () {
    for (final (id, bundleId) in [
      ('com.example.lumen', 'com.example.lumen'),
      ('com.example.lumen_market', null),
    ]) {
      expect(read({...minimal(), 'applicationId': id}).bundleId, bundleId);
    }
  });

  test('rejects an application ID or a bundle ID of a wrong format', () {
    for (final (key, id) in [
      ('applicationId', 'lumen'),
      ('applicationId', 'com.example.'),
      ('applicationId', 'com.1example'),
      ('applicationId', 'com.example.lumen-market'),
      ('bundleId', 'lumen'),
      ('bundleId', 'com..lumen'),
      ('bundleId', 'com.example.lumen_market'),
    ]) {
      expect(() => read({...minimal(), key: id}), failsOn(key), reason: id);
    }
  });

  test('ignores the \$schema line', () {
    final json = {r'$schema': 'https://example.com/s.json', ...minimal()};
    expect(read(json).id, 'lumen');
  });

  group('brand_design_system.schema.json', () {
    final schema =
        jsonDecode(File('brand_design_system.schema.json').readAsStringSync())
            as Map<String, Object?>;
    final properties = (schema['properties']! as Map<String, Object?>)
        .cast<String, Map<String, Object?>>();

    // Only the JSON Schema keywords that the file uses.
    bool matches(Map<String, Object?> rule, Object? value) {
      expect(
        rule.keys,
        everyElement(
          isIn([
            r'$ref',
            'type',
            'enum',
            'pattern',
            'minimum',
            'items',
            'properties',
            'required',
            'additionalProperties',
            'default',
            'description',
          ]),
        ),
      );
      if (rule[r'$ref'] case final String ref) {
        final definitions = schema['definitions']! as Map<String, Object?>;
        final name = ref.substring('#/definitions/'.length);
        return matches(definitions[name]! as Map<String, Object?>, value);
      }
      if (rule['enum'] case final List<Object?> allowed) {
        return allowed.contains(value);
      }
      final type = switch (value) {
        null => 'null',
        String() => 'string',
        List() => 'array',
        Map() => 'object',
        bool() => 'boolean',
        _ => 'number',
      };
      final types = rule['type'];
      if (types is List ? !types.contains(type) : types != type) return false;
      final pattern = rule['pattern'] as String?;
      if (value is String && pattern != null) {
        return RegExp(pattern).hasMatch(value);
      }
      final minimum = rule['minimum'] as num?;
      if (value is num && minimum != null) return value >= minimum;
      if (value is Map<String, Object?>) {
        expect(rule['additionalProperties'], isFalse);
        final fields = rule['properties']! as Map<String, Object?>;
        final required = rule['required'] as List<Object?>? ?? const [];
        return required.every(value.containsKey) &&
            value.entries.every(
              (e) =>
                  fields.containsKey(e.key) &&
                  matches(fields[e.key]! as Map<String, Object?>, e.value),
            );
      }
      final items = rule['items'] as Map<String, Object?>?;
      return value is! List ||
          items == null ||
          value.every((item) => matches(items, item));
    }

    bool readerAccepts(Map<String, Object?> json) {
      try {
        read(json);
        return true;
      } on BrandException {
        return false;
      }
    }

    test('describes every key and no other', () {
      expect(properties.keys, {
        r'$schema',
        for (final key in BrandKey.values) key.name,
      });
      expect(schema['additionalProperties'], isFalse);
      for (final MapEntry(:key, :value) in properties.entries) {
        expect(value['description'], isNotEmpty, reason: key);
      }
    });

    test('requires the keys that the reader requires', () {
      expect(schema['required'], {
        for (final key in BrandKey.values)
          if (!readerAccepts(minimal()..remove(key.name))) key.name,
      });
    });

    test('gives each step of a scale the default of the reader', () {
      for (final MapEntry(:key, value: steps) in read(
        minimal(),
      ).scales.entries) {
        final fields = properties[key.name]!['properties']!;
        expect(
          (fields as Map<String, Object?>).map(
            (step, rule) => MapEntry(step, (rule! as Map)['default']),
          ),
          steps,
          reason: key.name,
        );
      }
    });

    test('accepts the values that the reader accepts', () {
      const texts = [
        'text',
        ' text ',
        '#FFD600',
        ' #ffd600 ',
        '#FFF',
        'FFD600',
        '#FFD6001',
        '#GGGGGG',
        '{color.accent}',
        ' {color.accent} ',
        '{color.accent',
        '{{color.accent}}',
        'a {color.accent}',
        '{}',
        'icon.png',
        ' ICON.PNG ',
        'iconpng',
        'icon.png.svg',
        'logo.jpg',
        ' logo.JPEG ',
        'logo.jpe',
        'com.example.a1',
        ' com.example.a_b ',
        'com.example.a-b',
        'com.1example',
        'com..example',
        'com.example.',
      ];
      // Each text is also a file, so only the rules on the value can fail.
      for (final text in texts) {
        File('${dir.path}/${text.trim()}').writeAsStringSync('{}');
      }
      File('${dir.path}/tokens.json').writeAsStringSync(
        jsonEncode({
          'color': {
            'accent': {r'$type': 'color', r'$value': '#FFD600'},
          },
        }),
      );
      final values = [
        ...texts,
        null,
        '',
        ' ',
        1,
        <Object?>[],
        ['text'],
        [' '],
        [1],
        [null],
        <String, Object?>{},
      ];
      final fonts = [
        for (final entries in [
          null,
          'text',
          <Object?>[],
          ['text'],
          [null],
          [<String, Object?>{}],
          for (final file in [null, '', ' ', 1, 'text', ' text '])
            [
              {'file': file},
            ],
          for (final weight in [
            for (var i = 0; i <= 10; i++) i * 100,
            400.0,
            450,
            '400',
            null,
          ])
            [
              {'file': 'text', 'weight': weight},
            ],
          for (final italic in [false, null, 0, 'true'])
            [
              {'file': 'text', 'italic': italic},
            ],
          [
            {'file': 'text'},
            {'file': 'text', 'italic': true},
          ],
        ]) ...[
          {'title': entries},
          {'body': entries},
        ],
      ];
      final scales = read(minimal()).scales;
      for (final key in BrandKey.values) {
        for (final value in [
          ...values,
          if (key == BrandKey.fonts) ...fonts,
          for (final step in scales[key]?.keys ?? const <String>[])
            for (final number in [0, 4, 4.5, -1, -0.5, '4', true, null])
              {step: number},
        ]) {
          expect(
            matches(properties[key.name]!, value),
            readerAccepts({
              ...minimal(),
              'tokens': 'tokens.json',
              key.name: value,
            }),
            reason: '${key.name}: ${jsonEncode(value)}',
          );
        }
      }
    });
  });

  test('the brand in example/ is valid', () {
    expect(Brand.load('example/brands/quillmoor').id, 'quillmoor');
  });

  test('load rejects a file that is not a JSON object', () {
    File('${dir.path}/brand.json').writeAsStringSync('[]');
    expect(() => Brand.load(dir.path), throwsFormatException);
  });
}
