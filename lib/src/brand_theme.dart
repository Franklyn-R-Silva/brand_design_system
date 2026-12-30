// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'brand_colors.dart';
import 'brand_scales.dart';
import 'contrast.dart';

/// The weight in [weights] closest to [wanted], the lighter one on a tie, or
/// null when [weights] is empty.
///
/// For an app with its own theme: with `AppBrand.titleFontWeights` or
/// `AppBrand.bodyFontWeights`, it gives a weight the brand's family has, so
/// Flutter does not simulate a bold. [BrandTheme.textTheme] already uses it.
FontWeight? closestWeight(List<FontWeight> weights, FontWeight wanted) {
  if (weights.isEmpty) return null;
  int distance(FontWeight w) => (w.value - wanted.value).abs();
  return weights.reduce(
    (a, b) => switch (distance(a) - distance(b)) {
      < 0 => a,
      > 0 => b,
      _ => a.value < b.value ? a : b,
    },
  );
}

/// Light and dark themes built from a brand's colors.
///
/// Both carry the [BrandColors] they were built from. The surfaces and the
/// roles the brand does not set come from [ColorScheme.fromSeed], and the text
/// on each brand color is black or white, whichever is easier to read.
///
/// Material also writes text in the primary color, such as the label of a
/// [TextButton]. A primary or secondary color below WCAG AA (4.5:1) on any of
/// the theme's surface containers is darkened in the light theme and lightened
/// in the dark one, only until it passes. [BrandColors] keeps the exact color.
///
/// The adjusted color also fills widgets such as [FilledButton]; to fill them
/// with the exact one, set [ThemeData.filledButtonTheme]. For text on
/// [ColorScheme.primary] or [ColorScheme.secondary], use
/// [ColorScheme.onPrimary] or [ColorScheme.onSecondary]: the generated
/// `AppBrand.onBrand600` and `AppBrand.onAccent` are only for
/// `AppBrand.brand600` and `AppBrand.accent`.
///
/// Both also carry the [BrandScales], for the app's own widgets: Material's
/// keep their default shapes and elevations.
///
/// With `navigationColors: true`, [NavigationBar], [NavigationRail] and
/// [NavigationDrawer] take the brand's navigation colors, the same in both
/// themes: [BrandColors.navigationBackground] behind them and
/// [BrandColors.navigationActive] behind the selected item, with black or white
/// icons and labels. A brand whose active color is the background, the default,
/// gets a tint of the background there instead, so the selection still shows.
/// [BrandColors.navigationHover] shows only in the [NavigationBar], also over
/// the selected item, and only when the icons stay readable on it: Material has
/// no hover color for the other two. Without the option, all three keep
/// Material's colors.
///
/// Two cases of the [NavigationRail] are out of the theme's reach. A disabled
/// destination keeps Material's gray, which can be hard to read on the brand's
/// background, and a rail with `useIndicator: false` needs its own
/// `selectedIconTheme`, since the theme's is meant for the active color.
abstract final class BrandTheme {
  /// The light theme: `brand600` as the primary color, `brand100` as its
  /// container and the accent as the secondary color. [textTheme] usually
  /// comes from [BrandTheme.textTheme].
  static ThemeData light(
    BrandColors colors, {
    TextTheme? textTheme,
    BrandScales scales = const BrandScales(),
    bool navigationColors = false,
  }) => _theme(
    colors,
    navigationColors: navigationColors,
    scales: scales,
    textTheme: textTheme,
    brightness: Brightness.light,
    primary: colors.brand600,
    primaryContainer: colors.brand100,
  );

  /// The dark theme: `brand300` as the primary color, `brand700` as its
  /// container and the accent as the secondary color. [textTheme] usually
  /// comes from [BrandTheme.textTheme].
  static ThemeData dark(
    BrandColors colors, {
    TextTheme? textTheme,
    BrandScales scales = const BrandScales(),
    bool navigationColors = false,
  }) => _theme(
    colors,
    navigationColors: navigationColors,
    scales: scales,
    textTheme: textTheme,
    brightness: Brightness.dark,
    primary: colors.brand300,
    primaryContainer: colors.brand700,
  );

  /// The brand's fonts, from the constants of the generated `AppBrand`: the
  /// title family in the display, headline and title styles, and the body
  /// family in the body and label styles.
  ///
  /// Each style keeps Material's size and takes the [closestWeight] to
  /// Material's that the family has. A family without weights leaves its styles
  /// as they are.
  static TextTheme textTheme({
    required String titleFontFamily,
    required List<FontWeight> titleFontWeights,
    required String bodyFontFamily,
    required List<FontWeight> bodyFontWeights,
  }) {
    // The weights are the same in Material's three script geometries.
    final base = Typography.material2021().englishLike;
    TextStyle? title(TextStyle? style) =>
        _withFont(style!, titleFontFamily, titleFontWeights);
    TextStyle? body(TextStyle? style) =>
        _withFont(style!, bodyFontFamily, bodyFontWeights);
    return TextTheme(
      displayLarge: title(base.displayLarge),
      displayMedium: title(base.displayMedium),
      displaySmall: title(base.displaySmall),
      headlineLarge: title(base.headlineLarge),
      headlineMedium: title(base.headlineMedium),
      headlineSmall: title(base.headlineSmall),
      titleLarge: title(base.titleLarge),
      titleMedium: title(base.titleMedium),
      titleSmall: title(base.titleSmall),
      bodyLarge: body(base.bodyLarge),
      bodyMedium: body(base.bodyMedium),
      bodySmall: body(base.bodySmall),
      labelLarge: body(base.labelLarge),
      labelMedium: body(base.labelMedium),
      labelSmall: body(base.labelSmall),
    );
  }

