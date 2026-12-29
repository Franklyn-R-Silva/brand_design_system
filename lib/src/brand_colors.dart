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
  ///
  /// [navigationActive] and [navigationHover] default to
  /// [navigationBackground], [splashBackground] to [brand50] and
  /// [splashBackgroundDark] to [brand700]. They do not read the brand file: pass
  /// the constants of `AppBrand` to use the ones it sets.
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
    Color? navigationActive,
    Color? navigationHover,
    Color? splashBackground,
    Color? splashBackgroundDark,
  }) : navigationActive = navigationActive ?? navigationBackground,
       navigationHover = navigationHover ?? navigationBackground,
       splashBackground = splashBackground ?? brand50,
       splashBackgroundDark = splashBackgroundDark ?? brand700;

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

  /// The background of the active navigation item.
  final Color navigationActive;

  /// The background of the hovered navigation item.
  final Color navigationHover;

  /// The splash background in light mode.
  final Color splashBackground;

  /// The splash background in dark mode.
  final Color splashBackgroundDark;

  /// A copy with the given colors.
  ///
  /// The others stay as they are, even one that took its default: with a new
  /// [navigationBackground], pass [navigationActive] and [navigationHover] too.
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
    Color? navigationActive,
    Color? navigationHover,
    Color? splashBackground,
    Color? splashBackgroundDark,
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
    navigationActive: navigationActive ?? this.navigationActive,
    navigationHover: navigationHover ?? this.navigationHover,
    splashBackground: splashBackground ?? this.splashBackground,
    splashBackgroundDark: splashBackgroundDark ?? this.splashBackgroundDark,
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
      navigationActive: mix(navigationActive, other.navigationActive),
      navigationHover: mix(navigationHover, other.navigationHover),
      splashBackground: mix(splashBackground, other.splashBackground),
      splashBackgroundDark: mix(
        splashBackgroundDark,
        other.splashBackgroundDark,
      ),
    );
  }
}
