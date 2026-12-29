# Changelog

<!-- Add upcoming changes under a new "## Unreleased" heading. -->

## 0.1.0

Initial release.

### Generator

- `dart run brand_design_system:generate --brand <folder> --out <file.dart>`
  reads one brand folder and writes `AppBrand`: the colors as `const Color`, the
  black or white text color that reads on each, the spacing, radius and
  elevation steps, the asset paths and the font families.
- Copies only the chosen brand's logos, icon and fonts into `assets/brand/`,
  so the other brands never reach the app.
- Writes the settings of `flutter_launcher_icons` and `flutter_native_splash`,
  and the web loading logo.
- Registers the brand's fonts in `pubspec.yaml`, between two marker comments.
- Takes the colors from a W3C Design Tokens (DTCG) file, when `tokens` names one.
- Checks the whole brand before it writes anything, and names the wrong key.
- Warns when white text is hard to read on a brand color (WCAG AA);
  `--fail-on-contrast` turns the warning into an error.
- `--check` fails when the generated files are out of date, for CI.
- A JSON Schema gives completion and inline errors in `brand.json`.

### Widgets and themes

- `BrandTheme`: a light and a dark theme, and a `TextTheme`, from the brand.
- `BrandColors` and `BrandScales`: the colors and the spacing, radius and
  elevation, as `ThemeExtension`s.
- `BrandLogo`: the light or dark logo, SVG or raster, for the current theme.
