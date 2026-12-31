// `dart run brand_design_system:generate --brand <folder> --out <file>
// [--app-name] [--app-id] [--fail-on-contrast] [--check]`, from the app's root,
// or `--brands <folder>` in place of `--brand`, `--app-name` and `--app-id`.
import 'package:brand_design_system/generator.dart';

void main(List<String> args) => generateBrand(args);
