import 'dart:convert';
import 'dart:io';

import 'package:brand_design_system/src/brand.dart';
import 'package:brand_design_system/src/brand_assets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late String dir;
  late String app;

  // A fictional brand, "Lumen Bakery", with every file it names.
  Brand writeBrand({String logoLight = 'logos/light.png'}) {
    File('$dir/brand.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(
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
          'accent': '#00897B',
          'logoLight': logoLight,
          'logoDark': 'logos/dark.png',
          'appIcon': 'icon.png',
          'webLoadingLogo': 'loading.svg',
          'fonts': {
            'title': [
              {'file': 'fonts/Lumen #1.ttf', 'weight': 700},
            ],
            'body': [
              {'file': 'fonts/Lumen-Regular.ttf'},
              {'file': 'fonts/Lumen-Italic.ttf', 'italic': true},
            ],
          },
        }),
      );
    for (final path in [
      logoLight,
      'logos/dark.png',
      'icon.png',
      'loading.svg',
      'fonts/Lumen #1.ttf',
      'fonts/Lumen-Regular.ttf',
      'fonts/Lumen-Italic.ttf',
    ]) {
      File('$dir/$path')
        ..createSync(recursive: true)
        ..writeAsStringSync(path);
    }
    return Brand.load(dir);
  }

  String read(String path) => File('$app/$path').readAsStringSync();

  List<String> files(String folder) =>
      Directory('$app/$folder')
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => f.path.substring(app.length + 1))
          .toList()
        ..sort();

  setUp(() {
    root = Directory.systemTemp.createTempSync('brand_assets_test');
    dir = '${root.path}/lumen';
    app = '${root.path}/app';
    Directory('$app/web').createSync(recursive: true);
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('copies only the brand files and writes the icon and splash', () {
    final brand = writeBrand();
    // Left over from brands built earlier.
    File('$app/$brandAssetsDir/other/logo.png')
      ..createSync(recursive: true)
      ..writeAsStringSync('other brand');
    File('$app/web/loading_logo.png').writeAsStringSync('other brand');

    writeBrandAssets(brand, dir: dir, app: app);

    expect(files(brandAssetsDir), [
      '$brandAssetsDir/fonts/Lumen #1.ttf',
      '$brandAssetsDir/fonts/Lumen-Italic.ttf',
      '$brandAssetsDir/fonts/Lumen-Regular.ttf',
      '$brandAssetsDir/icon.png',
      '$brandAssetsDir/logos/dark.png',
      '$brandAssetsDir/logos/light.png',
    ]);
    expect(read('$brandAssetsDir/logos/light.png'), 'logos/light.png');
    expect(files('web'), ['web/loading_logo.svg']);
    expect(read('web/loading_logo.svg'), 'loading.svg');

    final icons = read('flutter_launcher_icons.yaml');
    expect(icons, contains('image_path: "assets/brand/icon.png"'));
    expect(icons, contains('background_color: "#C25E00"'));
    final splash = read('flutter_native_splash.yaml');
    expect(splash, contains('color: "#FFF4E5"'));
    expect(splash, contains('image: "assets/brand/icon.png"'));
    expect(splash, contains('color_dark: "#8A3F00"'));
  });

  test('an app without web/ gets no web folder', () {
    Directory('$app/web').deleteSync();

    writeBrandAssets(writeBrand(), dir: dir, app: app);

    expect(Directory('$app/web').existsSync(), isFalse);
    expect(File('$app/flutter_launcher_icons.yaml').existsSync(), isTrue);
  });

  group('updateFonts', () {
    const begin = '# BEGIN brand_design_system fonts';
    const end = '# END brand_design_system fonts';

    test('replaces only the lines between the markers, at their indent', () {
      final brand = writeBrand();
      const before =
          'flutter:\n'
          '  fonts:\n'
          '  - family: Own # kept\n'
          '  $begin\n';
      const after = '  $end\n\n# last line';

      final updated = updateFonts(brand, '$before  - family: Old\n$after');

      expect(
        updated,
        '$before'
        '  - family: BrandTitle\n'
        '    fonts:\n'
        '      - asset: "assets/brand/fonts/Lumen%20%231.ttf"\n'
        '        weight: 700\n'
        '  - family: BrandBody\n'
        '    fonts:\n'
        '      - asset: "assets/brand/fonts/Lumen-Regular.ttf"\n'
        '        weight: 400\n'
        '      - asset: "assets/brand/fonts/Lumen-Italic.ttf"\n'
        '        weight: 400\n'
        '        style: italic\n'
        '$after',
      );
      expect(updateFonts(brand, updated!), updated);
      final crlf = updated.replaceAll('\n', '\r\n');
      expect(updateFonts(brand, crlf), crlf);
    });

    test('is null without markers', () {
      expect(updateFonts(writeBrand(), 'flutter:\n  fonts:\n'), isNull);
    });

    test('rejects a broken pair of markers', () {
      final brand = writeBrand();
      for (final lines in [
        [begin],
        [end],
        [end, begin],
        [begin, begin, end],
        [begin, end, end],
      ]) {
        expect(
          () => updateFonts(brand, lines.join('\n')),
          throwsA(isA<FileSystemException>()),
          reason: '$lines',
        );
      }
    });
  });

  group('refuses to empty a folder holding', () {
    for (final (name, brandDir, logo, kept) in [
      ('the brand', '/$brandAssetsDir/lumen', 'logos/light.png', 'brand.json'),
      ('a brand file', '/assets', 'brand/light.png', 'brand/light.png'),
    ]) {
      test(name, () {
        dir = '$app$brandDir';
        final brand = writeBrand(logoLight: logo);

        expect(
          () => writeBrandAssets(brand, dir: dir, app: app),
          throwsA(isA<FileSystemException>()),
        );
        expect(File('$dir/$kept').existsSync(), isTrue);
        expect(File('$app/flutter_launcher_icons.yaml').existsSync(), isFalse);
      });
    }
  });
}
