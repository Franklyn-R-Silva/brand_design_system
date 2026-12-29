import 'dart:convert';

import 'package:brand_design_system/brand_design_system.dart';
// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

/// Serves every `.svg` and `.png` path but `missing.svg`, and records the ones
/// that were read.
class _Assets extends CachingAssetBundle {
  final read = <String>[];

  @override
  Future<ByteData> load(String key) async {
    if (key.startsWith('AssetManifest')) {
      return const StandardMessageCodec().encodeMessage(<String, Object>{})!;
    }
    read.add(key);
    if (key == 'missing.svg') throw FlutterError('Unable to load "$key".');
    return ByteData.sublistView(
      key.toLowerCase().endsWith('.svg')
          ? utf8.encode(
              '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 20">'
              '<rect width="40" height="20"/></svg>',
            )
          // A 1x1 PNG.
          : base64Decode(
              'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
              'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
            ),
    );
  }
}

void main() {
  late _Assets assets;

  setUp(() {
    assets = _Assets();
    svg.cache.clear();
    imageCache.clear();
  });

  Future<void> pump(
    WidgetTester tester,
    Brightness brightness, {
    required String light,
    required String dark,
    double? width,
  }) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: assets,
        child: MaterialApp(
          theme: ThemeData(brightness: brightness),
          home: Center(
            child: BrandLogo(
              light: light,
              dark: dark,
              width: width,
              height: 50,
              semanticLabel: 'Lumen Bakery',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (brightness, name) in [
    (Brightness.light, 'light'),
    (Brightness.dark, 'dark'),
  ]) {
    testWidgets('draws only the $name SVG in a $name theme', (tester) async {
      await pump(tester, brightness, light: 'light.svg', dark: 'dark.SVG');

      expect(assets.read, [if (name == 'light') 'light.svg' else 'dark.SVG']);
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(tester.getSize(find.byType(BrandLogo)).height, 50);
      expect(find.bySemanticsLabel('Lumen Bakery'), findsOneWidget);
    });

    testWidgets('draws only the $name PNG in a $name theme', (tester) async {
      await pump(tester, brightness, light: 'light.png', dark: 'dark.png');

      expect(assets.read, ['$name.png']);
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);
      expect(tester.getSize(find.byType(BrandLogo)).height, 50);
      expect(find.bySemanticsLabel('Lumen Bakery'), findsOneWidget);
    });
  }

  testWidgets('switches the logo when the theme does', (tester) async {
    // One file of each kind: each path decides how it is drawn.
    await pump(tester, Brightness.light, light: 'light.png', dark: 'dark.svg');
    expect(find.byType(Image), findsOneWidget);

    await pump(tester, Brightness.dark, light: 'light.png', dark: 'dark.svg');
    expect(find.byType(Image), findsNothing);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(assets.read, ['light.png', 'dark.svg']);
  });

  for (final file in ['logo.svg', 'logo.png']) {
    testWidgets('keeps $file inside the width and the height', (tester) async {
      await pump(tester, Brightness.light, light: file, dark: file, width: 50);

      expect(tester.getSize(find.byType(BrandLogo)), const Size(50, 50));
    });
  }

  testWidgets('scales an SVG to the height alone', (tester) async {
    await pump(tester, Brightness.light, light: 'logo.svg', dark: 'logo.svg');

    // The file is 40x20.
    expect(tester.getSize(find.byType(BrandLogo)), const Size(100, 50));
  });

  testWidgets('reports an SVG that fails to load, once', (tester) async {
    for (var i = 0; i < 2; i++) {
      await pump(
        tester,
        Brightness.light,
        light: 'missing.svg',
        dark: 'dark.svg',
      );
      expect(tester.takeException(), i == 0 ? isFlutterError : isNull);
    }
  });

  testWidgets('drops the old SVG when the new one fails', (tester) async {
    await pump(
      tester,
      Brightness.light,
      light: 'light.svg',
      dark: 'missing.svg',
    );
    final drawn = find.descendant(
      of: find.byType(SvgPicture),
      matching: find.byType(FittedBox),
    );
    expect(drawn, findsOneWidget);

    await pump(
      tester,
      Brightness.dark,
      light: 'light.svg',
      dark: 'missing.svg',
    );
    expect(tester.takeException(), isFlutterError);
    expect(drawn, findsNothing);
  });
}
