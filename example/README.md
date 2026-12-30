# brand_design_system example

A [Widgetbook](https://pub.dev/packages/widgetbook) catalog that shows the
logo, the colors, the scales, buttons, fields, a card and the navigation bar
under two fictional brands, Lumen Bakery and Quillmoor Books.
[Open it in your browser](https://franklyn-r-silva.github.io/brand_design_system/),
or run it from here.

In the **Addons** tab, pick the brand and the brightness: every use case is
redrawn with that brand's `BrandTheme`, `BrandColors`, `BrandScales` and
`BrandLogo`.

- [`lib/brands.dart`](lib/brands.dart): the brands. An app ships one brand and
  gets these values from the generated `AppBrand`; the catalog compares
  several, so it lists them by hand.
- [`brands/quillmoor`](brands/quillmoor): the brand folder of Quillmoor Books,
  to copy into your app and pass to the generator. It has every image and no
  fonts. `splash_dark.png` is only for the
  [dark splash recipe](https://github.com/Franklyn-R-Silva/brand_design_system#recipes).
- [`lib/brand_addon.dart`](lib/brand_addon.dart): the addon that switches them.
- [`lib/use_cases.dart`](lib/use_cases.dart): the components.

## Run it

From this `example/` directory:

```bash
# Generate the platform runner once (it is not checked in):
flutter create --platforms=web .

flutter pub get
flutter run -d chrome
```

`flutter test` renders every use case under each brand, in light and dark.
