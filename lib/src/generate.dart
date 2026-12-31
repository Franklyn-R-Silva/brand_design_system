// Pure Dart, without dart:ui: the generator runs under `dart run`.
import 'dart:io';
import 'dart:typed_data';

import 'brand.dart';
import 'brand_assets.dart';
import 'brand_constants.dart';

/// Runs `dart run brand_design_system:generate` with [args], such as
/// `['--brand', 'brands/lumen', '--out', 'lib/app_brand.dart']`, from the
/// app's root, reading the brand file with [keys].
///
/// [nativeSplash] and [launcherIcons] are the app's own settings for
/// `flutter_native_splash.yaml` and `flutter_launcher_icons.yaml`, such as
/// `{'fullscreen': true, 'web': false}`: what does not depend on the brand. Each
/// entry is added to the file, or replaces the generated one with the same key;
/// a map, such as `android_12`, is merged key by key. The values are the ones
/// JSON has, and `null` turns a generated entry off: `flutter_native_splash`
/// ignores `background_image` unless `color` is null, and
/// `background_image_dark` unless `color_dark` is.
///
/// A failure is reported on stderr and in [exitCode]; nothing is thrown.
void generateBrand(
  List<String> args, {
  BrandKeyMap keys = const BrandKeyMap(),
  Map<String, Object?> nativeSplash = const {},
  Map<String, Object?> launcherIcons = const {},
}) {
  final rest = [...args];
  String? option(String name) {
    final i = rest.indexOf(name);
    if (i < 0) return null;
    rest.removeAt(i);
    return i < rest.length ? rest.removeAt(i) : null;
  }

  final dir = option('--brand');
  final out = option('--out');
  final failOnContrast = rest.remove('--fail-on-contrast');
  final check = rest.remove('--check');
  final appName = rest.remove('--app-name');
  final appId = rest.remove('--app-id');
  // A mistyped flag must not pass as a run without it.
  if (rest.isNotEmpty) stderr.writeln('Unknown argument: ${rest.first}');
  // Only a .dart file, so a mistyped --out can't overwrite a brand file.
  if (rest.isNotEmpty || dir == null || out == null || !out.endsWith('.dart')) {
    stderr.writeln(
      'Usage: dart run brand_design_system:generate (or your script) '
      '--brand <folder> --out <file.dart> [--app-name] [--app-id] '
      '[--fail-on-contrast] [--check]',
    );
    exitCode = 64;
    return;
  }
  try {
    // Brand.load validates everything before a single file is written.
    final brand = Brand.load(dir, keys: keys);
    for (final (platform, key, id) in [
      ('android', BrandKey.applicationId, brand.applicationId),
      ('ios', BrandKey.bundleId, brand.bundleId),
    ]) {
      if (!appId || !Directory(platform).existsSync()) continue;
      // Up to 0.4.0, a file with an ID of its own had to ignore its key.
      if (keys.ignoredKeys.contains(keys[key])) {
        throw BrandException(
          keys[key],
          'in ignoredKeys, so --app-id cannot read it. Remove it from there',
        );
      }
      // Without one, the app would keep the previous brand's.
      if (id == null) {
        throw BrandException(
          keys[key],
          brand.applicationId == null
              ? 'required by --app-id'
              : 'required by --app-id, as ${brand.applicationId} has an '
                    'underscore, which iOS does not accept',
        );
      }
    }
    final warnings = contrastWarnings(brand, keys: keys);
    warnings.forEach(stderr.writeln);
    if (warnings.isNotEmpty && failOnContrast) {
      stderr.writeln(
        'Brand $dir: nothing written (--fail-on-contrast). Darken these '
        'colors, or drop the flag and use black text on them.',
      );
      exitCode = 1;
      return;
    }
    final file = File(out);
    final old = file.existsSync() ? file.readAsStringSync() : '';
    if (old.isNotEmpty && !old.startsWith(generatedHeader)) {
      throw FileSystemException('--out is not a file this wrote', out);
    }
    final constants = brandConstants(brand);
    // Fails on broken markers before anything is written.
    final pubspec = File('pubspec.yaml');
    final yaml = pubspec.existsSync() ? pubspec.readAsStringSync() : null;
    final assetsInPubspec = updateAssets(brand, yaml ?? '') != null;
    final fontsInPubspec = updateFonts(brand, yaml ?? '') != null;
    // As the run leaves it, so only what the markers do not solve is missing.
    final undeclared = yaml == null
        ? const <String>[]
        : undeclaredAssets(brand, updatePubspec(brand, yaml));
    bool isFont(String path) =>
        brand.fontFiles.any((file) => path == '$brandAssetsDir/$file');
    for (final (section, hasMarkers, missing) in [
      ('assets', assetsInPubspec, undeclared.any((path) => !isFont(path))),
      ('fonts', fontsInPubspec, undeclared.any(isFont)),
    ]) {
      if (hasMarkers && missing) {
        stderr.writeln(
          'Warning: pubspec.yaml: the "brand_design_system $section" comments '
          'are not under `$section:` in the `flutter:` section. Move them '
          'there, or the app does not get these files.',
        );
      }
    }
    var idLeftAlone = false;
    // Also throws for whatever the run would refuse, before --out is created.
    final staleAssets = staleBrandAssets(
      brand,
      dir: dir,
      app: '.',
      nativeSplash: nativeSplash,
      launcherIcons: launcherIcons,
      appName: appName,
      appId: appId,
      warn: stderr.writeln,
      warnId: (warning) {
        stderr.writeln(warning);
        idLeftAlone = true;
      },
    );
    // An .ico needs resizing, which this package has no dependency for.
    if (File('web/favicon.ico').existsSync()) {
      stderr.writeln(
        'Warning: web/favicon.ico: neither this command nor '
        "flutter_launcher_icons writes it, so it can be another brand's. "
        'Replace it, or delete it and use favicon.png.',
      );
    }
    // Apple's store takes a 1024 px icon, Google's a 512 px one.
    final minIcon = Directory('ios').existsSync() ? 1024 : 512;
    if (_pngSize(File('$dir/${brand.appIcon}')) case (
      final width,
      final height,
    ) when width != height || width < minIcon) {
      stderr.writeln(
        'Warning: ${keys[BrandKey.appIcon]} (${brand.appIcon}): the image is '
        '${width}x$height. Use a square one of at least ${minIcon}x$minIcon, '
        'or the launcher icons can be stretched or blurry.',
      );
    }
    if (check) {
      Uri uri(String path) => File(path).absolute.uri.normalizePath();
      final stale = [
        // A Windows checkout may turn LF into CRLF.
        if (old.replaceAll('\r\n', '\n') != constants) out,
        // --out may be in assets/brand/, where it is not a leftover.
        for (final path in staleAssets)
          if (uri(path) != uri(out)) path,
      ];
      if (stale.isEmpty && undeclared.isEmpty && !idLeftAlone) {
        stdout.writeln('Brand $dir is up to date.');
        return;
      }
      if (undeclared.isNotEmpty) {
        stderr.writeln('Brand $dir: pubspec.yaml does not declare:');
        for (final path in undeclared) {
          stderr.writeln('  $path');
        }
        stderr.writeln(
          'Declare them under `flutter:`, images in `assets:` and fonts in '
          '`fonts:`. Without --check,\nthe same command prints the block to '
          'paste there, for each one without its marker comments.',
        );
      }
      if (stale.isNotEmpty) {
        stderr.writeln('Brand $dir: these files are out of date:');
        for (final path in stale) {
          stderr.writeln('  $path');
        }
        stderr.writeln('To update them, run the same command without --check.');
      }
      if (idLeftAlone) {
        stderr.writeln(
          'Brand $dir: the app ID was not checked, as the warnings above say, so '
          "it can be another brand's. If you set it by hand, leave --app-id out "
          'of --check.',
        );
      }
      exitCode = 1;
      return;
    }
    // Opened before the assets change, so a bad --out can't leave them mixed
    // with another brand's constants.
    file
      ..createSync(recursive: true)
      ..openSync(mode: FileMode.append).closeSync();
    writeBrandAssets(
      brand,
      dir: dir,
      app: '.',
      nativeSplash: nativeSplash,
      launcherIcons: launcherIcons,
      appName: appName,
      appId: appId,
    );
    file
      // Again: a folder of --out inside assets/brand/ was just emptied.
      ..createSync(recursive: true)
      ..writeAsStringSync(constants);
    if (!assetsInPubspec) {
      stdout.writeln(
        'To declare the images, paste this once in pubspec.yaml, under '
        '`assets:` in the\n`flutter:` section; the next runs update it. Remove '
        'your other lines for\nassets/brand/, as the next brand may not have '
        'those files:',
      );
      stdout.writeln(assetsBlock(brand));
    }
    if (brand.fontFiles.isNotEmpty && !fontsInPubspec) {
      stdout.writeln(
        'To register the fonts, paste this once in pubspec.yaml, under '
        '`fonts:` in the\n`flutter:` section; the next runs update it:',
      );
      stdout.writeln(fontsBlock(brand));
    }
  } on Exception catch (e) {
    // A bad brand file, a missing file or a folder that can't be written.
    stderr.writeln('Brand $dir: $e');
    exitCode = 1;
    return;
  }
  stdout.writeln('Wrote brand $dir to $out and $brandAssetsDir/. Next, run:');
  stdout.writeln('  dart run flutter_launcher_icons');
  stdout.writeln('  dart run flutter_native_splash:create');
}

/// The width and height in the header of [file], or null when it is not a PNG:
/// `flutter_launcher_icons` decodes by content, so another format may work.
(int, int)? _pngSize(File file) {
  final bytes = file.readAsBytesSync();
  const header = '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR';
  if (bytes.length < 24 ||
      String.fromCharCodes(bytes, 0, header.length) != header) {
    return null;
  }
  final data = ByteData.sublistView(bytes);
  return (data.getUint32(16), data.getUint32(20));
}
