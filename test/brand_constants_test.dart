import 'dart:convert';
import 'dart:io';

import 'package:brand_design_system/generator.dart';
import 'package:brand_design_system/src/brand_assets.dart';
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
    String navigationActive = '#1A1A80',
    String navigationHover = '#0D0D66',
    bool fonts = true,
    String? tokens,
  }) {
    File('${dir.path}/brand.json').writeAsStringSync(
      jsonEncode({
        'id': 'lumen',
        'name': 'Lumen Bakery',
        'shortName': r'''Lumen's "$1"''',
        'company': 'Lumen Foods',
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
        'navigationActive': navigationActive,
        'navigationHover': navigationHover,
        'splashBackground': '#FFFFFF',
        'splashBackgroundDark': '#1A120B',
        'logoLight': r'logos/light $1.png',
        'logoDark': 'logos/dark.png',
        'logoSymbol': 'logos/symbol.svg',
        'appIcon': 'icon.png',
        'spacing': {'medium': 14},
        'radius': {'medium': 10, 'large': 14.5},
        'tokens': ?tokens,
        if (fonts)
          'fonts': {
            'title': [
              {'file': 'fonts/Lumen-Bold.ttf', 'weight': 700},
            ],
            'body': [
              {'file': 'fonts/Lumen-Regular.ttf'},
              {'file': 'fonts/Lumen-Italic.ttf', 'italic': true},
              {'file': 'fonts/Lumen-Bold.ttf', 'weight': 700},
            ],
          },
      }),
    );
    for (final path in [
      r'logos/light $1.png',
      'logos/dark.png',
      'logos/symbol.svg',
      'icon.png',
      'fonts/Lumen-Regular.ttf',
      'fonts/Lumen-Italic.ttf',
      'fonts/Lumen-Bold.ttf',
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
    expect(AppBrand.shortName, r'''Lumen's "$1"''');
  });

  test('writes a null document logo and symbol for a brand without them', () {
    writeBrand();
    final file = File('${dir.path}/brand.json');
    file.writeAsStringSync(
      file
          .readAsStringSync()
          .replaceFirst(r'light $1.png', 'light.svg')
          .replaceFirst('logos/symbol.svg', ''),
    );
    File('${dir.path}/logos/light.svg').createSync();

    expect(
      brandConstants(Brand.load(dir.path)),
      allOf([
        for (final name in ['logoDocument', 'logoSymbol', 'logoSymbolDark'])
          contains('static const String? $name = null;'),
      ]),
    );
  });

  group('from the app root:', () {
    late Directory cwd;
    late _Lines out;
    late _Lines err;

    // A successful run writes to the current directory.
    setUp(() {
      cwd = Directory.current;
      Directory.current = dir;
      out = _Lines();
      err = _Lines();
    });

    tearDown(() {
      Directory.current = cwd;
      exitCode = 0;
    });

    void runGenerate([List<String> flags = const []]) => IOOverrides.runZoned(
      () =>
          generate.main(['--brand', '.', '--out', 'app_brand.dart', ...flags]),
      stdout: () => out,
      stderr: () => err,
    );

    test('warns about each color that white text fails on, and writes', () {
      writeBrand();

      runGenerate();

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

      runGenerate();

      expect(err.lines, [
        startsWith('Warning: brand600 '),
        startsWith('Warning: brand700 '),
        startsWith('Warning: accent '),
        startsWith('Warning: navigationBackground '),
      ]);
    });

    test('checks an item of the navigation that has its own color', () {
      writeBrand(
        navigationBackground: '#FFFFFF',
        navigationActive: '#FFFFFF',
        navigationHover: '#FFB74D',
      );

      runGenerate();

      expect(err.lines, [
        startsWith('Warning: brand600 '),
        startsWith('Warning: accent '),
        startsWith('Warning: navigationBackground '),
        startsWith('Warning: navigationHover '),
      ]);
    });

    test('rounds the ratio down, so a failing color never reads as 4.5', () {
      writeBrand(accent: '#008946');

      runGenerate();

      expect(err.lines.last, contains(' 4.49:1'));

      // The next green passes, at 4.50.
      err.lines.clear();
      writeBrand(accent: '#008945');
      runGenerate();
      expect(err.lines.single, startsWith('Warning: brand600 '));
    });

    test('--fail-on-contrast fails and writes nothing', () {
      writeBrand();

      runGenerate(['--fail-on-contrast']);

      expect(err.lines, hasLength(3));
      expect(exitCode, 1);
      expect(File('app_brand.dart').existsSync(), isFalse);
      expect(Directory('assets').existsSync(), isFalse);
    });

    test('--fail-on-contrast writes a brand that passes', () {
      writeBrand(accent: '#00695C', brand600: '#A84F00');

      runGenerate(['--fail-on-contrast']);

      expect(err.lines, isEmpty);
      expect(exitCode, 0);
      expect(File('app_brand.dart').existsSync(), isTrue);
    });

    test('a mistyped --fail-on-contrast is refused and writes nothing', () {
      writeBrand();

      runGenerate(['--fail-on-contrast=true']);

      expect(err.lines, [
        'Unknown argument: --fail-on-contrast=true',
        startsWith('Usage: '),
      ]);
      expect(exitCode, 64);
      expect(File('app_brand.dart').existsSync(), isFalse);
      expect(Directory('assets').existsSync(), isFalse);
    });

    // Every path under the app, with the content of the files.
    Map<String, String> snapshot() => {
      for (final entity in Directory('.').listSync(recursive: true))
        entity.path: entity is File ? entity.readAsStringSync() : '',
    };

    // Runs --check, which must write nothing, and returns the stale paths.
    List<String> check([List<String> flags = const []]) {
      final before = snapshot();
      err.lines.clear();
      exitCode = 0;
      runGenerate(['--check', ...flags]);
      expect(snapshot(), before);
      return [
        for (final line in err.lines)
          if (line.startsWith('  ')) line.trim(),
      ];
    }

    test('--check passes right after a run', () {
      writeBrand();
      Directory('web').createSync();
      runGenerate();

      expect(check(), isEmpty);
      expect(exitCode, 0);
    });

    test('warns about a favicon.ico, which it leaves alone', () {
      writeBrand(accent: '#00695C', brand600: '#A84F00');
      File('web/favicon.ico')
        ..createSync(recursive: true)
        ..writeAsStringSync('other brand');
      final warning = startsWith('Warning: web/favicon.ico: ');

      runGenerate();
      expect(err.lines, [warning]);
      expect(File('web/favicon.ico').readAsStringSync(), 'other brand');

      expect(check(), isEmpty);
      expect(err.lines, [warning]);
      expect(exitCode, 0);
    });

    test('--check ignores CRLF only in the text files it writes', () {
      writeBrand();
      File('icon.png').writeAsStringSync('a\nb');
      runGenerate();
      void toCrlf(String path) {
        final file = File(path);
        final text = file.readAsStringSync();
        expect(text, contains('\n'));
        file.writeAsStringSync(text.replaceAll('\n', '\r\n'));
      }

      toCrlf('app_brand.dart');
      toCrlf('flutter_launcher_icons.yaml');
      toCrlf('flutter_native_splash.yaml');
      expect(check(), isEmpty);
      expect(exitCode, 0);

      toCrlf('assets/brand/icon.png');
      expect(check(), ['assets/brand/icon.png']);
      expect(exitCode, 1);
    });

    test('--check lists every file a first run would write', () {
      writeBrand();
      Directory('web').createSync();

      expect(check(), [
        'app_brand.dart',
        'assets/brand/fonts/Lumen-Bold.ttf',
        'assets/brand/fonts/Lumen-Italic.ttf',
        'assets/brand/fonts/Lumen-Regular.ttf',
        'assets/brand/icon.png',
        'assets/brand/logos/dark.png',
        r'assets/brand/logos/light $1.png',
        'assets/brand/logos/symbol.svg',
        'flutter_launcher_icons.yaml',
        'flutter_native_splash.yaml',
        'web/loading_logo.png',
      ]);
      expect(err.lines.last, contains('without --check'));
      expect(exitCode, 1);
    });

    test('--check lists changed, missing and leftover files', () {
      writeBrand();
      Directory('web').createSync();
      runGenerate();
      writeBrand(brand600: '#A84F00'); // Both the constants and the icons.
      File('icon.png').writeAsStringSync('new icon');
      File('assets/brand/logos/dark.png').deleteSync();
      File('assets/brand/other.png').createSync();
      File('web/loading_logo.svg').createSync();

      expect(check(), [
        'app_brand.dart',
        'assets/brand/icon.png',
        'assets/brand/logos/dark.png',
        'assets/brand/other.png',
        'flutter_launcher_icons.yaml',
        'web/loading_logo.svg',
      ]);
      expect(exitCode, 1);

      runGenerate();
      expect(check(), isEmpty);
      expect(exitCode, 0);
    });

    test('warns about and checks the colors of the tokens file', () {
      void writeToken(String value) => File('tokens.json').writeAsStringSync(
        jsonEncode({
          'teal': {r'$type': 'color', r'$value': value},
        }),
      );
      writeBrand(accent: '{teal}', tokens: 'tokens.json');
      writeToken('#00897B');

      runGenerate();

      expect(err.lines.last, startsWith('Warning: accent (#00897B): '));
      expect(
        Directory(
          'assets/brand',
        ).listSync(recursive: true).where((e) => e.path.contains('tokens')),
        isEmpty,
      );
      expect(check(), isEmpty);
      expect(exitCode, 0);

      writeToken('#00695C');
      expect(check(), ['app_brand.dart']);
      expect(exitCode, 1);

      writeToken('teal');
      final before = snapshot();
      exitCode = 0;
      runGenerate();
      expect(
        err.lines.last,
        'Brand .: accent: token teal: not a #rrggbb color: "teal"',
      );
      expect(exitCode, 1);
      expect(snapshot(), before);
    });

    test('without markers, prints the fonts and leaves pubspec.yaml', () {
      writeBrand();
      final pubspec = File('pubspec.yaml')..writeAsStringSync('name: app\n');

      runGenerate();

      expect(pubspec.readAsStringSync(), 'name: app\n');
      expect(out.lines, contains(fontsBlock(Brand.load('.'))));
      expect(check(), isEmpty);
      expect(exitCode, 0);
    });

    test('a script of the app reads its own brand file', () {
      writeBrand();
      final json =
          jsonDecode(File('brand.json').readAsStringSync())
              as Map<String, Object?>;
      json['colors'] = {'highlight': json.remove('accent'), 'chart': 1};
      File('company.json').writeAsStringSync(jsonEncode(json));
      File('brand.json').deleteSync();
      final args = ['--brand', '.', '--out', 'app_brand.dart'];
      void run(BrandKeyMap keys) => IOOverrides.runZoned(
        () => generateBrand(args, keys: keys),
        stdout: () => out,
        stderr: () => err,
      );
      const keys = {BrandKey.accent: 'colors.highlight'};

      run(const BrandKeyMap(fileName: 'company.json', keys: keys));
      expect(err.lines.single, startsWith('Brand .: colors.chart: not one of'));
      expect(exitCode, 1);
      expect(File('app_brand.dart').existsSync(), isFalse);

      exitCode = 0;
      run(
        const BrandKeyMap(
          fileName: 'company.json',
          keys: keys,
          ignoredKeys: {'colors.chart'},
        ),
      );
      expect(exitCode, 0);
      expect(err.lines.last, startsWith('Warning: colors.highlight ('));
      expect(
        File('app_brand.dart').readAsStringSync(),
        contains('Color accent = Color(0xFF00897B)'),
      );
    });

    test("a script adds the app's own icon and splash settings", () {
      writeBrand();
      void run({
        List<String> flags = const [],
        Map<String, Object?> nativeSplash = const {
          'fullscreen': true,
          'web': false,
          'color': '#000000',
          'android_12': {'icon_background_color': '#FFFFFF'},
        },
      }) => IOOverrides.runZoned(
        () => generateBrand(
          ['--brand', '.', '--out', 'app_brand.dart', ...flags],
          nativeSplash: nativeSplash,
          launcherIcons: {
            'min_sdk_android': 21,
            'web': {'generate': false},
            'macos': {'generate': true, 'image_path': 'mac.png'},
          },
        ),
        stdout: () => out,
        stderr: () => err,
      );

      run();

      expect(
        File('flutter_native_splash.yaml').readAsStringSync(),
        endsWith('''
flutter_native_splash:
  color: "#000000"
  image: "assets/brand/icon.png"
  color_dark: "#1A120B"
  android_12:
    color: "#FFFFFF"
    color_dark: "#1A120B"
    icon_background_color: "#FFFFFF"
  fullscreen: true
  web: false
'''),
      );
      expect(
        File('flutter_launcher_icons.yaml').readAsStringSync(),
        endsWith('''
  web:
    generate: false
    image_path: "assets/brand/icon.png"
    background_color: "#C25E00"
    theme_color: "#C25E00"
  min_sdk_android: 21
  macos:
    generate: true
    image_path: "mac.png"
'''),
      );

      run(flags: ['--check']);
      expect(exitCode, 0);

      run(flags: ['--check'], nativeSplash: {'fullscreen': true});
      expect(err.lines, contains('  flutter_native_splash.yaml'));
      expect(exitCode, 1);

      // A map read from a YAML file has no String keys as far as Dart knows.
      run(
        nativeSplash: {
          'android_12': <dynamic, dynamic>{'icon_background_color': '#FFFFFF'},
        },
      );
      final written = File('flutter_native_splash.yaml').readAsStringSync();
      expect(
        written,
        endsWith('''
  android_12:
    color: "#FFFFFF"
    color_dark: "#1A120B"
    icon_background_color: "#FFFFFF"
'''),
      );

      run(
        nativeSplash: {
          'info_plist_files': {'ios/Runner/Info.plist'},
        },
      );
      expect(err.lines.last, contains('info_plist_files: not a JSON value'));
      expect(exitCode, 1);
      expect(File('flutter_native_splash.yaml').readAsStringSync(), written);

      // The tool ignores the background image unless the color is null.
      run(nativeSplash: {'background_image': 'bg.png', 'color': null});
      expect(
        File('flutter_native_splash.yaml').readAsStringSync(),
        allOf(
          contains('\n  color: null\n'),
          contains('\n  background_image: "bg.png"\n'),
        ),
      );
    });

    test('without fonts, prints nothing to paste', () {
      writeBrand(fonts: false);

      runGenerate();

      expect(out.lines.join('\n'), isNot(contains('fonts')));
      expect(
        File('app_brand.dart').readAsStringSync(),
        allOf(
          contains('titleFontWeights = [];'),
          contains('bodyFontWeights = [];'),
        ),
      );
    });

    test('with markers, updates and checks the fonts in pubspec.yaml', () {
      writeBrand();
      final pubspec = File('pubspec.yaml');
      final updated =
          'name: app\nflutter:\n  fonts:\n${fontsBlock(Brand.load('.'))}\n';
      pubspec.writeAsStringSync(updated.replaceFirst('700', '600'));
      runGenerate(['--check']);
      expect(err.lines, contains('  pubspec.yaml'));

      runGenerate();

      expect(pubspec.readAsStringSync(), updated);
      // Up to date, so not touched: a newer file makes pub resolve again.
      final old = DateTime(2020);
      pubspec.setLastModifiedSync(old);
      runGenerate();
      expect(pubspec.lastModifiedSync(), old);
      expect(out.lines.join('\n'), isNot(contains('paste')));
      expect(check(), isEmpty);
      expect(exitCode, 0);

      writeBrand(fonts: false);
      expect(check(), contains('pubspec.yaml'));
      expect(exitCode, 1);
    });

    test('broken markers fail and write nothing', () {
      writeBrand();
      final block = fontsBlock(Brand.load('.'));
      File('pubspec.yaml').writeAsStringSync(block.split('\n').first);
      final before = snapshot();

      runGenerate();

      expect(err.lines.last, contains('pubspec.yaml'));
      expect(exitCode, 1);
      expect(snapshot(), before);
      expect(check(), isEmpty);
      expect(exitCode, 1);
    });

    for (final path in ['app_brand.dart', 'gen/app_brand.dart']) {
      test('writes and checks an --out at assets/brand/$path', () {
        writeBrand();
        final args = ['--brand', '.', '--out', './assets/brand/$path'];
        IOOverrides.runZoned(
          () {
            generate.main(args);
            generate.main(args);
            generate.main([...args, '--check']);
          },
          stdout: _Lines.new,
          stderr: () => err,
        );

        expect(err.lines, everyElement(startsWith('Warning: ')));
        expect(exitCode, 0);
      });
    }

    test('--check fails on a bad brand, a foreign --out and the contrast', () {
      writeBrand();
      runGenerate();
      expect(check(['--fail-on-contrast']), isEmpty);
      expect(err.lines.last, contains('--fail-on-contrast'));
      expect(exitCode, 1);

      writeBrand(accent: 'teal');
      expect(check(), isEmpty);
      expect(err.lines.single, contains('accent: not a #rrggbb color'));
      expect(exitCode, 1);

      writeBrand();
      File('app_brand.dart').writeAsStringSync('void main() {}');
      expect(check(), isEmpty);
      expect(err.lines.last, contains('--out is not a file this wrote'));
      expect(exitCode, 1);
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

    test("an icon yaml is the app's own", () {
      writeBrand();
      final yaml = File('${dir.path}/flutter_launcher_icons.yaml')
        ..writeAsStringSync('# mine');
      final old = Directory.current;
      Directory.current = dir;
      addTearDown(() => Directory.current = old);

      generate.main(['--brand', '.', '--out', 'gen/app_brand.dart']);

      expect(exitCode, 1);
      expect(yaml.readAsStringSync(), '# mine');
      expect(Directory('${dir.path}/gen').existsSync(), isFalse);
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
