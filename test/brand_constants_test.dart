import 'dart:convert';
import 'dart:io';

import 'package:brand_design_system/src/brand.dart';
import 'package:brand_design_system/src/brand_constants.dart';
import 'package:flutter_test/flutter_test.dart';

import '../bin/generate.dart' as generate;
import 'goldens/app_brand.dart';

void main() {
  late Directory dir;

  // A fictional brand, "Lumen Bakery", with every file it names.
  void writeBrand({String accent = '#00897B'}) {
    const fonts = ['fonts/Lumen-Regular.ttf', 'fonts/Lumen-Bold.ttf'];
    File('${dir.path}/brand.json').writeAsStringSync(
      jsonEncode({
        'id': 'lumen',
        'name': 'Lumen Bakery',
        'brand50': '#FFF4E5',
        'brand100': '#FFE0B2',
        'brand200': '#FFCC80',
        'brand300': '#FFB74D',
        'brand400': '#FFA726',
        'brand500': '#FB8C00',
        'brand600': '#c25e00',
        'brand700': '#8A3F00',
        'accent': accent,
        'navigationBackground': '#00004D',
        'logoLight': r'logos/light $1.png',
        'logoDark': 'logos/dark.png',
        'appIcon': 'icon.png',
        'fonts': fonts,
      }),
    );
    for (final path in [
      r'logos/light $1.png',
      'logos/dark.png',
      'icon.png',
      ...fonts,
    ]) {
      File('${dir.path}/$path').createSync(recursive: true);
    }
  }

  setUp(() => dir = Directory.systemTemp.createTempSync('brand_constants_'));

  tearDown(() => dir.deleteSync(recursive: true));

  test('writes the brand as the golden Dart class', () {
    writeBrand();

    expect(
      brandConstants(Brand.load(dir.path)),
      File('test/goldens/app_brand.dart').readAsStringSync(),
    );
    // The golden compiles, and its $ is not read as an interpolation.
    expect(AppBrand.logoLight, r'assets/brand/logos/light $1.png');
  });

  group('the command writes nothing when', () {
    // main reports failure in the exit code, which is this test process's too.
    tearDown(() => exitCode = 0);

    test('the brand is invalid', () {
      writeBrand(accent: 'teal');
      final out = File('${dir.path}/app_brand.dart');

      generate.main(['--brand', dir.path, '--out', out.path]);

      expect(exitCode, 1);
      expect(out.existsSync(), isFalse);
    });

    test('--out is a file it did not write', () {
      writeBrand();
      final out = File('${dir.path}/main.dart')
        ..writeAsStringSync('void main() {}');

      generate.main(['--brand', dir.path, '--out', out.path]);

      expect(exitCode, 1);
      expect(out.readAsStringSync(), 'void main() {}');
      expect(Directory('assets/brand').existsSync(), isFalse);
    });

    test('--out cannot be written', () {
      writeBrand();
      Directory('${dir.path}/folder.dart').createSync();

      generate.main(['--brand', dir.path, '--out', '${dir.path}/folder.dart']);

      expect(exitCode, 1);
      expect(Directory('assets/brand').existsSync(), isFalse);
    });

    test('--out is not a .dart file', () {
      writeBrand();
      final brandFile = File('${dir.path}/brand.json');
      final before = brandFile.readAsStringSync();

      generate.main(['--brand', dir.path, '--out', brandFile.path]);
      expect(exitCode, 64);
      expect(brandFile.readAsStringSync(), before);

      exitCode = 0;
      generate.main(['--brand', dir.path, '--out']);
      expect(exitCode, 64);
    });
  });
}
