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
  void writeBrand({
    String accent = '#00897B',
    String brand600 = '#c25e00',
    String brand700 = '#8A3F00',
    String navigationBackground = '#00004D',
  }) {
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
        'brand600': brand600,
        'brand700': brand700,
        'accent': accent,
        'navigationBackground': navigationBackground,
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

  group('text contrast:', () {
    late Directory cwd;
    late _Lines err;

    // A successful run writes to the current directory.
    setUp(() {
      cwd = Directory.current;
      Directory.current = dir;
      err = _Lines();
    });

    tearDown(() {
      Directory.current = cwd;
      exitCode = 0;
    });

    void generateBrand([List<String> flags = const []]) => IOOverrides.runZoned(
      () =>
          generate.main(['--brand', '.', '--out', 'app_brand.dart', ...flags]),
      stdout: _Lines.new,
      stderr: () => err,
    );

    test('warns about each color that white text fails on, and writes', () {
      writeBrand();

      generateBrand();

      expect(err.lines, [
        'Warning: brand600 (#C25E00): white text has a contrast of 4.29:1, '
            'below WCAG AA (4.5:1). Use black text.',
        'Warning: accent (#00897B): white text has a contrast of 4.31:1, '
            'below WCAG AA (4.5:1). Use black text.',
      ]);
      expect(exitCode, 0);
      expect(File('app_brand.dart').existsSync(), isTrue);
      expect(Directory('assets/brand').existsSync(), isTrue);
    });

    test('checks brand700 and navigationBackground too', () {
      writeBrand(brand700: '#FFB74D', navigationBackground: '#FFFFFF');

      generateBrand();

      expect(err.lines, [
        startsWith('Warning: brand600 '),
        startsWith('Warning: brand700 '),
        startsWith('Warning: accent '),
        startsWith('Warning: navigationBackground '),
      ]);
    });

    test('rounds the ratio down, so a failing color never reads as 4.5', () {
      writeBrand(accent: '#008946');

      generateBrand();

      expect(err.lines.last, contains(' 4.49:1'));
    });

    test('--fail-on-contrast fails and writes nothing', () {
      writeBrand();

      generateBrand(['--fail-on-contrast']);

      expect(err.lines, hasLength(3));
      expect(exitCode, 1);
      expect(File('app_brand.dart').existsSync(), isFalse);
      expect(Directory('assets').existsSync(), isFalse);
    });

    test('--fail-on-contrast writes a brand that passes', () {
      writeBrand(accent: '#00695C', brand600: '#A84F00');

      generateBrand(['--fail-on-contrast']);

      expect(err.lines, isEmpty);
      expect(exitCode, 0);
      expect(File('app_brand.dart').existsSync(), isTrue);
    });

    test('a mistyped --fail-on-contrast is refused and writes nothing', () {
      writeBrand();

      generateBrand(['--fail-on-contrast=true']);

      expect(err.lines, [
        'Unknown argument: --fail-on-contrast=true',
        startsWith('Usage: '),
      ]);
      expect(exitCode, 64);
      expect(File('app_brand.dart').existsSync(), isFalse);
      expect(Directory('assets').existsSync(), isFalse);
    });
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

/// A stdout or stderr that keeps the lines written to it.
class _Lines implements Stdout {
  final lines = <String>[];

  @override
  void writeln([Object? object = '']) => lines.add('$object');

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
