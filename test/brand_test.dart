import 'dart:convert';
import 'dart:io';

import 'package:brand_design_system/src/brand.dart';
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
    final brand = read({
      ...minimal(),
      'shortName': 'Lumen',
      'navigationBackground': '#1A237E',
      'logoDark': 'logo_dark.svg',
      'webLoadingLogo': 'loading.svg',
      'fonts': ['Sans-Regular.ttf'],
    });

    expect(brand.id, 'lumen');
    expect(brand.name, 'Lumen Market');
    expect(brand.shortName, 'Lumen');
    expect(brand.colors[BrandKey.brand50], 0xE8F5E9);
    expect(brand.colors[BrandKey.brand600], 0x43A047);
    expect(brand.colors[BrandKey.accent], 0xFFD600);
    expect(brand.colors[BrandKey.navigationBackground], 0x1A237E);
    expect(brand.colors, hasLength(10));
    expect(brand.logoLight, 'logo.svg');
    expect(brand.logoDark, 'logo_dark.svg');
    expect(brand.appIcon, 'icon.png');
    expect(brand.webLoadingLogo, 'loading.svg');
    expect(brand.fonts, ['Sans-Regular.ttf']);
  });

  test('fills the optional keys with their defaults', () {
    final brand = read({...minimal(), 'shortName': ' ', 'logoDark': null});

    expect(brand.shortName, 'Lumen Market');
    expect(brand.colors[BrandKey.navigationBackground], 0x43A047);
    expect(brand.logoDark, 'logo.svg');
    expect(brand.webLoadingLogo, 'logo.svg');
    expect(brand.fonts, isEmpty);
  });

  test('rejects a required key that is missing or empty', () {
    expect(() => read(minimal()..remove('id')), failsOn('id'));
    expect(() => read({...minimal(), 'name': '  '}), failsOn('name'));
    expect(() => read({...minimal(), 'brand300': ''}), failsOn('brand300'));
    expect(() => read(minimal()..remove('logoLight')), failsOn('logoLight'));
    expect(() => read(minimal()..remove('appIcon')), failsOn('appIcon'));
  });

  test('rejects a value of the wrong type', () {
    expect(() => read({...minimal(), 'name': 42}), failsOn('name'));
    expect(() => read({...minimal(), 'fonts': 'a.ttf'}), failsOn('fonts'));
    expect(
      () => read({
        ...minimal(),
        'fonts': [1],
      }),
      failsOn('fonts[0]'),
    );
  });

  test('rejects an app icon that is not a .png', () {
    expect(
      () => read({...minimal(), 'appIcon': 'logo.svg'}),
      failsOn('appIcon'),
    );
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

  test('rejects a file that is not in the brand folder', () {
    expect(
      () => read({...minimal(), 'logoLight': 'missing.svg'}),
      failsOn('logoLight'),
    );
    expect(
      () => read({...minimal(), 'logoDark': 'missing.svg'}),
      failsOn('logoDark'),
    );
    for (final key in ['appIcon', 'webLoadingLogo']) {
      expect(() => read({...minimal(), key: 'missing.png'}), failsOn(key));
    }
    expect(
      () => read({
        ...minimal(),
        'fonts': ['Sans-Regular.ttf', 'Sans-Bold.ttf'],
      }),
      failsOn('fonts[1]'),
    );
    // Another brand's file exists, but it is outside this brand's folder.
    final outside = File('${dir.path}_other.svg')..writeAsStringSync('');
    addTearDown(outside.deleteSync);
    for (final path in ['../${outside.uri.pathSegments.last}', outside.path]) {
      expect(
        () => read({...minimal(), 'logoLight': path}),
        failsOn('logoLight'),
      );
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
        'fonts': [path],
      });
      expect(brand.logoLight, 'logos/light.png');
      expect(brand.fonts, ['logos/light.png']);
    }
  });

  test('a read brand cannot be changed', () {
    final brand = read(minimal());
    expect(() => brand.colors[BrandKey.accent] = 0, throwsUnsupportedError);
    expect(() => brand.fonts.add('x.ttf'), throwsUnsupportedError);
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

  test('load rejects a file that is not a JSON object', () {
    File('${dir.path}/brand.json').writeAsStringSync('[]');
    expect(() => Brand.load(dir.path), throwsFormatException);
  });
}
