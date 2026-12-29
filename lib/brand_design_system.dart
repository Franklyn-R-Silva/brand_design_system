/// Turns one brand JSON file into a Flutter app's colors, scales, theme, logo
/// and fonts, chosen at build time.
///
/// The generator (`dart run brand_design_system:generate`) writes the brand as
/// constants. The helpers here are optional: an app can keep its own theme and
/// use only those constants.
library;

export 'src/brand_colors.dart';
export 'src/brand_logo.dart';
export 'src/brand_scales.dart';
export 'src/brand_theme.dart';
