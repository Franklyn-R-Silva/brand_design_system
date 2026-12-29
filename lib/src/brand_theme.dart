// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'brand_colors.dart';
import 'brand_scales.dart';
import 'contrast.dart';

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
abstract final class BrandTheme {
  /// The light theme: `brand600` as the primary color, `brand100` as its
  /// container and the accent as the secondary color. [textTheme] usually
  /// comes from [BrandTheme.textTheme].
  static ThemeData light(
    BrandColors colors, {
    TextTheme? textTheme,
    BrandScales scales = const BrandScales(),
  }) => _theme(
    colors,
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
  }) => _theme(
    colors,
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
  /// Each style keeps Material's size and takes the weight closest to
  /// Material's that the family has, the lighter one on a tie. A family
  /// without weights leaves its styles as they are.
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
    if (weights.isEmpty) return null;
    int distance(FontWeight w) => (w.value - style.fontWeight!.value).abs();
    return TextStyle(
      fontFamily: family,
      fontWeight: weights.reduce(
        (a, b) => switch (distance(a) - distance(b)) {
          < 0 => a,
          > 0 => b,
          _ => a.value < b.value ? a : b,
        },
      ),
    );
  }

  static ThemeData _theme(
    BrandColors colors, {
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
    return ThemeData(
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

  static Color _textOn(Color background) =>
      Color(0xFF000000 | readableTextOn(background.toARGB32()));
}
