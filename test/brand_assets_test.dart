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
  Brand writeBrand({
    String logoLight = 'logos/light.png',
    String webLoadingLogo = 'loading.svg',
  }) {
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
          'brand700': '#003F00',
          'accent': '#00897B',
          'logoLight': logoLight,
          'logoDark': 'logos/dark.png',
          'appIcon': 'icon.png',
          'webLoadingLogo': webLoadingLogo,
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
      webLoadingLogo,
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

    // The whole files: the two tools ignore a key they do not know.
    expect(read('flutter_launcher_icons.yaml'), '''
# Written by `dart run brand_design_system:generate` or a script
# that calls it; edits are overwritten.
flutter_launcher_icons:
  android: false
  ios: false
  remove_alpha_ios: true
  image_path: "assets/brand/icon.png"
  adaptive_icon_foreground: "assets/brand/icon.png"
  adaptive_icon_background: "#FFF4E5"
  web:
    generate: true
    image_path: "assets/brand/icon.png"
    background_color: "#C25E00"
    theme_color: "#C25E00"
''');
    expect(read('flutter_native_splash.yaml'), '''
# Written by `dart run brand_design_system:generate` or a script
# that calls it; edits are overwritten.
flutter_native_splash:
  color: "#FFF4E5"
  image: "assets/brand/icon.png"
  color_dark: "#003F00"
  android_12:
    color: "#FFF4E5"
    color_dark: "#003F00"
''');
  });

  test('puts the splash on its own colors', () {
    writeBrand();
    final file = File('$dir/brand.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    json['splashBackground'] = '#FFFFFF';
    json['splashBackgroundDark'] = '#1a120b';
    file.writeAsStringSync(jsonEncode(json));

    writeBrandAssets(Brand.load(dir), dir: dir, app: app);

    expect(
      read('flutter_native_splash.yaml'),
      endsWith('''
flutter_native_splash:
  color: "#FFFFFF"
  image: "assets/brand/icon.png"
  color_dark: "#1A120B"
  android_12:
    color: "#FFFFFF"
    color_dark: "#1A120B"
'''),
    );
  });

  test('gives the adaptive icon and the splash images of their own', () {
    writeBrand();
    final file = File('$dir/brand.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    json['appIconForeground'] = 'icon/front.png';
    json['appIconBackground'] = '#1a120b';
    json['splashImage'] = 'splash/old.png';
    json['splashImageAndroid12'] = 'splash/round.png';
    file.writeAsStringSync(jsonEncode(json));
    for (final path in [
      'icon/front.png',
      'splash/old.png',
      'splash/round.png',
    ]) {
      File('$dir/$path').createSync(recursive: true);
    }

    writeBrandAssets(Brand.load(dir), dir: dir, app: app);

    expect(
      files(brandAssetsDir),
      containsAll([
        '$brandAssetsDir/icon/front.png',
        '$brandAssetsDir/splash/old.png',
        '$brandAssetsDir/splash/round.png',
      ]),
    );
    expect(
      read('flutter_launcher_icons.yaml'),
      contains('''
  image_path: "assets/brand/icon.png"
  adaptive_icon_foreground: "assets/brand/icon/front.png"
  adaptive_icon_background: "#1A120B"
'''),
    );
    expect(
      read('flutter_native_splash.yaml'),
      endsWith('''
flutter_native_splash:
  color: "#FFF4E5"
  image: "assets/brand/splash/old.png"
  color_dark: "#003F00"
  android_12:
    color: "#FFF4E5"
    image: "assets/brand/splash/round.png"
    color_dark: "#003F00"
'''),
    );
  });

  test('points index.html at the loading logo, and only there', () {
    const page =
        '<meta charset="latin1"> \xE9\r\n'
        '<style>.loading_logo.svg, .loading_logo.hidden {}</style>\r\n'
        '<link href="/app/loading_logo.webp?v=2">\r\n'
        '<img id="loading_logo" src="loading_logo.PNG">\n'
        '<img src="my_loading_logo.png"><img src="loading_logo_old.png">\n'
        '<img src="images/loading_logo.png">'
        '<img src="https://cdn.example.com/loading_logo.png">'
        '<img src="assets/assets/images/loading_logo.png">'
        '<img src="my%20c%C3%B3pias/loading_logo.png"><img src="50%/loading_logo.png">'
        '<script>loading_logo.remove()</script>';
    // The app's own images, which only share the name. The ones in assets/ are
    // not in web/: Flutter puts them there in the build.
    for (final folder in ['images', 'my cópias', '50%']) {
      File('$app/web/$folder/loading_logo.png').createSync(recursive: true);
    }
    final index = File('$app/web/index.html')
      ..writeAsBytesSync(latin1.encode(page));
    final brand = writeBrand();
    expect(
      staleBrandAssets(brand, dir: dir, app: app),
      contains('web/index.html'),
    );

    writeBrandAssets(brand, dir: dir, app: app);

    expect(
      latin1.decode(index.readAsBytesSync()),
      page
          .replaceFirst('/loading_logo.webp', '/loading_logo.svg')
          .replaceFirst('"loading_logo.PNG', '"loading_logo.svg'),
    );
    expect(staleBrandAssets(brand, dir: dir, app: app), isEmpty);
    // Up to date, so not touched.
    final old = DateTime(2020);
    index.setLastModifiedSync(old);
    writeBrandAssets(brand, dir: dir, app: app);
    expect(index.lastModifiedSync(), old);
  });

  test('replaces an apple-touch-icon.png the app has', () {
    final brand = writeBrand();
    const path = 'web/icons/apple-touch-icon.png';
    File('$app/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync('other brand');
    expect(staleBrandAssets(brand, dir: dir, app: app), contains(path));

    writeBrandAssets(brand, dir: dir, app: app);

    expect(read(path), 'icon.png');
    expect(staleBrandAssets(brand, dir: dir, app: app), isEmpty);
  });

  test('copies the horizontal and the document logo and the symbols', () {
    writeBrand();
    final file = File('$dir/brand.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    json['logoHorizontalDark'] = 'logos/wide.svg';
    json['logoDocument'] = 'logos/print.jpg';
    json['logoSymbol'] = 'logos/symbol.svg';
    json['logoSymbolDark'] = 'logos/symbol_dark.svg';
    file.writeAsStringSync(jsonEncode(json));
    File('$dir/logos/wide.svg').createSync();
    File('$dir/logos/print.jpg').createSync();
    File('$dir/logos/symbol.svg').createSync();
    File('$dir/logos/symbol_dark.svg').createSync();

    writeBrandAssets(Brand.load(dir), dir: dir, app: app);

    expect(
      files('$brandAssetsDir/logos'),
      containsAll([
        '$brandAssetsDir/logos/print.jpg',
        '$brandAssetsDir/logos/symbol.svg',
        '$brandAssetsDir/logos/symbol_dark.svg',
        '$brandAssetsDir/logos/wide.svg',
      ]),
    );
  });

  test('an app without web/ gets no web folder', () {
    Directory('$app/web').deleteSync();

    writeBrandAssets(writeBrand(), dir: dir, app: app);

    expect(Directory('$app/web').existsSync(), isFalse);
    expect(File('$app/flutter_launcher_icons.yaml').existsSync(), isTrue);
  });

  test('replaces only its own loading logo, with or without an extension', () {
    File('$app/web/loading_logo_old.png').writeAsStringSync('kept');
    for (final (logo, copy) in [
      ('v1.0/loading', 'web/loading_logo'),
      ('loading.svg', 'web/loading_logo.svg'),
    ]) {
      writeBrandAssets(
        writeBrand(webLoadingLogo: logo),
        dir: dir,
        app: app,
      );

      expect(files('web'), [copy, 'web/loading_logo_old.png']);
      expect(read(copy), logo);
    }
  });

  test('turns on the icons only of the platforms the app has', () {
    final brand = writeBrand();
    Directory('$app/android').createSync();
    writeBrandAssets(brand, dir: dir, app: app);
    expect(
      read('flutter_launcher_icons.yaml'),
      allOf(contains('\n  android: true\n'), contains('\n  ios: false\n')),
    );

    Directory('$app/ios').createSync();
    writeBrandAssets(brand, dir: dir, app: app);
    expect(read('flutter_launcher_icons.yaml'), contains('\n  ios: true\n'));
  });

  for (final name in [
    'flutter_launcher_icons.yaml',
    'flutter_native_splash.yaml',
  ]) {
    test("refuses to replace the app's own $name", () {
      final brand = writeBrand();
      File('$app/$name').writeAsStringSync('# mine');

      expect(
        () => writeBrandAssets(brand, dir: dir, app: app),
        throwsA(isA<FileSystemException>()),
      );
      expect(read(name), '# mine');
      expect(Directory('$app/$brandAssetsDir').existsSync(), isFalse);
    });
  }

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

  test('updateAssets replaces only the lines between the markers', () {
    final brand = writeBrand(logoLight: 'img/light #1.png');
    const begin = '# BEGIN brand_design_system assets';
    const end = '# END brand_design_system assets';
    const before = 'flutter:\n  assets:\n  - own/ # kept\n  $begin\n';
    const after = '  $end\n\n# last line';

    final updated = updateAssets(brand, '$before  - assets/brand/old/\n$after');

    expect(
      updated,
      '$before'
      '  - path: "assets/brand/img/light #1.png"\n'
      '  - path: "assets/brand/logos/dark.png"\n'
      '  - path: "assets/brand/icon.png"\n'
      '$after',
    );
    final crlf = updated!.replaceAll('\n', '\r\n');
    expect(updateAssets(brand, crlf), crlf);
    expect(updateAssets(brand, 'flutter:\n  assets:\n'), isNull);
    expect(
      () => updateAssets(brand, begin),
      throwsA(isA<FileSystemException>()),
    );
  });

  group('undeclaredAssets', () {
    const images = [
      'assets/brand/logos/light.png',
      'assets/brand/logos/dark.png',
      'assets/brand/icon.png',
    ];
    const fonts = [
      'assets/brand/fonts/Lumen #1.ttf',
      'assets/brand/fonts/Lumen-Regular.ttf',
      'assets/brand/fonts/Lumen-Italic.ttf',
    ];
    const folders =
        'flutter:\n'
        '  assets:\n'
        '    - assets/brand/ # the icon\n'
        '    - path: assets/brand/logos/\n'
        '      flavors: [free]\n';

    for (final (name, pubspec, expected) in [
      ('nothing declared', 'name: app\n', [...images, ...fonts]),
      ('an empty flutter section', 'flutter:\n', [...images, ...fonts]),
      ('folders', folders, fonts),
      ('a folder of fonts', '$folders    - assets/brand/fonts/\n', isEmpty),
      (
        'files and the fonts as URIs',
        'flutter:\n'
            '  assets: ["assets/brand/icon.png", assets/brand/logos/dark.png]\n'
            '  fonts:\n'
            '    - family: Own\n'
            '      fonts:\n'
            '        - asset: assets/brand/fonts/Lumen%20%231.ttf\n',
        [images.first, ...fonts.skip(1)],
      ),
      (
        'a parent folder, a comment and another section',
        'flutter:\n'
            '  assets:\n'
            '    - assets/\n'
            '    - assets/brand/logos\n'
            '    # - assets/brand/logos/\n'
            'flutter_launcher_icons:\n'
            '  image_path: assets/brand/icon.png\n',
        [...images, ...fonts],
      ),
    ]) {
      test('with $name', () {
        expect(undeclaredAssets(writeBrand(), pubspec), expected);
      });
    }

    test('finds nothing missing in the blocks', () {
      final brand = writeBrand(logoLight: 'img/100% light #1.png');
      expect(
        undeclaredAssets(
          brand,
          'flutter:\n  assets:\n${assetsBlock(brand)}\n'
          '  fonts:\n${fontsBlock(brand)}\n',
        ),
        isEmpty,
      );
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

    test('the brand, behind a symlink', () {
      final link = dir;
      dir = '$app/$brandAssetsDir/lumen';
      writeBrand();
      Link(link).createSync(dir);
      final brand = Brand.load(link);

      expect(
        () => writeBrandAssets(brand, dir: link, app: app),
        throwsA(isA<FileSystemException>()),
      );
      expect(File('$dir/brand.json').existsSync(), isTrue);
    }, testOn: '!windows');
  });
}
