import 'package:brand_design_system/brand_design_system.dart';
// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'brands.dart';

/// The Widgetbook addon that switches the brand and the brightness.
///
/// Widgetbook's own theme addon has a single list of themes, and does not tell
/// a use case which brand's logo to show.
class BrandAddon extends WidgetbookAddon<(CatalogBrand, Brightness)> {
  /// Creates the addon.
  BrandAddon() : super(name: 'Brand');

  @override
  List<Field<Object?>> get fields => [
    ObjectDropdownField<CatalogBrand>(
      name: 'name',
      values: catalogBrands,
      initialValue: catalogBrands.first,
      labelBuilder: (brand) => brand.name,
    ),
    ObjectSegmentedField<Brightness>(
      name: 'brightness',
      values: const [Brightness.light, Brightness.dark],
      initialValue: Brightness.light,
      labelBuilder: (brightness) => brightness.name,
    ),
  ];

  @override
  (CatalogBrand, Brightness) valueFromQueryGroup(Map<String, String> group) =>
      (valueOf('name', group)!, valueOf('brightness', group)!);

  @override
  Widget buildUseCase(
    BuildContext context,
    Widget child,
    (CatalogBrand, Brightness) setting,
  ) {
    final (brand, brightness) = setting;
    return BrandScope(
      brand: brand,
      child: Theme(
        data: switch (brightness) {
          Brightness.light => BrandTheme.light(
            brand.colors,
            scales: brand.scales,
            navigationColors: true,
          ),
          Brightness.dark => BrandTheme.dark(
            brand.colors,
            scales: brand.scales,
            navigationColors: true,
          ),
        },
        child: Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives the use cases the brand chosen in the [BrandAddon].
class BrandScope extends InheritedWidget {
  /// Creates a scope for [brand].
  const BrandScope({required this.brand, required super.child, super.key});

  /// The chosen brand.
  final CatalogBrand brand;

  /// The brand of the closest scope.
  static CatalogBrand of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BrandScope>()!.brand;

  @override
  bool updateShouldNotify(BrandScope oldWidget) => brand != oldWidget.brand;
}
