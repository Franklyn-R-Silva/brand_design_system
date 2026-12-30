import 'package:brand_design_system/brand_design_system.dart';
import 'package:brand_design_system/src/contrast.dart';
// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
  navigationActive: AppBrand.navigationActive,
  navigationHover: AppBrand.navigationHover,
  splashBackground: AppBrand.splashBackground,
  splashBackgroundDark: AppBrand.splashBackgroundDark,
);

const _lumenScales = BrandScales(
  spacingExtraSmall: AppBrand.spacingExtraSmall,
  spacingSmall: AppBrand.spacingSmall,
  spacingMedium: AppBrand.spacingMedium,
  spacingLarge: AppBrand.spacingLarge,
  spacingExtraLarge: AppBrand.spacingExtraLarge,
  radiusExtraSmall: AppBrand.radiusExtraSmall,
  radiusSmall: AppBrand.radiusSmall,
  radiusMedium: AppBrand.radiusMedium,
  radiusLarge: AppBrand.radiusLarge,
  radiusExtraLarge: AppBrand.radiusExtraLarge,
  elevationLevel1: AppBrand.elevationLevel1,
  elevationLevel2: AppBrand.elevationLevel2,
  elevationLevel3: AppBrand.elevationLevel3,
  elevationLevel4: AppBrand.elevationLevel4,
  elevationLevel5: AppBrand.elevationLevel5,
);

// A different color in each role, so a mix-up between two of them shows.
const _other = BrandColors(
  brand50: Color(0xFF000001),
  brand100: Color(0xFF000002),
  brand200: Color(0xFF000003),
  brand300: Color(0xFF000004),
  brand400: Color(0xFF000005),
  brand500: Color(0xFF000006),
  brand600: Color(0xFF000007),
  brand700: Color(0xFF000008),
  accent: Color(0xFF000009),
  navigationBackground: Color(0xFF00000A),
  navigationActive: Color(0xFF00000B),
  navigationHover: Color(0xFF00000C),
  splashBackground: Color(0xFF00000D),
  splashBackgroundDark: Color(0xFF00000E),
);

const _otherScales = BrandScales(
  spacingExtraSmall: 100,
  spacingSmall: 101,
  spacingMedium: 102,
  spacingLarge: 103,
  spacingExtraLarge: 104,
  radiusExtraSmall: 105,
  radiusSmall: 106,
  radiusMedium: 107,
  radiusLarge: 108,
  radiusExtraLarge: 109,
  elevationLevel1: 110,
  elevationLevel2: 111,
  elevationLevel3: 112,
  elevationLevel4: 113,
  elevationLevel5: 114,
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
  c.navigationActive,
  c.navigationHover,
  c.splashBackground,
  c.splashBackgroundDark,
];

List<double> _steps(BrandScales s) => [
  s.spacingExtraSmall,
  s.spacingSmall,
  s.spacingMedium,
  s.spacingLarge,
  s.spacingExtraLarge,
  s.radiusExtraSmall,
  s.radiusSmall,
  s.radiusMedium,
  s.radiusLarge,
  s.radiusExtraLarge,
  s.elevationLevel1,
  s.elevationLevel2,
  s.elevationLevel3,
  s.elevationLevel4,
  s.elevationLevel5,
];

