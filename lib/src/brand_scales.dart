import 'dart:ui' show lerpDouble;

// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// The brand's spacing, corner radius and elevation, in logical pixels,
/// readable from any widget with
/// `Theme.of(context).extension<BrandScales>()`.
///
/// `BrandTheme` already carries it; an app with its own theme adds it to
/// [ThemeData.extensions]. Material's own widgets do not read it.
@immutable
class BrandScales extends ThemeExtension<BrandScales> {
  /// Creates the brand's scales, usually from the generated `AppBrand`.
  ///
  /// The defaults are the ones the generator gives a brand without scales:
  /// Material 3's radii and elevations, and a spacing on its 4 dp grid.
  const BrandScales({
    this.spacingExtraSmall = 4,
    this.spacingSmall = 8,
    this.spacingMedium = 16,
    this.spacingLarge = 24,
    this.spacingExtraLarge = 32,
    this.radiusExtraSmall = 4,
    this.radiusSmall = 8,
    this.radiusMedium = 12,
    this.radiusLarge = 16,
    this.radiusExtraLarge = 28,
    this.elevationLevel1 = 1,
    this.elevationLevel2 = 3,
    this.elevationLevel3 = 6,
    this.elevationLevel4 = 8,
    this.elevationLevel5 = 12,
  });

  /// The smallest space between elements.
  final double spacingExtraSmall;

  /// The second smallest space between elements.
  final double spacingSmall;

  /// The middle space between elements.
  final double spacingMedium;

  /// The second largest space between elements.
  final double spacingLarge;

  /// The largest space between elements.
  final double spacingExtraLarge;

  /// The smallest corner radius.
  final double radiusExtraSmall;

  /// The second smallest corner radius.
  final double radiusSmall;

  /// The middle corner radius.
  final double radiusMedium;

  /// The second largest corner radius.
  final double radiusLarge;

  /// The largest corner radius.
  final double radiusExtraLarge;

  /// The elevation of level 1.
  final double elevationLevel1;

  /// The elevation of level 2.
  final double elevationLevel2;

  /// The elevation of level 3.
  final double elevationLevel3;

  /// The elevation of level 4.
  final double elevationLevel4;

  /// The elevation of level 5.
  final double elevationLevel5;

  @override
  BrandScales copyWith({
    double? spacingExtraSmall,
    double? spacingSmall,
    double? spacingMedium,
    double? spacingLarge,
    double? spacingExtraLarge,
    double? radiusExtraSmall,
    double? radiusSmall,
    double? radiusMedium,
    double? radiusLarge,
    double? radiusExtraLarge,
    double? elevationLevel1,
    double? elevationLevel2,
    double? elevationLevel3,
    double? elevationLevel4,
    double? elevationLevel5,
  }) => BrandScales(
    spacingExtraSmall: spacingExtraSmall ?? this.spacingExtraSmall,
    spacingSmall: spacingSmall ?? this.spacingSmall,
    spacingMedium: spacingMedium ?? this.spacingMedium,
    spacingLarge: spacingLarge ?? this.spacingLarge,
    spacingExtraLarge: spacingExtraLarge ?? this.spacingExtraLarge,
    radiusExtraSmall: radiusExtraSmall ?? this.radiusExtraSmall,
    radiusSmall: radiusSmall ?? this.radiusSmall,
    radiusMedium: radiusMedium ?? this.radiusMedium,
    radiusLarge: radiusLarge ?? this.radiusLarge,
    radiusExtraLarge: radiusExtraLarge ?? this.radiusExtraLarge,
    elevationLevel1: elevationLevel1 ?? this.elevationLevel1,
    elevationLevel2: elevationLevel2 ?? this.elevationLevel2,
    elevationLevel3: elevationLevel3 ?? this.elevationLevel3,
    elevationLevel4: elevationLevel4 ?? this.elevationLevel4,
    elevationLevel5: elevationLevel5 ?? this.elevationLevel5,
  );

  @override
  BrandScales lerp(BrandScales? other, double t) {
    if (other == null) return this;
    double mix(double a, double b) => lerpDouble(a, b, t)!;
    return BrandScales(
      spacingExtraSmall: mix(spacingExtraSmall, other.spacingExtraSmall),
      spacingSmall: mix(spacingSmall, other.spacingSmall),
      spacingMedium: mix(spacingMedium, other.spacingMedium),
      spacingLarge: mix(spacingLarge, other.spacingLarge),
      spacingExtraLarge: mix(spacingExtraLarge, other.spacingExtraLarge),
      radiusExtraSmall: mix(radiusExtraSmall, other.radiusExtraSmall),
      radiusSmall: mix(radiusSmall, other.radiusSmall),
      radiusMedium: mix(radiusMedium, other.radiusMedium),
      radiusLarge: mix(radiusLarge, other.radiusLarge),
      radiusExtraLarge: mix(radiusExtraLarge, other.radiusExtraLarge),
      elevationLevel1: mix(elevationLevel1, other.elevationLevel1),
      elevationLevel2: mix(elevationLevel2, other.elevationLevel2),
      elevationLevel3: mix(elevationLevel3, other.elevationLevel3),
      elevationLevel4: mix(elevationLevel4, other.elevationLevel4),
      elevationLevel5: mix(elevationLevel5, other.elevationLevel5),
    );
  }
}
