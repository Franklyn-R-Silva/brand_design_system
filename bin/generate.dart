// `dart run brand_design_system:generate --brand <folder>`, from the app's
// root.
import 'dart:io';

import 'package:brand_design_system/src/brand.dart';
import 'package:brand_design_system/src/brand_assets.dart';

void main(List<String> args) {
  final i = args.indexOf('--brand');
  if (i < 0 || i + 1 >= args.length) {
    stderr.writeln(
      'Usage: dart run brand_design_system:generate --brand <folder>',
    );
    exitCode = 64;
    return;
  }
  final dir = args[i + 1];
  try {
    // Brand.load validates everything before a single file is written.
    writeBrandAssets(Brand.load(dir), dir: dir, app: '.');
  } on Exception catch (e) {
    // A bad brand file, a missing file or a folder that can't be written.
    stderr.writeln('Brand $dir: $e');
    exitCode = 1;
    return;
  }
  stdout.writeln('Wrote brand $dir. Next, run:');
  stdout.writeln('  dart run flutter_launcher_icons');
  stdout.writeln('  dart run flutter_native_splash:create');
}
