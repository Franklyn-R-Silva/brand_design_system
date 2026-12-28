// Pure Dart, without dart:ui: the generator runs under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'brand.dart';

/// The app folder the generator owns: emptied and refilled with the chosen
/// brand's logos, icon and fonts on every run.
const String brandAssetsDir = 'assets/brand';

/// Copies [brand], read from the brand folder [dir], into the app at [app].
///
/// Its logos, icon and fonts go to [brandAssetsDir], keeping their paths, so
/// the other brands never reach the binary. Its web loading logo goes to
/// `web/loading_logo.<ext>` when the app has a `web/` folder. Then it writes
/// `flutter_launcher_icons.yaml` and `flutter_native_splash.yaml` from the
/// icon and the colors.
///
/// Throws a [FileSystemException], before anything is written, when [dir] or
/// a file the brand names is inside [brandAssetsDir], which this empties.
void writeBrandAssets(Brand brand, {required String dir, required String app}) {
  final assets = {
    brand.logoLight,
    brand.logoDark,
    brand.appIcon,
    ...brand.fonts,
  };
  final out = Directory('$app/$brandAssetsDir');
  if (out.existsSync()) {
    final sep = Platform.pathSeparator;
    final outPath = '${out.resolveSymbolicLinksSync()}$sep';
    for (final path in [
      dir,
      for (final file in {...assets, brand.webLoadingLogo}) '$dir/$file',
    ]) {
      if ('${File(path).resolveSymbolicLinksSync()}$sep'.startsWith(outPath)) {
        throw FileSystemException(
          '$brandAssetsDir is emptied, so the brand must be outside it',
          path,
        );
      }
    }
    out.deleteSync(recursive: true);
  }
  for (final path in assets) {
    final target = File('${out.path}/$path');
    target.parent.createSync(recursive: true);
    File('$dir/$path').copySync(target.path);
  }

  // An app without the web platform has no web/ folder, and gets none.
  final web = Directory('$app/web');
  if (web.existsSync()) {
    final logo = brand.webLoadingLogo;
    final dot = logo.lastIndexOf('.');
    final ext = dot > logo.lastIndexOf('/') ? logo.substring(dot) : '';
    // Read first: the logo itself may be a web/loading_logo.* deleted below.
    final bytes = File('$dir/$logo').readAsBytesSync();
    // A logo with another extension, left by an earlier brand, would ship too.
    for (final old in web.listSync().whereType<File>()) {
      final name = old.uri.pathSegments.last;
      if (name == 'loading_logo' || name.startsWith('loading_logo.')) {
        old.deleteSync();
      }
    }
    File('${web.path}/loading_logo$ext').writeAsBytesSync(bytes);
  }

  // JSON strings are valid YAML double-quoted scalars.
  String asset(String path) => jsonEncode('$brandAssetsDir/$path');
  String color(BrandKey key) =>
      '"#${brand.colors[key]!.toRadixString(16).padLeft(6, '0').toUpperCase()}"';
  File('$app/flutter_launcher_icons.yaml').writeAsStringSync('''
# Written by `dart run brand_design_system:generate`; edits are overwritten.
flutter_launcher_icons:
  android: true
  ios: true
  remove_alpha_ios: true
  image_path: ${asset(brand.appIcon)}
  web:
    generate: true
    image_path: ${asset(brand.appIcon)}
    background_color: ${color(BrandKey.brand600)}
    theme_color: ${color(BrandKey.brand600)}
''');
  File('$app/flutter_native_splash.yaml').writeAsStringSync('''
# Written by `dart run brand_design_system:generate`; edits are overwritten.
flutter_native_splash:
  color: ${color(BrandKey.brand50)}
  image: ${asset(brand.appIcon)}
  color_dark: ${color(BrandKey.brand700)}
  android_12:
    color: ${color(BrandKey.brand50)}
    color_dark: ${color(BrandKey.brand700)}
''');
}
