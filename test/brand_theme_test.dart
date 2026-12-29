import 'package:brand_design_system/brand_design_system.dart';
// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'goldens/app_brand.dart';

const _lumen = BrandColors(
  brand50: AppBrand.brand50,
  brand100: AppBrand.brand100,
  brand200: AppBrand.brand200,
  brand300: AppBrand.brand300,
  brand400: AppBrand.brand400,
  brand500: AppBrand.brand500,
  brand600: AppBrand.brand600,
  brand700: AppBrand.brand700,
  accent: AppBrand.accent,
  navigationBackground: AppBrand.navigationBackground,
);

List<Color> _all(BrandColors c) => [
  c.brand50,
  c.brand100,
  c.brand200,
  c.brand300,
  c.brand400,
  c.brand500,
  c.brand600,
  c.brand700,
  c.accent,
  c.navigationBackground,
];

void main() {
  test('the light theme uses the brand colors and carries them', () {
    final theme = BrandTheme.light(_lumen);

    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, AppBrand.brand600);
    expect(theme.colorScheme.onPrimary, const Color(0xFF000000));
    expect(theme.colorScheme.primaryContainer, AppBrand.brand100);
    expect(theme.colorScheme.onPrimaryContainer, const Color(0xFF000000));
    expect(theme.colorScheme.secondary, AppBrand.accent);
    expect(theme.colorScheme.onSecondary, const Color(0xFF000000));
    expect(theme.extension<BrandColors>(), same(_lumen));
  });

  test('the dark theme uses the brand colors and carries them', () {
    final theme = BrandTheme.dark(_lumen);

    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, AppBrand.brand300);
    expect(theme.colorScheme.onPrimary, const Color(0xFF000000));
    expect(theme.colorScheme.primaryContainer, AppBrand.brand700);
    expect(theme.colorScheme.onPrimaryContainer, const Color(0xFFFFFFFF));
    expect(theme.colorScheme.secondary, AppBrand.accent);
    expect(theme.colorScheme.onSecondary, const Color(0xFF000000));
    expect(theme.extension<BrandColors>(), same(_lumen));
  });

  group('BrandTheme.textTheme', () {
    TextTheme textTheme({
      List<FontWeight> title = AppBrand.titleFontWeights,
      List<FontWeight> body = AppBrand.bodyFontWeights,
    }) => BrandTheme.textTheme(
      titleFontFamily: AppBrand.titleFontFamily,
      titleFontWeights: title,
      bodyFontFamily: AppBrand.bodyFontFamily,
      bodyFontWeights: body,
    );

    List<TextStyle?> titles(TextTheme t) => [
      t.displayLarge,
      t.displayMedium,
      t.displaySmall,
      t.headlineLarge,
      t.headlineMedium,
      t.headlineSmall,
      t.titleLarge,
      t.titleMedium,
      t.titleSmall,
    ];

    List<TextStyle?> bodies(TextTheme t) => [
      t.bodyLarge,
      t.bodyMedium,
      t.bodySmall,
      t.labelLarge,
      t.labelMedium,
      t.labelSmall,
    ];

    // What the widgets get: Theme.of adds the sizes and weights of the locale.
    Future<TextTheme> shown(WidgetTester tester, ThemeData theme) async {
      late TextTheme result;
      await tester.pumpWidget(
        Theme(
          data: theme,
          child: Builder(
            builder: (context) {
              result = Theme.of(context).textTheme;
              return const SizedBox();
            },
          ),
        ),
      );
      return result;
    }

    testWidgets('sets the family and a weight it has in both themes', (
      tester,
    ) async {
      for (final build in [BrandTheme.light, BrandTheme.dark]) {
        final text = await shown(tester, build(_lumen, textTheme: textTheme()));
        final plain = await shown(tester, build(_lumen));

        for (final style in titles(text)) {
          expect(style!.fontFamily, 'BrandTitle');
          expect(style.fontWeight, FontWeight.w700);
        }
        for (final style in bodies(text)) {
          expect(style!.fontFamily, 'BrandBody');
          expect(style.fontWeight, FontWeight.w400);
        }
        expect(text.titleLarge!.fontSize, plain.titleLarge!.fontSize);
        expect(text.titleLarge!.color, plain.titleLarge!.color);
      }
    });

    test('picks the nearest weight, the lighter one on a tie', () {
      // Material asks for 400 in bodyLarge and for 500 in labelLarge.
      for (final (weights, body, label) in const [
        ([FontWeight.w400, FontWeight.w500], FontWeight.w400, FontWeight.w500),
        ([FontWeight.w700, FontWeight.w300], FontWeight.w300, FontWeight.w300),
        ([FontWeight.w600, FontWeight.w400], FontWeight.w400, FontWeight.w400),
        ([FontWeight.w100, FontWeight.w600], FontWeight.w600, FontWeight.w600),
      ]) {
        final text = textTheme(body: weights);
        expect(text.bodyLarge!.fontWeight, body, reason: '$weights');
        expect(text.labelLarge!.fontWeight, label, reason: '$weights');
      }
    });

    test('keeps the default typography for a brand without fonts', () {
      final empty = textTheme(title: const [], body: const []);

      expect(
        BrandTheme.light(_lumen, textTheme: empty).textTheme,
        BrandTheme.light(_lumen).textTheme,
      );
    });
  });

  test('BrandColors.copyWith replaces only the given colors', () {
    const red = Color(0xFFFF0000);

    expect(_all(_lumen.copyWith()), _all(_lumen));
    expect(_all(_lumen.copyWith(accent: red)), [..._all(_lumen)]..[8] = red);
  });

  test('BrandColors.lerp goes from one brand to the other', () {
    const black = Color(0xFF000000);
    const other = BrandColors(
      brand50: black,
      brand100: black,
      brand200: black,
      brand300: black,
      brand400: black,
      brand500: black,
      brand600: black,
      brand700: black,
      accent: black,
      navigationBackground: black,
    );

    expect(_all(_lumen.lerp(other, 0)), _all(_lumen));
    expect(_all(_lumen.lerp(other, 1)), _all(other));
    expect(_all(_lumen.lerp(other, 0.5)), [
      for (final color in _all(_lumen)) Color.lerp(color, black, 0.5),
    ]);
    expect(_lumen.lerp(null, 0.5), same(_lumen));
  });
}
