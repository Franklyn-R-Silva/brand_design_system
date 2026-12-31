# Changelog

<!-- Add upcoming changes under a new "## Unreleased" heading. -->

## 0.5.0

A valid `brand.json` from 0.4.0 is read the same, and the files that 0.4.0
generated pass `--check`: there is nothing to run again after updating.

### New features

- New optional keys `applicationId`, the app's ID on Android, and `bundleId`, on
  iOS, which defaults to `applicationId`. `--app-id` puts them in the Gradle file
  and in the Xcode project, so each brand is an app of its own. Off by default;
  with it, a brand without the ID of a platform that the app has is an error, and
  so is its key in `ignoredKeys`. With `--check` too, an ID that the command
  leaves alone is an error (#77).
- `--brands <folder>`, in place of `--brand`, writes one flavor for each brand in
  the folder, so `flutter build apk --flavor <id>` builds any of them from one
  checkout. Each app has only its brand's values, images, icon, splash screen,
  name and ID. Android only: it needs a `default-flavor` in `pubspec.yaml` and
  brands without fonts. `--brand` works as before (#80).
- The package ships a skill for AI coding agents, so the widgets they write take
  their colors, spacing, fonts and logos from the brand.
  `dart run skills@ get --package brand_design_system --all` installs it (#79).

## 0.4.0

A valid `brand.json` from 0.3.0 is read the same. The generated files change, so
run the generator once after updating, or `--check` fails in CI.

### New features

- New optional keys for the symbol of the logo alone, also in `AppBrand`:
  `logoSymbol`, which defaults to none, and `logoSymbolDark`, which defaults to
  `logoSymbol` (#57).
- `AppBrand.company`, the company's name, which defaults to `name` (#58).
- `BrandTheme.light` and `BrandTheme.dark` take `navigationColors: true`, which
  gives `NavigationBar`, `NavigationRail` and `NavigationDrawer` the brand's
  navigation colors. Off by default (#52).
- `--app-name` puts the brand's names in `AndroidManifest.xml`, `Info.plist`,
  `web/index.html` and `web/manifest.json`, and `brand600` in the page's
  `theme-color`, so the installed app and the page no longer keep the previous
  brand's. Off by default (#59).
- The generator warns about an `appIcon` that is not square, which
  `flutter_launcher_icons` stretches, or is smaller than 512x512 (1024x1024 with
  an `ios/` folder) (#60).
- `closestWeight(weights, wanted)` gives the closest font weight a brand has, the
  rule of `BrandTheme.textTheme`, for an app with its own theme (#61).

### Fixes

- A key in `ignoredKeys` is no longer read when it has the name of a key the
  package knows, such as an app's own `logoSymbol` (#57).
- `BrandTheme` darkens (light theme) or lightens (dark theme) a primary or
  secondary color below 4.5:1 on the surfaces, only until it passes, so button
  labels stay readable. It also fills widgets such as `FilledButton`: for text on
  it, use `colorScheme.onPrimary` or `onSecondary`, not `AppBrand.onBrand600` or
  `onAccent`. The README shows how to keep the exact color on the buttons (#51).
- In `web/index.html`, the generator leaves alone an image of the app that is
  also called `loading_logo`, in `assets/` or in a folder of `web/` with a space
  or an accent (#64).
- The generator replaces `web/icons/apple-touch-icon.png`, when the app has one,
  with `appIcon`, and warns about a `web/favicon.ico`, which it does not write:
  both could keep the previous brand. `--check` fails until you run the
  generator again if the first one is out of date (#53).
- The generator keeps the logos and the icon in `pubspec.yaml` up to date between
  two marker comments, as it does the fonts, so a brand with other folders no
  longer breaks its assets. Without the markers, it prints the block to paste,
  and `--check` now fails when an image or a font of `AppBrand` is not declared
  there, by file or by folder. When you paste the block, remove your other lines
  for `assets/brand/`: the next brand may not have those files (#56).

### Documentation

- The README has a numbered start, a complete `lib/main.dart`, a "Switch brands"
  section and recipes for a dark splash image, the colors of the web manifest, a
  maskable icon and the app's own data. `example/brands/quillmoor` is a complete
  fictional brand to copy, without fonts (#62).

## 0.3.0

A valid `brand.json` from 0.2.0 is read the same. The generated files change, so
run the generator once after updating, or `--check` fails in CI.

### New features

- New optional keys for Android's adaptive icon: `appIconForeground`, which
  defaults to `appIcon`, and `appIconBackground`, which defaults to `brand50`
  (#46).
- New optional keys for the splash art: `splashImage`, which defaults to
  `appIcon`, and `splashImageAndroid12`, which defaults to none (#47).
- `generateBrand` takes `nativeSplash` and `launcherIcons`, the app's own
  settings for `flutter_native_splash` and `flutter_launcher_icons`, such as
  `{'fullscreen': true, 'web': false}` (#48).

### Fixes

- Android 8 and newer no longer keep the previous brand's launcher icon: the
  generator always writes an adaptive icon. An app that had none gets one, which
  changes how its icon is framed (#46).
- `web/index.html` follows the loading logo when the next brand's file has
  another extension (#49).

## 0.2.0

A valid `brand.json` from 0.1.0 is read the same. The generated files change, so
run the generator once after updating, or `--check` fails in CI.

### New features

- `AppBrand` has the brand's `id`, `name` and `shortName`, so the app's title and
  the logo's `semanticLabel` can follow the brand (#40).
- A brand file with its own name, keys and nested objects: a script of the app
  describes it in a `BrandKeyMap` and calls `generateBrand`, from the new
  `package:brand_design_system/generator.dart` (#36).
- New optional colors: `navigationActive`, `navigationHover`, `splashBackground`
  and `splashBackgroundDark`, in `brand.json`, `AppBrand` and `BrandColors`. The
  splash screen uses the last two (#39). An app that builds its own `BrandColors`
  has to pass them from `AppBrand` to use the ones the brand sets.
- `brand200`, `brand300` and `brand400` are optional: a missing one is an even
  step between the closest colors that are set (#37).
- New optional keys: `logoHorizontalDark` and `logoDocument`, also in `AppBrand`,
  and `company`, which only scripts read (#38).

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
