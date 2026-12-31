---
name: brand-design-system-widgets
description: Take colors, spacing, radius, elevation, fonts and logos from the brand in a Flutter app that uses brand_design_system. Use it when writing or changing a widget, a screen or the theme, or when adding or changing a brand.
---

# Build widgets from the brand

The app ships under several brands, in light and dark. A value written by hand
looks right under one brand and wrong under the next.

- Never write a color, a font name, a logo path or the brand's name by hand in a
  widget: no `Color(0xFF...)`, no `Colors.blue`.
- `AppBrand` is the generated class, usually in `lib/app_brand.dart`. The other
  classes come from `package:brand_design_system/brand_design_system.dart`.
- The brand's name is `AppBrand.name` or `AppBrand.shortName`.
- The logo is `BrandLogo(light: AppBrand.logoLight, dark: AppBrand.logoDark,
  semanticLabel: AppBrand.name)`. It follows the brightness of the theme, not the
  background. A brand color, such as `navigationBackground`, can be dark in one
  brand and light in the next: on it, choose the logo by the color of its text and
  pass it as both `light` and `dark`:
  `AppBrand.onNavigationBackground == Colors.white ? AppBrand.logoHorizontalDark : AppBrand.logoLight`.

## First, find the app's theme

Look at the `theme:` of the `MaterialApp`:

- It comes from `BrandTheme.light` and `BrandTheme.dark`: follow the next section.
- It is the app's own `ThemeData`: follow
  [An app with its own theme](#an-app-with-its-own-theme).

## An app with `BrandTheme`

| Value | Where it comes from |
|---|---|
| Color | `Theme.of(context).colorScheme` |
| Brand color that has no role there | `Theme.of(context).extension<BrandColors>()!`, such as `brand200` |
| Spacing, radius, elevation | `Theme.of(context).extension<BrandScales>()!`, such as `spacingMedium`, `radiusMedium` and `elevationLevel1` |
| Font, text size and weight | `Theme.of(context).textTheme` |

- Material's buttons, cards and fields already take their colors and fonts from
  the theme. Do not set them again.
- A value from `Theme.of(context)` is not `const`: remove the `const` around it.

Text and icons take the color made for their background:

| Background | Text and icons |
|---|---|
| `colorScheme.surface` and the `surfaceContainer` colors | `colorScheme.onSurface`, or `colorScheme.primary` for colored text |
| `colorScheme.primary`, `secondary`, `primaryContainer` | `colorScheme.onPrimary`, `onSecondary`, `onPrimaryContainer` |
| A color of `BrandColors`, such as `brand200` | The `AppBrand` color with the same name after `on`, such as `AppBrand.onBrand200` |

- Do not put `AppBrand.onBrand600` on `colorScheme.primary`, or
  `AppBrand.onAccent` on `colorScheme.secondary`: the theme can darken or lighten
  these two colors.
- A `BrandColors` color is the same in light and dark. Use it as a background, not
  as the color of text on a surface.

```dart
class OfferCard extends StatelessWidget {
  const OfferCard({required this.title, required this.onBuy, super.key});

  final String title;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scales = theme.extension<BrandScales>()!;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(scales.spacingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            SizedBox(height: scales.spacingSmall),
            FilledButton(onPressed: onBuy, child: const Text('Buy')),
          ],
        ),
      ),
    );
  }
}
```

## An app with its own theme

- Do not use `extension<BrandColors>()!` or `extension<BrandScales>()!`: they fail
  in a theme without the extension. Use one only if the theme lists it in
  `ThemeData(extensions: [...])`.
- Use the app's theme where it has the color or the text style. For the rest, use
  the constants: `AppBrand.brand600`, `AppBrand.spacingMedium`,
  `AppBrand.radiusMedium`, `AppBrand.elevationLevel1`.
- Text on an `AppBrand` color takes the color with the same name after `on`:
  `AppBrand.onBrand600` on `AppBrand.brand600`. Text on a `colorScheme` color takes
  that scheme's own `on` color.
- An `AppBrand` color is the same in light and dark. Use it as a background, not
  as the color of text or an icon on a surface: those take the app's
  `colorScheme.onSurface` or `colorScheme.primary`.
- For a font, use `AppBrand.titleFontFamily` or `AppBrand.bodyFontFamily`, with a
  weight that the brand has:
  `closestWeight(AppBrand.titleFontWeights, FontWeight.w600) ?? FontWeight.w600`.
- A brand without fonts has no weights, and its font family is not registered. Pass
  null there, to keep the font of the app's theme:
  `AppBrand.titleFontWeights.isEmpty ? null : AppBrand.titleFontFamily`.

## Change a brand

Do not edit what the generator writes, as the next run replaces it:

- `lib/app_brand.dart` and `assets/brand/`;
- `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml` and the same names
  with a brand, such as `flutter_launcher_icons-lumen.yaml`;
- `web/loading_logo.<ext>` and `web/icons/apple-touch-icon.png`;
- the lines between the `brand_design_system` comments of `pubspec.yaml` and of
  `android/app/build.gradle.kts` or `build.gradle`.

Change `brand.json` or the files in the brand's folder. Then look for `appFlavor`
in `lib/app_brand.dart` and run one of these from the app's root.

Without `appFlavor`, the app has one brand at a time. `AppBrand.id` is the one it
has now, and `--brand` with another folder switches the app to that brand:

```sh
dart run brand_design_system:generate --brand <folder> --out lib/app_brand.dart &&
  dart run flutter_launcher_icons &&
  dart run flutter_native_splash:create
```

With `appFlavor`, each brand is a flavor of the app. Never run `--brand` there: it
gives every flavor the values of one brand. Pass the folder that has all the brand
folders:

```sh
dart run brand_design_system:generate --brands <folder> --out lib/app_brand.dart &&
  dart run flutter_launcher_icons &&
  dart run flutter_native_splash:create --all-flavors
```

- If the app's docs, scripts or CI have their own command, run that one: it can
  have `--app-name` or `--app-id`, or be a script that calls `generateBrand`.
- To add a brand, copy the folder of another one and change its files and every
  value in `brand.json`.
