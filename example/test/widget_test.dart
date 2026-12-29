import 'package:brand_design_system/brand_design_system.dart';
import 'package:brand_design_system_example/brands.dart';
import 'package:brand_design_system_example/main.dart';
import 'package:brand_design_system_example/use_cases.dart';
// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  final useCases = WidgetbookRoot(children: catalogDirectories).leaves;

  for (final brand in catalogBrands) {
    for (final brightness in Brightness.values) {
      for (final useCase in useCases) {
        testWidgets('${useCase.path}: ${brand.name}, ${brightness.name}', (
          tester,
        ) async {
          final setting = FieldCodec.encodeQueryGroup({
            'name': brand.name,
            'brightness': brightness.name,
          });
          final route = Uri(
            path: '/',
            queryParameters: {'path': useCase.path, 'brand': setting},
          );
          await tester.pumpWidget(Catalog(initialRoute: '$route'));
          await tester.pumpAndSettle();

          // The use case's own page, inside Widgetbook's.
          final page = find.byType(Scaffold).last;
          final theme = Theme.of(tester.element(page));
          expect(theme.brightness, brightness);
          expect(theme.extension<BrandColors>(), brand.colors);
          expect(theme.extension<BrandScales>(), brand.scales);

          final logo = find.byType(BrandLogo);
          if (useCase.path.startsWith('brand/logo')) {
            expect(logo, findsOneWidget);
            expect(tester.widget<BrandLogo>(logo).light, brand.logoLight);
            expect(find.bySemanticsLabel(brand.name), findsOneWidget);
          }
        });
      }
    }
  }

  testWidgets('switches brand and brightness from the addon', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Catalog());
    await tester.pumpAndSettle();
    ThemeData theme() => Theme.of(tester.element(find.byType(BrandLogo)));
    expect(theme().extension<BrandColors>(), catalogBrands.first.colors);
    expect(theme().brightness, Brightness.light);

    await tester.tap(find.text('Addons'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownMenu<CatalogBrand>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(catalogBrands.last.name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('dark'));
    await tester.pumpAndSettle();
    expect(theme().extension<BrandColors>(), catalogBrands.last.colors);
    expect(theme().brightness, Brightness.dark);
  });
}
