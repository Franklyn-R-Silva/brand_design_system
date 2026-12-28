// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'brand_addon.dart';
import 'use_cases.dart';

void main() => runApp(const Catalog());

/// A Widgetbook catalog of common components under fictional brands.
class Catalog extends StatelessWidget {
  /// Creates the catalog, open at [initialRoute].
  const Catalog({
    this.initialRoute = '/?path=components/card/product',
    super.key,
  });

  /// The Widgetbook route of the first use case, with its addon settings.
  final String initialRoute;

  @override
  Widget build(BuildContext context) => Widgetbook.material(
    initialRoute: initialRoute,
    addons: [BrandAddon()],
    directories: catalogDirectories,
  );
}
