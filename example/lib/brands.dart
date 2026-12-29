import 'dart:ui' show Color;

import 'package:brand_design_system/brand_design_system.dart';

/// A fictional brand of the catalog.
///
/// An app gets these values from its generated `AppBrand`. It ships one brand;
/// the catalog compares several, so it lists them by hand.
class CatalogBrand {
  /// Creates a brand.
  const CatalogBrand({
    required this.name,
    required this.colors,
    required this.logoLight,
    required this.logoDark,
    this.scales = const BrandScales(),
  });

  /// The display name, also the label in the Brand addon.
  final String name;

  /// The brand's colors.
  final BrandColors colors;

  /// The brand's spacing, corner radius and elevation.
  final BrandScales scales;

  /// The asset path of the logo for light backgrounds.
  final String logoLight;

  /// The asset path of the logo for dark backgrounds.
  final String logoDark;
}

/// The brands the catalog switches between.
const catalogBrands = [
  CatalogBrand(
    name: 'Lumen Bakery',
    colors: BrandColors(
      brand50: Color(0xFFFFF4E5),
      brand100: Color(0xFFFFE0B2),
      brand200: Color(0xFFFFCC80),
      brand300: Color(0xFFFFB74D),
      brand400: Color(0xFFFFA726),
      brand500: Color(0xFFFB8C00),
      brand600: Color(0xFFC25E00),
      brand700: Color(0xFF8A3F00),
      accent: Color(0xFF00897B),
      navigationBackground: Color(0xFF8A3F00),
      navigationActive: Color(0xFFFFF4E5),
    ),
    logoLight: 'assets/logos/lumen_light.svg',
    logoDark: 'assets/logos/lumen_dark.svg',
  ),
  CatalogBrand(
    name: 'Quillmoor Books',
    colors: BrandColors(
      brand50: Color(0xFFE8F5EE),
      brand100: Color(0xFFC6E7D4),
      brand200: Color(0xFF9AD5B3),
      brand300: Color(0xFF66C08E),
      brand400: Color(0xFF3DAA71),
      brand500: Color(0xFF1F8F58),
      brand600: Color(0xFF147245),
      brand700: Color(0xFF0B4A2D),
      accent: Color(0xFFB3436B),
      navigationBackground: Color(0xFF0B4A2D),
      navigationActive: Color(0xFFE8F5EE),
    ),
    scales: BrandScales(
      radiusExtraSmall: 0,
      radiusSmall: 2,
      radiusMedium: 4,
      radiusLarge: 6,
      radiusExtraLarge: 10,
    ),
    logoLight: 'assets/logos/quillmoor_light.svg',
    logoDark: 'assets/logos/quillmoor_dark.svg',
  ),
];
