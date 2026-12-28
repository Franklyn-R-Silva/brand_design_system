// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The brand's logo: [light] or [dark], for the brightness of the current
/// [Theme].
///
/// A path that ends in `.svg` is drawn as SVG; any other, as a raster image.
class BrandLogo extends StatelessWidget {
  /// Creates a logo from two asset paths, usually `AppBrand.logoLight` and
  /// `AppBrand.logoDark`.
  const BrandLogo({
    required this.light,
    required this.dark,
    this.width,
    this.height,
    this.semanticLabel,
    super.key,
  });

  /// The asset path of the logo for light backgrounds.
  final String light;

  /// The asset path of the logo for dark backgrounds.
  final String dark;

  /// The width; the logo keeps its proportions inside it.
  final double? width;

  /// The height; the logo keeps its proportions inside it.
  final double? height;

  /// What a screen reader says for the logo, such as the brand's name.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final path = switch (Theme.of(context).brightness) {
      Brightness.light => light,
      Brightness.dark => dark,
    };
    return path.toLowerCase().endsWith('.svg')
        // The box holds both sides: given a height, SvgPicture ignores its width.
        ? SizedBox(
            width: width,
            height: height,
            child: SvgPicture(
              _LogoLoader(path),
              // Without it, a logo that fails to load leaves the last one up.
              key: ValueKey(path),
              width: width,
              height: height,
              semanticsLabel: semanticLabel,
            ),
          )
        : Image.asset(
            path,
            width: width,
            height: height,
            // As SvgPicture does by default.
            fit: BoxFit.contain,
            semanticLabel: semanticLabel,
          );
  }
}

/// Reports a logo that fails to load, as [Image] does; [SvgPicture] is silent.
class _LogoLoader extends SvgAssetLoader {
  const _LogoLoader(super.assetName);

  @override
  Future<ByteData> loadBytes(BuildContext? context) async {
    try {
      return await super.loadBytes(context);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'brand_design_system',
          context: ErrorDescription('while loading the logo $assetName'),
        ),
      );
      rethrow;
    }
  }
}