void main() {
  test('the light theme uses the brand colors and carries them', () {
    // Dark enough to read on every surface, so the theme keeps them.
    const brown = Color(0xFF8A3F00);
    const teal = Color(0xFF00695C);
    final colors = _lumen.copyWith(brand600: brown, accent: teal);
    final theme = BrandTheme.light(colors);

    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, brown);
    expect(theme.colorScheme.onPrimary, const Color(0xFFFFFFFF));
    expect(theme.colorScheme.primaryContainer, AppBrand.brand100);
    expect(theme.colorScheme.onPrimaryContainer, const Color(0xFF000000));
    expect(theme.colorScheme.secondary, teal);
    expect(theme.colorScheme.onSecondary, const Color(0xFFFFFFFF));
    expect(theme.extension<BrandColors>(), same(colors));
  });

  test('the dark theme uses the brand colors and carries them', () {
    // Light enough to read on every surface, so the theme keeps it.
    const teal = Color(0xFF4DB6AC);
    final colors = _lumen.copyWith(accent: teal);
    final theme = BrandTheme.dark(colors);

    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, AppBrand.brand300);
    expect(theme.colorScheme.onPrimary, const Color(0xFF000000));
    expect(theme.colorScheme.primaryContainer, AppBrand.brand700);
    expect(theme.colorScheme.onPrimaryContainer, const Color(0xFFFFFFFF));
    expect(theme.colorScheme.secondary, teal);
    expect(theme.colorScheme.onSecondary, const Color(0xFF000000));
    expect(theme.extension<BrandColors>(), same(colors));
  });

  test('text in the primary and secondary colors reads on every surface', () {
    final yellow = _lumen.copyWith(
      brand600: const Color(0xFFFDD835),
      accent: const Color(0xFFFDD835),
    );
    final navy = _lumen.copyWith(
      brand300: const Color(0xFF1A237E),
      accent: const Color(0xFF1A237E),
    );
    for (final colors in [_lumen, yellow, navy]) {
      for (final build in [BrandTheme.light, BrandTheme.dark]) {
        final theme = build(colors);
        final scheme = theme.colorScheme;
        for (final (text, background) in [
          for (final surface in [
            scheme.surface,
            scheme.surfaceContainerLowest,
            scheme.surfaceContainerLow,
            scheme.surfaceContainer,
            scheme.surfaceContainerHigh,
            scheme.surfaceContainerHighest,
          ]) ...[(scheme.primary, surface), (scheme.secondary, surface)],
          (scheme.onPrimary, scheme.primary),
          (scheme.onSecondary, scheme.secondary),
        ]) {
          expect(
            contrastRatio(text.toARGB32(), background.toARGB32()),
            greaterThanOrEqualTo(minTextContrast),
            reason: '${scheme.brightness}: $text on $background',
          );
        }
        expect(theme.extension<BrandColors>(), same(colors));
      }
    }
  });

  test('a color that does not read changes only until it does', () {
    const yellow = Color(0xFFFDD835);
    final scheme = BrandTheme.light(
      _lumen.copyWith(brand600: yellow),
    ).colorScheme;

    expect(
      contrastRatio(
        scheme.primary.toARGB32(),
        scheme.surfaceContainerHighest.toARGB32(),
      ),
      inInclusiveRange(minTextContrast, 4.7),
    );
    expect(
      HSVColor.fromColor(scheme.primary).hue,
      closeTo(HSVColor.fromColor(yellow).hue, 1),
    );
  });

  test('takes the other roles from brand600', () {
    for (final build in [BrandTheme.light, BrandTheme.dark]) {
      final scheme = build(_lumen).colorScheme;
      final seeded = ColorScheme.fromSeed(
        seedColor: AppBrand.brand600,
        brightness: scheme.brightness,
      );
      expect(scheme.surface, seeded.surface);
      expect(scheme.tertiary, seeded.tertiary);
    }
  });

  test(
    'both themes carry the scales, the default ones when none are given',
    () {
      for (final build in [BrandTheme.light, BrandTheme.dark]) {
        expect(
          build(_lumen, scales: _lumenScales).extension<BrandScales>(),
          same(_lumenScales),
        );
        expect(
          build(_lumen).extension<BrandScales>(),
          same(const BrandScales()),
        );
      }
    },
  );

  group('navigationColors', () {
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    // White text on the background, black on the selected item.
    final colors = _lumen.copyWith(navigationActive: AppBrand.brand50);

    Color? background(WidgetTester tester, Type type) => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(type),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;
    TextStyle text(WidgetTester tester, String label) =>
        tester.renderObject<RenderParagraph>(find.text(label)).text.style!;
    Color? icon(WidgetTester tester, IconData data) =>
        IconTheme.of(tester.element(find.byIcon(data))).color;

    Widget bar() => NavigationBar(
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Account'),
        NavigationDestination(
          icon: Icon(Icons.lock),
          label: 'Admin',
          enabled: false,
        ),
      ],
    );
    Widget rail() => NavigationRail(
      selectedIndex: 0,
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.home), label: Text('Home')),
        NavigationRailDestination(
          icon: Icon(Icons.person),
          label: Text('Account'),
        ),
      ],
    );
    Widget drawer() => const NavigationDrawer(
      children: [
        NavigationDrawerDestination(
          icon: Icon(Icons.home),
          label: Text('Home'),
        ),
        NavigationDrawerDestination(
          icon: Icon(Icons.person),
          label: Text('Account'),
        ),
      ],
    );

    for (final (type, build, selectedLabel) in [
      (NavigationBar, bar, white),
      (NavigationRail, rail, white),
      (NavigationDrawer, drawer, black),
    ]) {
      testWidgets('colors the $type and keeps its text size', (tester) async {
        Future<void> pump(ThemeData theme) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Scaffold(
                body: Row(children: [Flexible(child: build())]),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        for (final brandTheme in [BrandTheme.light, BrandTheme.dark]) {
          await pump(brandTheme(colors));
          expect(
            background(tester, type),
            isNot(AppBrand.navigationBackground),
          );
          final plain = text(tester, 'Home');

          await pump(brandTheme(colors, navigationColors: true));
          expect(background(tester, type), AppBrand.navigationBackground);
          final indicator = tester.widget<NavigationIndicator>(
            find.byType(NavigationIndicator).first,
          );
          expect(indicator.color, AppBrand.brand50);
          expect(icon(tester, Icons.home), black);
          expect(icon(tester, Icons.person), white);
          expect(text(tester, 'Account').color, white);
          expect(text(tester, 'Home'), plain.copyWith(color: selectedLabel));
          if (type == NavigationBar) {
            expect(icon(tester, Icons.lock), white.withValues(alpha: 0.38));
            expect(text(tester, 'Admin').color, icon(tester, Icons.lock));
          }
        }
      });
    }

    test('marks the selected item when the brand sets no active color', () {
      for (final background in [AppBrand.navigationBackground, white]) {
        final theme = BrandTheme.light(
          _lumen.copyWith(
            navigationBackground: background,
            navigationActive: background,
          ),
          navigationColors: true,
        );
        final indicator = theme.navigationBarTheme.indicatorColor!;
        expect(indicator, isNot(background));
        expect(indicator.a, 1);
        expect(theme.navigationRailTheme.indicatorColor, indicator);
        expect(theme.navigationDrawerTheme.indicatorColor, indicator);
      }
    });

    test('shows the hover color only when the icons are readable on it', () {
      Color? overlay(BrandColors colors, Set<WidgetState> states) =>
          BrandTheme.light(
            colors,
            navigationColors: true,
          ).navigationBarTheme.overlayColor!.resolve(states);
      Color? hover(BrandColors colors) =>
          overlay(colors, {WidgetState.hovered});
      final tint = white.withValues(alpha: 0.08);

      expect(hover(_lumen), AppBrand.navigationHover);
      // The selected icon is black, unreadable on the dark hover color.
      expect(hover(colors), tint);
      // The other icons are white, unreadable on a light one.
      expect(hover(_lumen.copyWith(navigationHover: white)), tint);
      // Not set by the brand.
      expect(
        hover(_lumen.copyWith(navigationHover: AppBrand.navigationBackground)),
        tint,
      );

      // Keyboard focus and a press show on the brand's background too.
      final strong = white.withValues(alpha: 0.1);
      expect(overlay(_lumen, {WidgetState.focused}), strong);
      expect(
        overlay(_lumen, {WidgetState.hovered, WidgetState.pressed}),
        strong,
      );
    });
  });

  test('closestWeight picks the nearest weight, the lighter one on a tie', () {
    const weights = [FontWeight.w700, FontWeight.w400, FontWeight.w500];

    expect(closestWeight(weights, FontWeight.w500), FontWeight.w500);
    expect(closestWeight(weights, FontWeight.w600), FontWeight.w500);
    expect(closestWeight(weights, FontWeight.w900), FontWeight.w700);
    expect(closestWeight(weights, FontWeight.w100), FontWeight.w400);
    expect(closestWeight(const [], FontWeight.w400), isNull);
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
        final theme = build(_lumen, textTheme: textTheme());
        for (final style in titles(theme.primaryTextTheme)) {
          expect(style!.fontFamily, 'BrandTitle');
        }
        final text = await shown(tester, theme);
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

  test('BrandColors defaults the navigation items and the splash', () {
    const colors = BrandColors(
      brand50: Color(0xFF000001),
      brand100: Color(0xFF000002),
      brand200: Color(0xFF000003),
      brand300: Color(0xFF000004),
      brand400: Color(0xFF000005),
      brand500: Color(0xFF000006),
      brand600: Color(0xFF000007),
      brand700: Color(0xFF000008),
      accent: Color(0xFF000009),
      navigationBackground: Color(0xFF00000A),
    );

    expect(colors.navigationActive, colors.navigationBackground);
    expect(colors.navigationHover, colors.navigationBackground);
    expect(colors.splashBackground, colors.brand50);
    expect(colors.splashBackgroundDark, colors.brand700);
  });

  test('BrandColors.copyWith replaces only the given colors', () {
    const red = Color(0xFFFF0000);

    expect(_all(_lumen.copyWith()), _all(_lumen));
    expect(_all(_lumen.copyWith(accent: red)), [..._all(_lumen)]..[8] = red);
    expect(
      _all(
        _lumen.copyWith(
          brand50: _other.brand50,
          brand100: _other.brand100,
          brand200: _other.brand200,
          brand300: _other.brand300,
          brand400: _other.brand400,
          brand500: _other.brand500,
          brand600: _other.brand600,
          brand700: _other.brand700,
          accent: _other.accent,
          navigationBackground: _other.navigationBackground,
          navigationActive: _other.navigationActive,
          navigationHover: _other.navigationHover,
          splashBackground: _other.splashBackground,
          splashBackgroundDark: _other.splashBackgroundDark,
        ),
      ),
      _all(_other),
    );
  });

  test('BrandColors.lerp goes from one brand to the other', () {
    expect(_all(_lumen.lerp(_other, 0)), _all(_lumen));
    expect(_all(_lumen.lerp(_other, 1)), _all(_other));
    expect(_all(_lumen.lerp(_other, 0.5)), [
      for (final (i, color) in _all(_lumen).indexed)
        Color.lerp(color, _all(_other)[i], 0.5),
    ]);
    expect(_lumen.lerp(null, 0.5), same(_lumen));
  });

  test('BrandScales has the Material 3 defaults', () {
    expect(_steps(const BrandScales()), [
      ...[4, 8, 16, 24, 32],
      ...[4, 8, 12, 16, 28],
      ...[1, 3, 6, 8, 12],
    ]);
  });

  test('BrandScales.copyWith replaces only the given steps', () {
    final steps = _steps(_lumenScales);

    expect(_steps(_lumenScales.copyWith()), steps);
    expect(
      _steps(_lumenScales.copyWith(radiusMedium: 99)),
      [...steps]..[7] = 99,
    );
    expect(
      _steps(
        _lumenScales.copyWith(
          spacingExtraSmall: _otherScales.spacingExtraSmall,
          spacingSmall: _otherScales.spacingSmall,
          spacingMedium: _otherScales.spacingMedium,
          spacingLarge: _otherScales.spacingLarge,
          spacingExtraLarge: _otherScales.spacingExtraLarge,
          radiusExtraSmall: _otherScales.radiusExtraSmall,
          radiusSmall: _otherScales.radiusSmall,
          radiusMedium: _otherScales.radiusMedium,
          radiusLarge: _otherScales.radiusLarge,
          radiusExtraLarge: _otherScales.radiusExtraLarge,
          elevationLevel1: _otherScales.elevationLevel1,
          elevationLevel2: _otherScales.elevationLevel2,
          elevationLevel3: _otherScales.elevationLevel3,
          elevationLevel4: _otherScales.elevationLevel4,
          elevationLevel5: _otherScales.elevationLevel5,
        ),
      ),
      _steps(_otherScales),
    );
  });

  test('BrandScales.lerp goes from one brand to the other', () {
    expect(_steps(_lumenScales.lerp(_otherScales, 0)), _steps(_lumenScales));
    expect(_steps(_lumenScales.lerp(_otherScales, 1)), _steps(_otherScales));
    expect(_steps(_lumenScales.lerp(_otherScales, 0.5)), [
      for (final (i, step) in _steps(_lumenScales).indexed)
        (step + 100 + i) / 2,
    ]);
    expect(_lumenScales.lerp(null, 0.5), same(_lumenScales));
  });
}
