// `dart run brand_design_system:generate --brand <folder> --out <file>`, from
// the app's root.
import 'dart:io';

import 'package:brand_design_system/src/brand.dart';
import 'package:brand_design_system/src/brand_assets.dart';
import 'package:brand_design_system/src/brand_constants.dart';

void main(List<String> args) {
  String? option(String name) {
    final i = args.indexOf(name);
    return i < 0 || i + 1 >= args.length ? null : args[i + 1];
  }

  final dir = option('--brand');
  final out = option('--out');
  // Only a .dart file, so a mistyped --out can't overwrite a brand file.
  if (dir == null || out == null || !out.endsWith('.dart')) {
    stderr.writeln(
      'Usage: dart run brand_design_system:generate '
      '--brand <folder> --out <file.dart>',
    );
    exitCode = 64;
    return;
  }
  try {
    // Brand.load validates everything before a single file is written.
    final brand = Brand.load(dir);
    final file = File(out);
    if (file.existsSync()) {
      final old = file.readAsStringSync();
      if (old.isNotEmpty && !old.startsWith(generatedHeader)) {
        throw FileSystemException('--out is not a file this wrote', out);
      }
    }
    // Opened before the assets change, so a bad --out can't leave them mixed
    // with another brand's constants.
    file
      ..createSync(recursive: true)
      ..openSync(mode: FileMode.append).closeSync();
    writeBrandAssets(brand, dir: dir, app: '.');
    file.writeAsStringSync(brandConstants(brand));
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
