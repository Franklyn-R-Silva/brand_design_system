/// The generator of `dart run brand_design_system:generate`, for an app whose
/// brand file has its own name or keys.
///
/// A script of the app calls [generateBrand] with a [BrandKeyMap]. It needs
/// `dart:io`, so import it only in scripts, never in the app's own code.
library;

export 'src/brand.dart';
export 'src/generate.dart';
