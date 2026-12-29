import 'package:brand_design_system/brand_design_system.dart';
// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import 'brand_addon.dart';

/// Every use case of the catalog.
///
/// They take their colors and scales from the theme, as an app's screens do.
List<WidgetbookNode> get catalogDirectories => [
  WidgetbookCategory(
    name: 'Brand',
    children: [
      WidgetbookComponent(
        name: 'Logo',
        useCases: [WidgetbookUseCase(name: 'Themed', builder: _logo)],
      ),
      WidgetbookComponent(
        name: 'Colors',
        useCases: [WidgetbookUseCase(name: 'Scale', builder: _colors)],
      ),
      WidgetbookComponent(
        name: 'Scales',
        useCases: [WidgetbookUseCase(name: 'Steps', builder: _scales)],
      ),
    ],
  ),
  WidgetbookCategory(
    name: 'Components',
    children: [
      WidgetbookComponent(
        name: 'Buttons',
        useCases: [
          WidgetbookUseCase(
            name: 'Enabled',
            builder: (_) => _buttons(onPressed: () {}),
          ),
          WidgetbookUseCase(name: 'Disabled', builder: (_) => _buttons()),
        ],
      ),
      WidgetbookComponent(
        name: 'Fields',
        useCases: [WidgetbookUseCase(name: 'States', builder: _fields)],
      ),
      WidgetbookComponent(
        name: 'Card',
        useCases: [WidgetbookUseCase(name: 'Product', builder: _card)],
      ),
      WidgetbookComponent(
        name: 'Navigation bar',
        useCases: [
          WidgetbookUseCase(
            name: 'Destinations',
            builder: (_) => const _NavigationBar(),
          ),
        ],
      ),
    ],
  ),
];

Widget _logo(BuildContext context) {
  final brand = BrandScope.of(context);
  return BrandLogo(
    light: brand.logoLight,
    dark: brand.logoDark,
    height: 72,
    semanticLabel: brand.name,
  );
}

Widget _colors(BuildContext context) {
  final colors = Theme.of(context).extension<BrandColors>()!;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (name, color) in [
        ('brand50', colors.brand50),
        ('brand100', colors.brand100),
        ('brand200', colors.brand200),
        ('brand300', colors.brand300),
        ('brand400', colors.brand400),
        ('brand500', colors.brand500),
        ('brand600', colors.brand600),
        ('brand700', colors.brand700),
        ('accent', colors.accent),
        ('navigationBackground', colors.navigationBackground),
        ('navigationActive', colors.navigationActive),
        ('navigationHover', colors.navigationHover),
        ('splashBackground', colors.splashBackground),
        ('splashBackgroundDark', colors.splashBackgroundDark),
      ])
        ListTile(
          dense: true,
          leading: SizedBox(
            width: 56,
            height: 32,
            child: DecoratedBox(
              // The outline shows a swatch as light or dark as the page.
              decoration: BoxDecoration(
                color: color,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
          ),
          title: Text(name),
        ),
    ],
  );
}

Widget _scales(BuildContext context) {
  final theme = Theme.of(context);
  final scales = theme.extension<BrandScales>()!;
  final color = theme.colorScheme.primary;
  Widget section(
    String name,
    List<(String, double)> steps,
    Widget Function(double step) sample,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: scales.spacingMedium,
    children: [
      Text(name, style: theme.textTheme.titleMedium),
      Wrap(
        spacing: scales.spacingMedium,
        runSpacing: scales.spacingMedium,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          for (final (label, step) in steps)
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: scales.spacingSmall,
              children: [
                sample(step),
                Text('$label\n$step', textAlign: TextAlign.center),
              ],
            ),
        ],
      ),
    ],
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: scales.spacingLarge,
    children: [
      section(
        'spacing',
        [
          ('extraSmall', scales.spacingExtraSmall),
          ('small', scales.spacingSmall),
          ('medium', scales.spacingMedium),
          ('large', scales.spacingLarge),
          ('extraLarge', scales.spacingExtraLarge),
        ],
        (step) => ColoredBox(
          color: color,
          child: SizedBox.square(dimension: step),
        ),
      ),
      section(
        'radius',
        [
          ('extraSmall', scales.radiusExtraSmall),
          ('small', scales.radiusSmall),
          ('medium', scales.radiusMedium),
          ('large', scales.radiusLarge),
          ('extraLarge', scales.radiusExtraLarge),
        ],
        (step) => DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(step),
          ),
          child: const SizedBox.square(dimension: 56),
        ),
      ),
      section(
        'elevation',
        [
          ('level1', scales.elevationLevel1),
          ('level2', scales.elevationLevel2),
          ('level3', scales.elevationLevel3),
          ('level4', scales.elevationLevel4),
          ('level5', scales.elevationLevel5),
        ],
        (step) => Material(
          color: color,
          elevation: step,
          child: const SizedBox.square(dimension: 56),
        ),
      ),
    ],
  );
}

Widget _buttons({VoidCallback? onPressed}) => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    FilledButton(onPressed: onPressed, child: const Text('Filled')),
    FilledButton.tonal(onPressed: onPressed, child: const Text('Tonal')),
    ElevatedButton(onPressed: onPressed, child: const Text('Elevated')),
    OutlinedButton(onPressed: onPressed, child: const Text('Outlined')),
    TextButton(onPressed: onPressed, child: const Text('Text')),
    IconButton.filled(
      onPressed: onPressed,
      tooltip: 'Add',
      icon: const Icon(Icons.add),
    ),
  ],
);

Widget _fields(BuildContext context) => const Column(
  spacing: 16,
  children: [
    TextField(
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Name',
        helperText: 'As it appears on the order',
      ),
    ),
    TextField(
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Email',
        errorText: 'Enter a valid email',
      ),
    ),
    TextField(
      enabled: false,
      decoration: InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Customer number',
      ),
    ),
  ],
);

Widget _card(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  return Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          color: colors.primaryContainer,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 36),
          child: ExcludeSemantics(
            child: Icon(
              Icons.redeem,
              size: 56,
              color: colors.onPrimaryContainer,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              _logo(context),
              Text('Gift box', style: theme.textTheme.titleLarge),
              const Text('Wrapped by hand and ready to give.'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton(onPressed: () {}, child: const Text('Add')),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Details'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _NavigationBar extends StatefulWidget {
  const _NavigationBar();

  @override
  State<_NavigationBar> createState() => _NavigationBarState();
}

class _NavigationBarState extends State<_NavigationBar> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<BrandColors>()!;
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: colors.navigationBackground,
        indicatorColor: colors.brand50,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.brand700
                : colors.brand50,
          ),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: colors.brand50, fontSize: 12),
        ),
      ),
      child: NavigationBar(
        selectedIndex: _selected,
        onDestinationSelected: (index) => setState(() => _selected = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Account'),
        ],
      ),
    );
  }
}
