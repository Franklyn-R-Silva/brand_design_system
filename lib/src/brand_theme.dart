// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'brand_colors.dart';
import 'contrast.dart';

/// Light and dark themes built from a brand's colors.
///
/// Both carry the [BrandColors] they were built from. The surfaces and the
/// roles the brand does not set come from [ColorScheme.fromSeed], and the text
/// on each brand color is black or white, whichever is easier to read.
abstract final class BrandTheme {
  /// The light theme: `brand600` as the primary color, `brand100` as its
  /// container and the accent as the secondary color.
  static ThemeData light(BrandColors colors) => _theme(
    colors,
    brightness: Brightness.light,
    primary: colors.brand600,
    primaryContainer: colors.brand100,
  );

  /// The dark theme: `brand300` as the primary color, `brand700` as its
  /// container and the accent as the secondary color.
  static ThemeData dark(BrandColors colors) => _theme(
    colors,
    brightness: Brightness.dark,
    primary: colors.brand300,
    primaryContainer: colors.brand700,
  );

  static ThemeData _theme(
    BrandColors colors, {
    required Brightness brightness,
    required Color primary,
    required Color primaryContainer,
  }) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: colors.brand600,
      brightness: brightness,
      primary: primary,
      onPrimary: _textOn(primary),
      primaryContainer: primaryContainer,
      onPrimaryContainer: _textOn(primaryContainer),
      secondary: colors.accent,
      onSecondary: _textOn(colors.accent),
    ),
    extensions: [colors],
  );

  static Color _textOn(Color background) =>
      Color(0xFF000000 | readableTextOn(background.toARGB32()));
}
