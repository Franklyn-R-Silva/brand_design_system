// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// The brand's colors, readable from any widget with
/// `Theme.of(context).extension<BrandColors>()`.
///
/// `BrandTheme` already carries it; an app with its own theme adds it to
/// [ThemeData.extensions].
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  /// Creates the brand's colors, usually from the generated `AppBrand`.
  const BrandColors({
    required this.brand50,
    required this.brand100,
    required this.brand200,
    required this.brand300,
    required this.brand400,
    required this.brand500,
    required this.brand600,
    required this.brand700,
    required this.accent,
    required this.navigationBackground,
  });

  /// The lightest color of the brand scale.
  final Color brand50;

  /// A color of the brand scale.
  final Color brand100;

  /// A color of the brand scale.
  final Color brand200;

  /// A color of the brand scale.
  final Color brand300;

  /// A color of the brand scale.
  final Color brand400;

  /// A color of the brand scale.
  final Color brand500;

  /// A color of the brand scale.
  final Color brand600;

  /// The darkest color of the brand scale.
  final Color brand700;

  /// The accent color.
  final Color accent;

  /// The navigation background.
  final Color navigationBackground;

  @override
  BrandColors copyWith({
    Color? brand50,
    Color? brand100,
    Color? brand200,
    Color? brand300,
    Color? brand400,
    Color? brand500,
    Color? brand600,
    Color? brand700,
    Color? accent,
    Color? navigationBackground,
  }) => BrandColors(
    brand50: brand50 ?? this.brand50,
    brand100: brand100 ?? this.brand100,
    brand200: brand200 ?? this.brand200,
    brand300: brand300 ?? this.brand300,
    brand400: brand400 ?? this.brand400,
    brand500: brand500 ?? this.brand500,
    brand600: brand600 ?? this.brand600,
    brand700: brand700 ?? this.brand700,
    accent: accent ?? this.accent,
    navigationBackground: navigationBackground ?? this.navigationBackground,
  );

  @override
  BrandColors lerp(BrandColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return BrandColors(
      brand50: mix(brand50, other.brand50),
      brand100: mix(brand100, other.brand100),
      brand200: mix(brand200, other.brand200),
      brand300: mix(brand300, other.brand300),
      brand400: mix(brand400, other.brand400),
      brand500: mix(brand500, other.brand500),
      brand600: mix(brand600, other.brand600),
      brand700: mix(brand700, other.brand700),
      accent: mix(accent, other.accent),
      navigationBackground: mix(
        navigationBackground,
        other.navigationBackground,
      ),
    );
  }
}
