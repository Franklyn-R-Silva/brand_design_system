// Pure Dart, without dart:ui: the generator runs under `dart run`.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'brand.dart';
import 'brand_assets.dart';
import 'brand_constants.dart';

/// Runs `dart run brand_design_system:generate` with [args], such as
/// `['--brand', 'brands/lumen', '--out', 'lib/app_brand.dart']`, from the
/// app's root, reading the brand file with [keys]. With `--brands` and the folder
/// of all the brands, in place of `--brand`, each brand is a flavor of the app,
/// on Android.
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
  final brandsDir = option('--brands');
  final out = option('--out');
  final failOnContrast = rest.remove('--fail-on-contrast');
  final check = rest.remove('--check');
  final appName = rest.remove('--app-name');
  final appId = rest.remove('--app-id');
  // A mistyped flag must not pass as a run without it.
  if (rest.isNotEmpty) stderr.writeln('Unknown argument: ${rest.first}');
  // Only a .dart file, so a mistyped --out can't overwrite a brand file.
  if (rest.isNotEmpty ||
      (dir == null) == (brandsDir == null) ||
      // With --brands, each flavor always has the name and the ID of its brand.
      brandsDir != null && (appName || appId) ||
      out == null ||
      !out.endsWith('.dart')) {
    stderr.writeln(
      'Usage: dart run brand_design_system:generate (or your script) '
      '--brand <folder> --out <file.dart> [--app-name] [--app-id] '
      '[--fail-on-contrast] [--check]\n'
      'Or, with one flavor for each brand: --brands <folder of the brands> '
      '--out <file.dart> [--fail-on-contrast] [--check]',
    );
    exitCode = 64;
    return;
  }
  final all = dir == null ? 'Brands in $brandsDir' : 'Brand $dir';
  // The flavors, for the last message: a folder without a brand file is skipped.
  var ids = '';
  // Who the error is about: one brand while --brands reads them.
  var label = all;
  // Which brand the warning is about, when there are more.
  void warn(String folder, String warning) =>
      stderr.writeln(dir == null ? 'Brand $folder: $warning' : warning);
  try {
    // Everything is validated before a single file is written.
    final brands = dir != null
        ? {dir: Brand.load(dir, keys: keys)}
        : _loadFlavors(brandsDir!, keys, (folder) => label = 'Brand $folder');
    label = all;
    final flavors = dir == null ? [...brands.values] : null;
    ids = brands.values.map((brand) => brand.id).join(', ');
    final pubspec = File('pubspec.yaml');
    final yaml = pubspec.existsSync() ? pubspec.readAsStringSync() : null;
    final brand = flavors == null
        ? brands.values.single
        : _defaultBrand(flavors, yaml ?? '');
    for (final (platform, key, id) in [
      ('android', BrandKey.applicationId, brand.applicationId),
      ('ios', BrandKey.bundleId, brand.bundleId),
    ]) {
      if (!appId || !Directory(platform).existsSync()) continue;
      // Up to 0.4.0, a file with an ID of its own had to ignore its key.
      _checkNotIgnored(key, keys, '--app-id');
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
    final warnings = [
      for (final MapEntry(key: folder, value: brand) in brands.entries)
        for (final warning in contrastWarnings(brand, keys: keys))
          (folder, warning),
    ];
    for (final (folder, warning) in warnings) {
      warn(folder, warning);
    }
    if (warnings.isNotEmpty && failOnContrast) {
      stderr.writeln(
        '$all: nothing written (--fail-on-contrast). Darken these '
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
    final constants = brandConstants(brand, flavors: flavors);
    // Fails on broken markers before anything is written.
    final assetsInPubspec = updateAssets(brand, yaml ?? '') != null;
    final fontsInPubspec = updateFonts(brand, yaml ?? '') != null;
    // As the run leaves it, so only what the markers do not solve is missing.
    final undeclared = yaml == null
        ? const <String>[]
        : [
            for (final each in brands.values)
              ...undeclaredAssets(
                each,
                updatePubspec(brand, yaml, flavors: flavors),
                flavor: flavors != null,
              ),
          ];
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
          'there, or the app does not get these files.'
          '${flavors == null ? '' : ' Or another line there declares them '
                    'without `flavors:`. Remove it.'}',
        );
      }
    }
    var idLeftAlone = false;
    // Also throws for whatever the run would refuse, before --out is created.
    final staleAssets = dir == null
        ? staleFlavorAssets(
            brands,
            app: '.',
            nativeSplash: nativeSplash,
            launcherIcons: launcherIcons,
          )
        : staleBrandAssets(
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
    if (dir != null) {
      final left = flavorFiles('.');
      if (left.isNotEmpty) {
        stderr.writeln(
          'Warning: ${left.join(', ')}: written by --brands, so an Android app '
          'can have the ID, the name and the icon of one brand and the values '
          'of another. To go back to --brand, delete these yaml files, the '
          'lines between the flavor comments of the Gradle file and the '
          '`default-flavor` of pubspec.yaml.',
        );
      }
    }
    // The Gradle file to paste the flavors in, when it has no markers.
    String? noFlavors;
    // Whether every app has the same name.
    var fixedName = false;
    if (flavors != null) {
      final gradle = gradleFile('.');
      final text = File(gradle).readAsStringSync();
      if (updateFlavors(flavors, text, path: gradle) == null) {
        noFlavors = gradle;
      }
      const path = 'android/app/src/main/AndroidManifest.xml';
      final manifest = File(path);
      final name = manifest.existsSync()
          ? androidLabel(latin1.decode(manifest.readAsBytesSync())) ?? ''
          : r'${appName}';
      if (!name.contains(r'${appName}')) {
        // A reference, such as @string/app_name, can have a name for each flavor.
        fixedName = !name.startsWith('@') && !name.contains(r'${');
        stderr.writeln(
          'Warning: $path: the android:label of <application> is not '
          "\${appName}, so the apps do not get their brand's name. Set it to "
          'that, once.',
        );
      }
      final res = Directory('android/app/src/main/res');
      final leftovers = {
        if (res.existsSync())
          for (final file in res.listSync(recursive: true).whereType<File>())
            if (_toolImage.hasMatch(file.uri.pathSegments.last))
              file.uri.pathSegments.last,
      };
      if (leftovers.isNotEmpty) {
        stderr.writeln(
          'Warning: ${res.path}: every app gets the images in it, and the ones '
          'of the last --brand are still there. Delete these from all of its '
          'folders: ${([...leftovers]..sort()).join(', ')}',
        );
      }
    }
    // An .ico needs resizing, which this package has no dependency for.
    if (dir != null && File('web/favicon.ico').existsSync()) {
      stderr.writeln(
        'Warning: web/favicon.ico: neither this command nor '
        "flutter_launcher_icons writes it, so it can be another brand's. "
        'Replace it, or delete it and use favicon.png.',
      );
    }
    // Apple's store takes a 1024 px icon, Google's a 512 px one.
    final minIcon = dir != null && Directory('ios').existsSync() ? 1024 : 512;
    for (final MapEntry(key: folder, value: Brand(:appIcon))
        in brands.entries) {
      if (_pngSize(File('$folder/$appIcon')) case (
        final width,
        final height,
      ) when width != height || width < minIcon) {
        warn(
          folder,
          'Warning: ${keys[BrandKey.appIcon]} ($appIcon): the image is '
          '${width}x$height. Use a square one of at least ${minIcon}x$minIcon, '
          'or the launcher icons can be stretched or blurry.',
        );
      }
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
      if (stale.isEmpty &&
          undeclared.isEmpty &&
          !idLeftAlone &&
          noFlavors == null &&
          !fixedName) {
        stdout.writeln(
          dir == null ? '$all are up to date: $ids.' : '$all is up to date.',
        );
        return;
      }
      if (undeclared.isNotEmpty) {
        stderr.writeln(
          '$all: pubspec.yaml does not declare'
          '${flavors == null ? '' : ', only for the flavor of its brand'}:',
        );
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
        stderr.writeln('$all: these files are out of date:');
        for (final path in stale) {
          stderr.writeln('  $path');
        }
        stderr.writeln('To update them, run the same command without --check.');
      }
      if (idLeftAlone) {
        stderr.writeln(
          '$all: the app ID was not checked, as the warnings above say, so '
          "it can be another brand's. If you set it by hand, leave --app-id out "
          'of --check.',
        );
      }
      if (noFlavors != null) {
        stderr.writeln(
          '$all: $noFlavors does not have the flavors. Without --check, the '
          'same command prints\nthe block to paste there.',
        );
      }
      if (fixedName) {
        stderr.writeln(
          '$all: every app has the same name. See the warning about '
          'android:label.',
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
    if (dir == null) {
      writeFlavorAssets(
        brands,
        app: '.',
        nativeSplash: nativeSplash,
        launcherIcons: launcherIcons,
      );
    } else {
      writeBrandAssets(
        brand,
        dir: dir,
        app: '.',
        nativeSplash: nativeSplash,
        launcherIcons: launcherIcons,
        appName: appName,
        appId: appId,
      );
    }
    file
      // Again: a folder of --out inside assets/brand/ was just emptied.
      ..createSync(recursive: true)
      ..writeAsStringSync(constants);
    if (!assetsInPubspec) {
      stdout.writeln(
        'To declare the images, paste this once in pubspec.yaml, under '
        '`assets:` in the\n`flutter:` section; the next runs update it. Remove '
        'your other lines for\nassets/brand/, as '
        '${flavors == null ? 'the next brand may not have those files' : 'without `flavors:` they go into the app of every brand'}:',
      );
      stdout.writeln(assetsBlock(brand, flavors: flavors));
    }
    if (brand.fontFiles.isNotEmpty && !fontsInPubspec) {
      stdout.writeln(
        'To register the fonts, paste this once in pubspec.yaml, under '
        '`fonts:` in the\n`flutter:` section; the next runs update it:',
      );
      stdout.writeln(fontsBlock(brand));
    }
    if (noFlavors != null) {
      stdout.writeln(
        'To add the flavors, paste this once in $noFlavors, in the\n'
        '`android` block; the next runs update it:',
      );
      stdout.writeln(flavorsBlock(flavors!));
    }
  } on Exception catch (e) {
    // A bad brand file, a missing file or a folder that can't be written.
    stderr.writeln('$label: $e');
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Wrote ${dir == null ? 'the brands in $brandsDir ($ids)' : 'brand $dir'} to $out '
    'and $brandAssetsDir/. Next, run:',
  );
  stdout.writeln('  dart run flutter_launcher_icons');
  stdout.writeln(
    '  dart run flutter_native_splash:create'
    '${dir == null ? ' --all-flavors' : ''}',
  );
}

/// Throws a [BrandException] when [keys] ignores [key], which [option] needs.
void _checkNotIgnored(BrandKey key, BrandKeyMap keys, String option) {
  if (keys.ignoredKeys.contains(keys[key])) {
    throw BrandException(
      keys[key],
      'in ignoredKeys, so $option cannot read it. Remove it from there',
    );
  }
}

// What Gradle and flutter_native_splash accept: the first refuses a name that
// starts with `test`, and the second skips one with a `-`.
final _flavorName = RegExp(
  r'^(?!test|androidTest|(main|debug|profile|release|lint)$)[a-zA-Z]\w*$',
);

// The images that flutter_launcher_icons and flutter_native_splash write in the
// `res/` of Android, without `ic_launcher.png`, which every new app has and each
// flavor replaces.
final _toolImage = RegExp(
  r'^(ic_launcher_(foreground|background|monochrome)'
  r'|(android12)?(splash|branding)|background)\.png$',
);

/// The brands in the folder [dir], by their own folder, each one valid as a
/// flavor. [onFolder] gets the folder of each one before it is read.
Map<String, Brand> _loadFlavors(
  String dir,
  BrandKeyMap keys,
  void Function(String folder) onFolder,
) {
  final folders = [
    for (final folder in Directory(dir).listSync().whereType<Directory>())
      if (File('${folder.path}/${keys.fileName}').existsSync()) folder.path,
  ]..sort();
  if (folders.isEmpty) {
    throw FileSystemException('no folder in it has a ${keys.fileName}', dir);
  }
  final brands = <String, Brand>{};
  for (final folder in folders) {
    onFolder(folder);
    final brand = Brand.load(folder, keys: keys);
    void require(bool valid, BrandKey key, String message) {
      if (!valid) throw BrandException(keys[key], message);
    }

    _checkNotIgnored(BrandKey.applicationId, keys, '--brands');
    require(
      brand.applicationId != null,
      BrandKey.applicationId,
      'required by --brands',
    );
    require(
      _flavorName.hasMatch(brand.id),
      BrandKey.id,
      'not a flavor name, with letters, digits and _, that starts with a '
      'letter but not with "test", and is not a build type: ${brand.id}',
    );
    require(
      brand.fontFiles.isEmpty,
      BrandKey.fonts,
      'not possible with --brands: pubspec.yaml cannot limit a font to one '
      'flavor, so the apps of the other brands would have it too',
    );
    for (final MapEntry(key: other, :value) in brands.entries) {
      require(
        // Gradle and the file system can take two cases as one name.
        brand.id.toLowerCase() != value.id.toLowerCase(),
        BrandKey.id,
        'the same as in $other: ${brand.id}',
      );
      require(
        brand.applicationId != value.applicationId,
        BrandKey.applicationId,
        'the same as in $other: ${brand.applicationId}',
      );
    }
    brands[folder] = brand;
  }
  return brands;
}

/// The one of [flavors] that a build without `--flavor` gets, which the app
/// chooses in [pubspec].
Brand _defaultBrand(List<Brand> flavors, String pubspec) {
  final id = defaultFlavor(pubspec);
  return flavors.firstWhere(
    (brand) => brand.id == id,
    orElse: () => throw FileSystemException(
      '${id == null ? 'no' : '"$id" is not a brand in'} `default-flavor`. '
          'Under `flutter:`, add `default-flavor: <id>`, with the brand of a build '
          'without --flavor: ${flavors.map((brand) => brand.id).join(', ')}',
      'pubspec.yaml',
    ),
  );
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