  static TextStyle? _withFont(
    TextStyle style,
    String family,
    List<FontWeight> weights,
  ) {
    final weight = closestWeight(weights, style.fontWeight!);
    if (weight == null) return null;
    return TextStyle(fontFamily: family, fontWeight: weight);
  }

  static ThemeData _theme(
    BrandColors colors, {
    required bool navigationColors,
    required BrandScales scales,
    required TextTheme? textTheme,
    required Brightness brightness,
    required Color primary,
    required Color primaryContainer,
  }) {
    final seeded = ColorScheme.fromSeed(
      seedColor: colors.brand600,
      brightness: brightness,
    );
    // The container closest to the text: a color that reads on it also reads on
    // the surface, a card and a dialog.
    final background = seeded.surfaceContainerHighest;
    final readablePrimary = _readableOn(background, primary);
    final readableSecondary = _readableOn(background, colors.accent);
    final theme = ThemeData(
      colorScheme: seeded.copyWith(
        primary: readablePrimary,
        onPrimary: _textOn(readablePrimary),
        primaryContainer: primaryContainer,
        onPrimaryContainer: _textOn(primaryContainer),
        secondary: readableSecondary,
        onSecondary: _textOn(readableSecondary),
      ),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: [colors, scales],
    );
    return navigationColors ? _withNavigation(theme, colors) : theme;
  }

  /// [color], mixed with as little black or white as makes it pass
  /// [minTextContrast] on [background].
  static Color _readableOn(Color background, Color color) {
    final surface = background.toARGB32();
    final end = _textOn(background);
    var result = color;
    // Ends by 100, the plain black or white: see readableTextOn.
    for (
      var percent = 1;
      contrastRatio(result.toARGB32(), surface) < minTextContrast;
      percent++
    ) {
      result = Color.lerp(color, end, percent / 100)!;
    }
    return result;
  }

  static ThemeData _withNavigation(ThemeData theme, BrandColors colors) {
    final background = colors.navigationBackground;
    final hover = colors.navigationHover;
    final onBackground = _textOn(background);
    // The default is the background itself, which would hide the selection.
    final active = colors.navigationActive == background
        ? Color.alphaBlend(onBackground.withValues(alpha: 0.16), background)
        : colors.navigationActive;
    final onActive = _textOn(active);

    // A label style replaces Material's whole style, so it needs the size too.
    final text = ThemeData.localize(
      theme,
      theme.typography.englishLike,
    ).textTheme;
    final label = text.labelMedium!.copyWith(color: onBackground);

    Color stateColor(Set<WidgetState> states) =>
        states.contains(WidgetState.disabled)
        ? onBackground.withValues(alpha: 0.38)
        : states.contains(WidgetState.selected)
        ? onActive
        : onBackground;
    IconThemeData icon(Color color) => IconThemeData(size: 24, color: color);
    final icons = WidgetStateProperty.resolveWith(
      (states) => icon(stateColor(states)),
    );

    // The icon does not change on hover, and the hover color also covers the
    // selected item's background.
    final showHover =
        hover != background &&
        [onBackground, onActive].every(
          (color) =>
              contrastRatio(color.toARGB32(), hover.toARGB32()) >=
              minTextContrast,
        );

    return theme.copyWith(
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        indicatorColor: active,
        iconTheme: icons,
        // Below the indicator, so on the background even when selected.
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => label.copyWith(
            color: stateColor(states.difference({WidgetState.selected})),
          ),
        ),
        // Material's own overlays are black in the light theme, invisible on a
        // dark background. The first match wins, so a press shows over a hover.
        overlayColor: WidgetStateProperty.fromMap({
          WidgetState.pressed: onBackground.withValues(alpha: 0.1),
          WidgetState.hovered: showHover
              ? hover
              : onBackground.withValues(alpha: 0.08),
          WidgetState.focused: onBackground.withValues(alpha: 0.1),
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: background,
        indicatorColor: active,
        selectedIconTheme: icon(onActive),
        unselectedIconTheme: icon(onBackground),
        selectedLabelTextStyle: label,
        unselectedLabelTextStyle: label,
      ),
      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: background,
        indicatorColor: active,
        iconTheme: icons,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelLarge!.copyWith(color: stateColor(states)),
        ),
      ),
    );
  }

  static Color _textOn(Color background) =>
      Color(0xFF000000 | readableTextOn(background.toARGB32()));
}
