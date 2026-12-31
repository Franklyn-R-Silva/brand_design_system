<h1 align="center">
  <img src="https://raw.githubusercontent.com/Franklyn-R-Silva/brand_design_system/main/screenshots/banner.png" alt="brand_design_system: one brand file becomes the app's colors, theme, logo and fonts" width="860">
</h1>

<p align="center">
  <a href="https://pub.dev/packages/brand_design_system"><img src="https://img.shields.io/pub/v/brand_design_system.svg" alt="pub package"></a>
  <a href="https://pub.dev/packages/brand_design_system/score"><img src="https://img.shields.io/pub/points/brand_design_system?label=pub%20points&color=brightgreen" alt="pub points"></a>
  <a href="https://pub.dev/packages/brand_design_system/score"><img src="https://img.shields.io/pub/likes/brand_design_system" alt="likes"></a>
  <a href="https://github.com/Franklyn-R-Silva/brand_design_system/actions/workflows/ci.yaml"><img src="https://github.com/Franklyn-R-Silva/brand_design_system/actions/workflows/ci.yaml/badge.svg" alt="CI"></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/Franklyn-R-Silva/brand_design_system"><img src="https://api.scorecard.dev/projects/github.com/Franklyn-R-Silva/brand_design_system/badge" alt="OpenSSF Scorecard"></a>
  <a href="https://www.bestpractices.dev/projects/19005"><img src="https://www.bestpractices.dev/projects/19005/badge" alt="OpenSSF Best Practices"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"></a>
</p>

**A brand design system for white-label Flutter apps: one brand JSON file
becomes the app's colors, theme, logo and fonts, chosen at build time.**

[Live demo](https://franklyn-r-silva.github.io/brand_design_system/) ·
[Generate the brand](#generate-the-brand) ·
[Use it in the app](#use-the-brand-in-the-app) ·
[Switch brands](#switch-brands) ·
[Flavors](#build-every-brand-from-one-checkout) ·
[Recipes](#recipes) ·
[Design tokens](#take-the-colors-from-design-tokens)

## What it does

You ship the same app to several companies, and each wants its own colors,
logo and font. Instead of editing screens per company, each brand lives in a
folder with a `brand.json` (colors, names, logo files, font files), and the
brand is picked when you build:

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/brand_design_system/main/screenshots/how-it-works.png"
    alt="The flow. Brand folders: brand_a and brand_b, each with a brand.json, logos and fonts; brand_a is picked for this build. The generator runs at build time and checks the chosen brand.json: colors in #rrggbb, referenced files present, required keys set. It writes Dart constants, such as the primary color as a const Color and the logo path as a const String, and copies only brand_a's logos and fonts into the app's assets; brand_b never reaches the app. The app gets light and dark themes from the brand colors, the colors as a ThemeExtension, and the logo variant for the current brightness."
    width="860"
  />
</p>

- **Brand file.** Read and validate the JSON: colors in `#rrggbb` or taken from
  a [design tokens file](#take-the-colors-from-design-tokens), every referenced
  file present, required keys not empty, with defaults for the optional ones.
- **Generator.** A command-line tool writes a Dart class with the colors as
  `const Color` and the names and asset paths as `const String`, so `const`
  widgets stay `const`, and copies only the chosen brand's files into the app's
  assets.
- **Runtime helpers.** A `ThemeExtension` with the brand colors, another with
  its spacing, corner radius and elevation, a light and a dark theme built from
  the colors, and a logo widget that picks the variant for the current
  brightness.
- **Catalog.** The [example app](example/) shows common components under two
  fictional brands, with brand and brightness switches.

## See the catalog

**[Open the live demo](https://franklyn-r-silva.github.io/brand_design_system/)**
and pick the brand and the brightness in the **Addons** tab. It is the
[example app](example/), a [Widgetbook](https://pub.dev/packages/widgetbook)
catalog built for the web.

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/brand_design_system/main/screenshots/catalog.gif"
    alt="The catalog shows a product card with the logo and colors of Lumen Bakery, in orange. The Addons tab switches it to dark, then to the brand Quillmoor Books: the card turns green and shows the other logo. Back in light, the navigation bar goes from green to Lumen Bakery's brown."
    width="860"
  />
</p>

## Generate the brand

From your app's root:

1. Add the package and the two tools it configures. Keep the versions: without
   them, pub may pick releases too old for these commands.

   ```sh
   flutter pub add brand_design_system \
     "dev:flutter_launcher_icons:^0.14.4" \
     "dev:flutter_native_splash:^2.4.0"
   ```

2. Create a [brand folder](#the-brand-file), such as `brands/lumen`. To start
   from a complete one, copy the fictional
   [`example/brands/quillmoor`](https://github.com/Franklyn-R-Silva/brand_design_system/tree/main/example/brands/quillmoor),
   which only lacks fonts, and use its path below. It gets one
   [contrast warning](#check-the-contrast), for its light `navigationActive`.

3. In the `flutter:` section of `pubspec.yaml`, add these comments, which the
   command fills with the brand's [images](#declare-the-images) and
   [fonts](#register-the-fonts). If the section already has `assets:` or
   `fonts:`, put the comments under it instead of repeating the key. Flutter
   rejects an empty `fonts:`, so do not run `flutter pub get` before step 4.

   ```yaml
   flutter:
     assets:
       # BEGIN brand_design_system assets
       # END brand_design_system assets
     fonts:
       # BEGIN brand_design_system fonts
       # END brand_design_system fonts
   ```

4. Run the three commands. The `&&` matters: if the brand has an error, the two
   tools do not run with the previous brand's files. Windows PowerShell 5.1 does
   not have it: use PowerShell 7 or Git Bash.

   ```sh
   dart run brand_design_system:generate --brand brands/lumen --out lib/app_brand.dart &&
     dart run flutter_launcher_icons &&
     dart run flutter_native_splash:create
   ```

5. [Use the brand in the app](#use-the-brand-in-the-app). For the next brand, see
   [Switch brands](#switch-brands).

<p align="center">
  <img
    src="https://raw.githubusercontent.com/Franklyn-R-Silva/brand_design_system/main/screenshots/generate.gif"
    alt="A terminal runs the generator on a brand whose accent is &quot;teal&quot;: it fails with accent: not a #rrggbb color. With the accent fixed, the same command warns that white text is hard to read on brand600, accent and navigationBackground, prints the images and the fonts to paste in pubspec.yaml and writes the brand, and lib/app_brand.dart shows the class AppBrand with the brand's names, the const colors, the text color for each, the spacing, radius and elevation steps, the asset paths and the font families."
    width="860"
  />
</p>

### The brand file

`brands/lumen/brand.json` names files relative to its folder:

```json
{
  "$schema": "https://raw.githubusercontent.com/Franklyn-R-Silva/brand_design_system/main/brand_design_system.schema.json",
  "id": "lumen",
  "name": "Lumen Bakery",
  "brand50": "#FFF4E5",
  "brand100": "#FFE0B2",
  "brand200": "#FFCC80",
  "brand300": "#FFB74D",
  "brand400": "#FFA726",
  "brand500": "#FB8C00",
  "brand600": "#C25E00",
  "brand700": "#8A3F00",
  "accent": "#00897B",
  "logoLight": "logos/light.png",
  "logoDark": "logos/dark.png",
  "appIcon": "icon.png",
  "webLoadingLogo": "loading.svg",
  "fonts": {
    "title": [{ "file": "fonts/Lumen-Bold.ttf", "weight": 700 }],
    "body": [
      { "file": "fonts/Lumen-Regular.ttf" },
      { "file": "fonts/Lumen-Italic.ttf", "italic": true }
    ]
  },
  "radius": { "medium": 10, "large": 14 }
}
```

`appIcon` is a square `.png`, as the icon tool needs, of at least 512x512 pixels,
or 1024x1024 if the app has an `ios/` folder: the command warns about any other
size, and still writes the files.

These keys are optional:

| Key | What it is | Default |
|---|---|---|
| `shortName`, `company` | The name under the icon, which [`--app-name`](#name-the-app-after-the-brand) writes, and the company's name | `name` |
| `applicationId` | The app's ID on Android, such as `com.example.lumen`, which [`--app-id`](#give-each-brand-its-own-app-id) and [`--brands`](#build-every-brand-from-one-checkout) write, and need | None |
| `bundleId` | The app's bundle ID on iOS, which `--app-id` writes too | `applicationId`, unless it has a `_` |
| `brand200`, `brand300`, `brand400` | The middle of the scale | An even step between the closest colors that are set |
| `navigationBackground` | The navigation background | `brand600` |
| `navigationActive`, `navigationHover` | The background of the active and of the hovered navigation item | `navigationBackground`, so the item does not stand out |
| `splashBackground`, `splashBackgroundDark` | The splash background, in light and in dark mode | `brand50` and `brand700` |
| `logoDark` | The logo for dark backgrounds | `logoLight` |
| `logoHorizontalDark` | The horizontal logo for dark backgrounds, such as a menu's header | `logoDark` |
| `logoDocument` | The logo for documents, such as a PDF: a `.png` or `.jpg` | `logoLight` if it is one of these, or no logo |
| `logoSymbol` | The symbol of the logo alone, such as for a loading animation, a collapsed menu or an avatar | None: `null` in `AppBrand` |
| `logoSymbolDark` | The symbol for dark backgrounds | `logoSymbol` |
| `appIconForeground`, `appIconBackground` | The [adaptive icon](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive) of Android 8 and newer: a square `.png` with a transparent background, and a color | `appIcon` and `brand50` |
| `splashImage` | The splash image, a `.png`, except on Android 12 and newer | `appIcon` |
| `splashImageAndroid12` | The splash image of Android 12 and newer, which crop it to a circle: a 1152x1152 `.png` with the content inside a 768-pixel circle | None: Android shows the launcher icon |
| `webLoadingLogo` | The logo shown while the web page loads | `logoLight` |
| `tokens` | The file the colors [come from](#take-the-colors-from-design-tokens) | None |
| `fonts`, `spacing`, `radius`, `elevation` | See below | No fonts, and the steps below |

`fonts` has one family for titles and one for body text. Each file has a
`weight`, from 100 to 900 in hundreds (400 by default), and may be `italic`. A
family cannot have two files of the same weight and style, and needs at least
one upright file. With only one of the two lists, that family does both jobs.

`spacing`, `radius` and `elevation` are scales of numbers from 0 up, in logical
pixels. Set only the steps that differ; a missing one gets its default, which is
Material 3's for the radius and the elevation, and on Material's 4 dp grid for
the spacing:

| Scale | Steps | Defaults |
|---|---|---|
| `spacing` | `extraSmall`, `small`, `medium`, `large`, `extraLarge` | 4, 8, 16, 24, 32 |
| `radius` | `extraSmall`, `small`, `medium`, `large`, `extraLarge` | 4, 8, 12, 16, 28 |
| `elevation` | `level1`, `level2`, `level3`, `level4`, `level5` | 1, 3, 6, 8, 12 |

The `$schema` line is optional too: with it, VS Code and other editors complete
the keys, describe each one on hover and underline mistakes, such as a bad color
or an unknown key, as you type. It describes the default key names, and only the
generator checks that the files and the tokens exist and that each font family is
complete.

VS Code only downloads schemas from locations you trust. Use the quick fix
**Configure Trusted Domains...** on the warning at the `$schema` line, or add
`"https://raw.githubusercontent.com/Franklyn-R-Silva/brand_design_system/": true`
to the `json.schemaDownload.trustedDomains` setting.

### Use a brand file you already have

If the brand already has a JSON file with another name, other keys or colors
grouped in an object, describe it once in a `BrandKeyMap` and run the generator
from a script of the app, such as `tool/apply_brand.dart`:

```json
{
  "id": "lumen",
  "title": "Lumen Bakery",
  "notes": "Approved in May.",
  "colors": { "lightest": "#FFF4E5", "primary": "#C25E00", "chart": "#5E35B1" },
  "typefaces": {
    "heading": {
      "family": "Lumen",
      "files": [{ "path": "fonts/Lumen-Bold.ttf", "weight": 700 }]
    }
  }
}
```

```dart
import 'package:brand_design_system/generator.dart';

const keys = BrandKeyMap(
  fileName: 'company.json',
  keys: {
    BrandKey.name: 'title',
    BrandKey.brand50: 'colors.lightest',
    BrandKey.brand600: 'colors.primary',
    // ... and the other keys that differ.
    BrandKey.fonts: 'typefaces',
  },
  fontKeys: {
    BrandFontKey.title: 'heading.files',
    BrandFontKey.file: 'path',
  },
  ignoredKeys: {'notes', 'colors.chart', 'typefaces.heading.family'},
);

void main(List<String> args) => generateBrand(args, keys: keys);
```

```sh
dart run tool/apply_brand.dart --brand brands/lumen --out lib/app_brand.dart
```

- A dot goes into an object: `colors.primary` is the key `primary` of `colors`.
  Keys left out of the map keep their default name.
- `fontKeys` renames the keys inside `fonts`. `title` and `body` start from that
  object, and `file`, `weight` and `italic` from each entry of the lists.
- `ignoredKeys` lists what the file has for other uses. In the font lists, one
  path covers every entry: `typefaces.heading.files.format`. Any other unknown
  key still fails, so a typo is caught, and errors name the key as the file
  writes it, such as `colors.primary`.

`generateBrand` takes the same options as the command and sets the same exit
code. `Brand.load('brands/lumen', keys: keys)` only reads and checks the brand.
Import `generator.dart` only in scripts: it uses `dart:io`, which the web does
not have.

### Keep your own icon and splash settings

The generator writes `flutter_launcher_icons.yaml` and
`flutter_native_splash.yaml` again on every run, with what depends on the brand.
Pass the settings that belong to the app, such as a fullscreen splash, from a
script like `tool/apply_brand.dart`, with or without `keys`:

```dart
import 'package:brand_design_system/generator.dart';

void main(List<String> args) => generateBrand(
  args,
  nativeSplash: {'fullscreen': true, 'web': false},
  launcherIcons: {'min_sdk_android': 21},
);
```

Each entry is added to the file, or replaces the generated one with the same key.
A map, such as `android_12`, is merged key by key, so the brand's colors stay in
it. Run the same script with `--check`, not the command: the command does not
know these settings.

`null` turns a generated entry off. A background image on the splash needs it,
because `flutter_native_splash` ignores the image when there is a color:

```dart
nativeSplash: {
  'background_image': 'assets/splash_background.png',
  'color': null,
  'background_image_dark': 'assets/splash_background_dark.png',
  'color_dark': null,
},
```

### What the command does

The command:

- empties `assets/brand/` and copies into it only this brand's logos, icon,
  splash images and fonts, keeping their paths, so the other brands never reach
  the binary. The brand folder and its files must be outside `assets/brand/`, or
  the command refuses to run;
- declares the logos and the icon, and registers the fonts, in `pubspec.yaml`,
  once you add the markers of [the images](#declare-the-images) and of
  [the fonts](#register-the-fonts);
- copies the web loading logo to `web/loading_logo.<ext>`, if the app has a
  `web/` folder, for `web/index.html` to show while the app loads. Name the file
  there once, as in `<img src="loading_logo.png">`: when the next brand's logo
  has another image extension, the command changes it there, and nothing else in
  the page unless you [add `--app-name`](#name-the-app-after-the-brand);
- replaces `web/icons/apple-touch-icon.png`, if the app has one, with `appIcon`,
  even when your `launcherIcons` turn the web icons off or change their image.
  It only warns about a `web/favicon.ico`, which can still be another brand's:
  replace it yourself, or delete it and use `favicon.png`;
- writes `flutter_launcher_icons.yaml` (icon, Android's adaptive icon, web
  favicon on `brand600`) and `flutter_native_splash.yaml` (the splash image on
  `splashBackground`, and on `splashBackgroundDark` in dark mode), which those
  two tools read on their own, with
  [your own settings](#keep-your-own-icon-and-splash-settings).
  The Android and iOS icons are on only if the app has an `android/` or `ios/`
  folder. If the app already has its own version of one of these files, the
  command refuses to run;
- writes the `--out` file with one class, `AppBrand`: the brand's `id`, `name`,
  `shortName` and `company` (`name` when the file has none) as `const String`s,
  every color as a `const Color`, the text color that reads on each, black or
  white (`onBrand50`, `onAccent`, `onNavigationActive` and so on), every step of
  the three scales as a `const double` (`spacingSmall`, `radiusMedium`,
  `elevationLevel1`), the paths of the logos, the icon and the fonts in
  `assets/brand/` as `const String`s, and the name and upright weights of the
  two font families, so `const` widgets stay `const`. Every run overwrites this
  `.dart` file, but the command refuses to replace one it did not write:

```dart
const ColoredBox(
  color: AppBrand.accent,
  child: Text('New', style: TextStyle(color: AppBrand.onAccent)),
)
```

### Name the app after the brand

Add `--app-name` to also put the brand's names in the files of the app that show
them. It is off by default, because these files are yours:

| File | What changes | Value |
|---|---|---|
| `android/app/src/main/AndroidManifest.xml` | `android:label` of `<application>` | `shortName` |
| `ios/Runner/Info.plist` | `CFBundleDisplayName` | `shortName` |
| `web/index.html` | `<title>` | `name` |
| | `apple-mobile-web-app-title` | `shortName` |
| | Every `<meta name="theme-color">` | `brand600` |
| `web/manifest.json` | `name` and `short_name` | `name` and `shortName` |

Only these values change, and one that the file does not have is not added. An
Android or iOS label that is missing, or is a reference such as
`@string/app_name`, `${appName}` or `$(APP_NAME)`, gets a warning and is left
alone: set the name where the reference points to. So is the iOS one when
`shortName` itself has `${` or `$(`, which Xcode would read as a variable.

### Give each brand its own app ID

The stores and the phone tell apps apart by their ID, so each brand needs its
own:

```json
"applicationId": "com.example.quillmoor",
"bundleId": "com.example.quillmoor"
```

Add `--app-id` to put them in the native projects. It is off by default, as
`--app-name` is:

| File | What changes | Value |
|---|---|---|
| `android/app/build.gradle.kts` or `build.gradle` | `applicationId` | `applicationId` |
| `ios/Runner.xcodeproj/project.pbxproj` | `PRODUCT_BUNDLE_IDENTIFIER`, in every build configuration | `bundleId` |

- **An app that is already in a store must keep its ID.** The stores do not let it
  change, and a phone installs the new ID as a second app, not as an update.
- A brand without the ID of a platform that the app has, by its `android/` or
  `ios/` folder, fails and writes nothing, so the app cannot keep the previous
  brand's ID. A bundle ID cannot have an underscore: if the `applicationId` has
  one, an app with iOS needs a `bundleId` too.
- An iOS ID that extends the app's, such as `com.example.quillmoor.RunnerTests`,
  keeps its suffix. A watch app's `INFOPLIST_KEY_WKCompanionAppBundleIdentifier`
  gets the new ID too. On Android, `namespace` stays as it is, because the package
  of `MainActivity` follows it.
- A file whose ID is missing or is a variable, or with more than one app ID, as in
  an app with its own flavors, gets a warning and is left alone. So does an app
  with an `android/` or `ios/` folder but none of the files above, such as one
  with a renamed Xcode project: set that ID by hand. `--check` cannot tell whether
  that ID is the brand's, so with `--app-id` it exits with code 1.
- If a script of the app has these keys in `ignoredKeys`, remove them from there:
  with `--app-id`, a key that is ignored is an error.
- Services such as Firebase tie their files to the ID: replace
  `google-services.json` and `GoogleService-Info.plist` with the brand's too.

### Check the contrast

The command also checks white text on the colors an app fills behind text:
`brand600`, `brand700`, `accent`, `navigationBackground`, `navigationActive` and
`navigationHover`. Each one below WCAG AA (a contrast of 4.5:1) gets a warning,
and the files are still written:

```
Warning: accent (#00897B): white text has a contrast of 4.31:1, below WCAG AA (4.5:1). Use black text.
```

Without a `navigationBackground` in the file, a light `brand600` gets both
warnings. `navigationActive` and `navigationHover` get their own only when they
differ from `navigationBackground`. `brand50` to `brand500` are not checked: the
light end of a scale is not meant to carry white text.

Add `--fail-on-contrast`, in CI for example, to exit with code 1 and write
nothing instead. The brand then passes only when white text is readable on all of
these colors, so leave the flag out if the app uses the black `on` colors.

### Check the generated files in CI

Add `--check` to find out whether someone edited the brand and forgot to run the
command. It writes nothing and compares everything the command would write or
delete with what is on disk. When a file is missing, different or left over, it
lists the paths and exits with code 1. In CI, with the generated files
committed, as a GitHub Actions step:

```yaml
- run: flutter pub get
- run: dart run brand_design_system:generate --brand brands/lumen --out lib/app_brand.dart --check
```

If you run the command with `--app-name` or `--app-id`, add it here too. Leave
`--app-id` out if the app has an ID that the command leaves alone.

It also fails when `pubspec.yaml` does not declare a logo, the icon or a font of
`AppBrand`, by its file or its folder, with or without
[the markers](#declare-the-images).

It does not check the icons and splash screens that `flutter_launcher_icons` and
`flutter_native_splash` write.

A bad brand (a missing key, a color that is not `#rrggbb`, a token or a file that
does not exist, a path that leaves the brand folder, a negative radius, or an
unknown key or step of a scale) fails with the key that is wrong, such as `accent`,
`fonts.title[1].weight` or `radius.medium`, and writes nothing.

### Take the colors from design tokens

If the brand's colors live in a design tool that exports
[W3C Design Tokens](https://www.designtokens.org/) (DTCG), put the exported file
in the brand folder, name it in `tokens`, and point the colors at its tokens
instead of copying their values:

```json
{
  "tokens": "tokens.json",
  "brand600": "{color.brand.600}",
  "accent": "#00897B"
}
```

```json
{
  "color": {
    "$type": "color",
    "brand": { "600": { "$value": "#C25E00" } }
  }
}
```

Each of the fourteen colors, from `brand50` to `splashBackgroundDark`, and
`appIconBackground` take either form. A token's `$value` can be:

- a `#rrggbb` string;
- an alias to another token, such as `"{palette.orange}"`;
- a color object: `srgb` is read from its `components`, and any other
  `colorSpace` from its `hex`, which it then needs.

The token needs the `$type` `color`, its own or from a group above it, and must be
opaque. Anything else fails with the key and the path of the token, and writes
nothing:

```
Brand brands/lumen: brand600: token color.brand.600 -> palette.orange: not in the tokens file
```

The contrast warnings and `--check` use the colors the tokens lead to. The tokens
file is not copied into the app. Only the colors take references: fonts and scales
are still written in `brand.json`.

### Declare the images

The command only edits `pubspec.yaml` between pairs of marker comments, one for
the images and one for the fonts. Without a pair, it leaves that part alone and
prints the block to paste, once. The one of the logos and the icon goes under
`assets:` in the `flutter:` section (add the `assets:` key if there is none):

```yaml
flutter:
  assets:
    # BEGIN brand_design_system assets
    - path: "assets/brand/logos/light.png"
    - path: "assets/brand/logos/dark.png"
    - path: "assets/brand/icon.png"
    # END brand_design_system assets
```

Remove the lines you had for `assets/brand/`: the next brand may not have those
files. The app's own assets can go before or after the markers.

### Register the fonts

The block of the fonts goes under `fonts:` in the same section:

```yaml
flutter:
  fonts:
    # BEGIN brand_design_system fonts
    - family: BrandTitle
      fonts:
        - asset: "assets/brand/fonts/Lumen-Bold.ttf"
          weight: 700
    - family: BrandBody
      fonts:
        - asset: "assets/brand/fonts/Lumen-Regular.ttf"
          weight: 400
        - asset: "assets/brand/fonts/Lumen-Italic.ttf"
          weight: 400
          style: italic
    # END brand_design_system fonts
```

From then on, each run replaces the lines between the markers, at the markers'
indentation, and nothing else, so the app's own fonts can go before or after
them. `--check` covers the lines of both pairs too. The family names are the same
for every brand, and a brand without fonts leaves both families empty. If one
marker is missing, repeated or out of order, in either pair, the command fails
and writes nothing.

## Use the brand in the app

Five optional helpers build on the generated `AppBrand`. An app can keep its
own theme and use only the constants. This is a complete `lib/main.dart`:

```dart
import 'package:brand_design_system/brand_design_system.dart';
import 'package:flutter/material.dart';

import 'app_brand.dart';

const brandColors = BrandColors(
  brand50: AppBrand.brand50,
  brand100: AppBrand.brand100,
  brand200: AppBrand.brand200,
  brand300: AppBrand.brand300,
  brand400: AppBrand.brand400,
  brand500: AppBrand.brand500,
  brand600: AppBrand.brand600,
  brand700: AppBrand.brand700,
  accent: AppBrand.accent,
  navigationBackground: AppBrand.navigationBackground,
  navigationActive: AppBrand.navigationActive,
  navigationHover: AppBrand.navigationHover,
  splashBackground: AppBrand.splashBackground,
  splashBackgroundDark: AppBrand.splashBackgroundDark,
);

const brandScales = BrandScales(
  spacingExtraSmall: AppBrand.spacingExtraSmall,
  spacingSmall: AppBrand.spacingSmall,
  spacingMedium: AppBrand.spacingMedium,
  spacingLarge: AppBrand.spacingLarge,
  spacingExtraLarge: AppBrand.spacingExtraLarge,
  radiusExtraSmall: AppBrand.radiusExtraSmall,
  radiusSmall: AppBrand.radiusSmall,
  radiusMedium: AppBrand.radiusMedium,
  radiusLarge: AppBrand.radiusLarge,
  radiusExtraLarge: AppBrand.radiusExtraLarge,
  elevationLevel1: AppBrand.elevationLevel1,
  elevationLevel2: AppBrand.elevationLevel2,
  elevationLevel3: AppBrand.elevationLevel3,
  elevationLevel4: AppBrand.elevationLevel4,
  elevationLevel5: AppBrand.elevationLevel5,
);

final brandText = BrandTheme.textTheme(
  titleFontFamily: AppBrand.titleFontFamily,
  titleFontWeights: AppBrand.titleFontWeights,
  bodyFontFamily: AppBrand.bodyFontFamily,
  bodyFontWeights: AppBrand.bodyFontWeights,
);

void main() => runApp(
  MaterialApp(
    title: AppBrand.name,
    theme: BrandTheme.light(
      brandColors,
      textTheme: brandText,
      scales: brandScales,
    ),
    darkTheme: BrandTheme.dark(
      brandColors,
      textTheme: brandText,
      scales: brandScales,
    ),
    home: const Scaffold(
      body: Center(
        child: BrandLogo(
          light: AppBrand.logoLight,
          dark: AppBrand.logoDark,
          height: 48,
          semanticLabel: AppBrand.name,
        ),
      ),
    ),
  ),
);
```

- `BrandTheme` sets the primary color (`brand600` in light, `brand300` in
  dark), its container (`brand100`, `brand700`) and the secondary color
  (`accent`), with black or white text on each, whichever is easier to read.
  Material derives the rest from `brand600`.
- Material also writes text in the primary color, such as the label of a
  `TextButton`. A primary or secondary color below WCAG AA (4.5:1) on any of the
  theme's surface containers is darkened in the light theme and lightened in the
  dark one, only until it passes. `BrandColors` and `AppBrand` keep the exact
  color.
- The adjusted color also fills widgets such as `FilledButton`. For text on
  `colorScheme.primary` or `secondary`, use `colorScheme.onPrimary` or
  `onSecondary`: `AppBrand.onBrand600` and `AppBrand.onAccent` are only for
  `AppBrand.brand600` and `AppBrand.accent`. To fill the buttons with the exact
  brand color, `FilledButton.tonal` included, set their theme:

  ```dart
  theme.copyWith(
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppBrand.brand600,
        foregroundColor: AppBrand.onBrand600,
      ),
    ),
  )
  ```

- `navigationColors: true`, in `BrandTheme.light` and `BrandTheme.dark`, gives
  `NavigationBar`, `NavigationRail` and `NavigationDrawer` the brand's
  `navigationBackground` and, behind the selected item, `navigationActive`, with
  black or white icons and labels. A brand without `navigationActive` gets a
  tint of the background there. `navigationHover` shows only in the
  `NavigationBar`, also over the selected item, and only when the icons stay
  readable on it: Material has no hover color for the other two. Your own widgets
  inside them, such as a drawer's header, keep their colors. So does a disabled
  `NavigationRail` destination, whose gray can be hard to read on the brand's
  background, and a rail with `useIndicator: false` needs its own
  `selectedIconTheme`. Without the option, all three keep the colors that
  Material derives from `brand600`.
- `BrandTheme.textTheme` puts the title family in the display, headline and title
  styles and the body family in the body and label styles, at Material's sizes.
  Each style gets the weight closest to Material's that the family has (the
  lighter one on a tie), so Flutter never has to imitate one. A brand without fonts
  keeps the default typography, and so does a theme without `textTheme`. The
  fonts must be [registered](#register-the-fonts).
- `closestWeight` is the same rule for your own theme or styles. It returns null
  for a brand without fonts, so give the weight you want as the fallback:

  ```dart
  TextStyle(
    fontFamily: AppBrand.titleFontFamily,
    fontWeight: closestWeight(AppBrand.titleFontWeights, FontWeight.w600) ??
        FontWeight.w600,
  )
  ```

- `titleFontFamily` and `bodyFontFamily` are `BrandTitle` and `BrandBody` even
  for a brand without fonts. If the app has a font of its own for that case,
  check the weights, not the name:

  ```dart
  TextStyle(
    fontFamily: AppBrand.titleFontWeights.isEmpty
        ? 'AppFont'
        : AppBrand.titleFontFamily,
  )
  ```

- `BrandColors` is a `ThemeExtension`, so widgets read the whole scale with
  `Theme.of(context).extension<BrandColors>()!.brand200`. Both themes carry it;
  in your own theme, add it to `ThemeData(extensions: [brandColors])`. Its last
  four colors are optional; an app that wrote its `BrandColors` for 0.1.0 has to
  add them to get the ones the brand sets.
- `BrandScales` is a second `ThemeExtension`, with the spacing, the corner radius
  and the elevation: `Theme.of(context).extension<BrandScales>()!.radiusMedium`.
  Both themes always carry it, with the default steps when `scales` is left out.
  It is for the app's own widgets: Material's cards, buttons and dialogs keep
  their shapes and elevations.
- `BrandLogo` follows the brightness of the current `Theme`. A path that ends in
  `.svg` is drawn as SVG, any other as a raster image.

### Give the rules to an AI agent

The package ships a [skill](skills/brand-design-system-widgets/SKILL.md) that tells
an AI coding agent to take the colors, spacing, fonts and logos from the brand, not
to write them in the widget. With Dart 3.10 or newer, run this from the app's root,
and again after each update of the package:

```sh
dart run skills@ get --package brand_design_system --all
```

It installs the skill for each agent whose folder the app already has, such as
`.claude/` for Claude Code and `.agents/` for Codex. To choose the agent, add
`--agent claude` or `--agent codex`. If the command is not available, copy the text
of the file, without the lines between the two `---`, into the app's `AGENTS.md` or
`CLAUDE.md`.

## Switch brands

Each brand has its own folder in `brands/`, outside the app's assets. With
`--brand`, the app holds one brand at a time; on Android, it can also hold all of
them, with [one flavor for each](#build-every-brand-from-one-checkout). To switch,
run the same three commands with the other folder:

```sh
dart run brand_design_system:generate --brand brands/quillmoor --out lib/app_brand.dart &&
  dart run flutter_launcher_icons &&
  dart run flutter_native_splash:create
```

- To switch the app's name too, add [`--app-name`](#name-the-app-after-the-brand)
  to the first command, from then on in every run and in `--check`: a run without
  it keeps the name of the previous brand.
- To switch the app's ID too, add [`--app-id`](#give-each-brand-its-own-app-id) in
  the same way.
- If the app has the script of the [recipes](#recipes), run it in place of the
  first command, which does not know the script's settings and data.

Then build the app again: icons, splash screens and names do not change with a
hot reload. These files change:

| Command | Files |
|---|---|
| `generate` | `lib/app_brand.dart`, `assets/brand/`, the marked lines of `pubspec.yaml`, `flutter_launcher_icons.yaml`, `flutter_native_splash.yaml`, `web/loading_logo.<ext>` and its name in `web/index.html`, and `web/icons/apple-touch-icon.png` if there is one |
| `generate`, with `--app-name` | Also the names in `AndroidManifest.xml`, `Info.plist`, `web/index.html` and `web/manifest.json`, and the `theme-color` of `web/index.html` |
| `generate`, with `--app-id` | Also the ID in `android/app/build.gradle.kts` or `build.gradle`, and in `ios/Runner.xcodeproj/project.pbxproj` |
| `flutter_launcher_icons` | The launcher icons in `android/` and `ios/`, `web/favicon.png`, `web/icons/` and the icons and colors of `web/manifest.json` |
| `flutter_native_splash:create` | The splash images, colors and styles in `android/`, `ios/` and `web/` |

What to commit:

- **Always:** the brand folders, and the script if you [use one](#recipes).
- **If the repository keeps one brand applied:** also everything in the table and
  what the script writes, in one commit, new and deleted files included, so the
  app builds right after a clone and
  [`--check`](#check-the-generated-files-in-ci) passes.
- **If CI builds every brand:** run the three commands before each
  `flutter build`, and do not commit the result of a switch. On Android,
  [flavors](#build-every-brand-from-one-checkout) need only one run.

Without `--app-id`, the command does not change what makes each brand a separate
app in the stores: the application ID and the bundle ID. It never changes the
signing or the files of services such as Firebase, which must match the ID.

## Build every brand from one checkout

On Android, each brand can be a
[flavor](https://docs.flutter.dev/deployment/flavors) of the app. Pass the folder
that has all the brand folders to `--brands`, in place of `--brand`:

```sh
dart run brand_design_system:generate --brands brands --out lib/app_brand.dart &&
  dart run flutter_launcher_icons &&
  dart run flutter_native_splash:create --all-flavors

flutter run --flavor quillmoor
flutter build appbundle --flavor lumen
```

`--all-flavors` needs `flutter_native_splash` 2.4.4 or newer. The app needs this,
once:

1. In `pubspec.yaml`, the brand of a build without `--flavor`, and
   [the markers of the images](#declare-the-images), which then get the images of
   every brand, each only for its own flavor. Without a `default-flavor` that is
   the `id` of a brand, the command fails and writes nothing.

   ```yaml
   flutter:
     default-flavor: lumen
     assets:
       # BEGIN brand_design_system assets
       # END brand_design_system assets
   ```

2. In the `android` block of `android/app/build.gradle.kts` or `build.gradle`,
   these comments, which get a flavor for each brand, with its `applicationId` and
   `shortName`. Without them, the command prints the block to paste, and `--check`
   fails.

   ```kotlin
   // BEGIN brand_design_system flavors
   // END brand_design_system flavors
   ```

3. In `android/app/src/main/AndroidManifest.xml`, `android:label="${appName}"` in
   `<application>`, which reads that name. With another label, the command warns,
   and `--check` fails unless it is a reference, such as `@string/app_name`, which
   can have a name for each flavor.

`AppBrand` is the same class, and its values are still `const`: Flutter's
`appFlavor` picks the brand. `flutter test --flavor lumen` tests one of them. A
flavor that is not one of the brands does not compile, so no app gets the values
of another client.

- **What each brand needs.** An `applicationId`, and an `id` that can be the name
  of a flavor: letters, digits and `_`, starting with a letter, but not with
  `test`. Neither can repeat. Otherwise, the command names the brand and the key
  and writes nothing.
- **No fonts.** A brand with `fonts` is an error: `pubspec.yaml` cannot limit a
  font to one flavor, so it would ship in the apps of the other clients too.
- **Android only.** iOS and the web keep `--brand`, and the command does not
  change `ios/` or `web/`. The two modes write the same files, so do not use both
  in one checkout: `--brand` warns when it finds the files of `--brands`. To go
  back to `--brand`, remove the `default-flavor`, the lines between the flavor
  markers and the `flutter_launcher_icons-<id>.yaml` and
  `flutter_native_splash-<id>.yaml` files, and put a name in `android:label`.
- **An app that used `--brand`.** `flutter_launcher_icons` and
  `flutter_native_splash` left the images of the last brand in
  `android/app/src/main/res/`, which goes into every app. Delete them there: they
  now write to `android/app/src/<id>/res/`. The command warns until you do.
- **A removed brand.** Delete its folder and run the command again: its flavor, its
  assets and its two yaml files go away. `android/app/src/<id>/`, from the two
  tools, is yours to delete.
- **The other options.** `--check` and `--fail-on-contrast` cover all the brands,
  and each message says which one it is about. `--app-name` and `--app-id` are not
  accepted, as every flavor has its own name and ID. In
  [a script](#keep-your-own-icon-and-splash-settings), `nativeSplash` and
  `launcherIcons` apply to every brand.

## Recipes

These need a script of the app, `tool/apply_brand.dart`, which has all of them.
Keep the parts you use:

```dart
import 'dart:convert';
import 'dart:io';

import 'package:brand_design_system/generator.dart';

// The app's own data in brand.json.
const keys = BrandKeyMap(ignoredKeys: {'supportEmail'});

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/apply_brand.dart <brand folder>');
    exitCode = 64;
    return;
  }
  // Such as: brands/quillmoor --check
  final [dir, ...options] = args;
  final splashDark = '$dir/splash_dark.png';
  final Brand brand;
  final String email;
  try {
    brand = Brand.load(dir, keys: keys);
    // The package does not check the script's own files and keys.
    if (!File(splashDark).existsSync()) {
      throw BrandException('image_dark', 'file not found: $splashDark');
    }
    final file = File('$dir/${keys.fileName}');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final value = json['supportEmail'];
    if (value is! String || value.isEmpty) {
      throw const BrandException('supportEmail', 'required');
    }
    email = value;
  } on Exception catch (e) {
    stderr.writeln('Brand $dir: $e');
    exitCode = 1;
    return;
  }
  String color(BrandKey key) =>
      '#${brand.colors[key]!.toRadixString(16).padLeft(6, '0')}';

  generateBrand(
    ['--brand', dir, '--out', 'lib/app_brand.dart', ...options],
    keys: keys,
    // A dark splash image.
    nativeSplash: {
      'image_dark': splashDark,
      if (brand.splashImageAndroid12 != null)
        'android_12': {'image_dark': splashDark},
    },
    // The colors of web/manifest.json.
    launcherIcons: {
      'web': {
        'background_color': color(BrandKey.splashBackground),
        'theme_color': color(BrandKey.navigationBackground),
      },
    },
  );
  if (exitCode != 0 || options.contains('--check')) return;

  // The app's own data, as Dart.
  final literal = jsonEncode(email).replaceAll(r'$', r'\$');
  File('lib/brand_data.dart')
      .writeAsStringSync('const String supportEmail = $literal;\n');
}
```

It takes the place of the first command, with the same options, such as
`--app-name` and `--app-id`:

```sh
dart run tool/apply_brand.dart brands/quillmoor &&
  dart run flutter_launcher_icons &&
  dart run flutter_native_splash:create
```

In CI, run it with `--check` too: the command's own `--check` does not know these
settings and keys, and fails.

- **A dark splash image.** `splashImage` is one image for both modes. The script
  adds a second one for dark mode, `splash_dark.png`, that every brand folder
  must then have. `flutter_native_splash` reads it from there, so it does not go
  into `assets/brand/`. If the brand has a `splashImageAndroid12`, the script uses
  the same file on Android 12 and newer, which crop it to a circle: make it
  1152x1152, with the content inside a 768-pixel circle. Without that key, they
  show the launcher icon in both modes.
- **The colors of `web/manifest.json`.** Both are `brand600` by default, and
  `flutter_launcher_icons` writes them. `background_color` fills the screen while
  an installed web app opens, so the splash background fits better there. A
  `theme-color` in `web/index.html` wins over `theme_color` once the page is open,
  and `--app-name` sets it to `brand600`: with both, leave `theme_color` out.
- **A maskable icon.** `flutter_launcher_icons` also uses `appIcon` for the
  maskable icons of the web, which Android crops, down to a centered circle of
  80% of the width. If your icon is transparent or has something outside that
  circle, keep a version for it in the brand folder, in both sizes, and copy it
  after the tool, which writes these files on every run:

  ```sh
  dart run tool/apply_brand.dart brands/lumen &&
    dart run flutter_launcher_icons &&
    cp brands/lumen/maskable-192.png web/icons/Icon-maskable-192.png &&
    cp brands/lumen/maskable-512.png web/icons/Icon-maskable-512.png &&
    dart run flutter_native_splash:create
  ```

- **Your own data.** Add the key to every `brand.json`, such as
  `"supportEmail": "help@quillmoor.example"`, and to `ignoredKeys`, or the
  command fails on an unknown key. The script stops at a brand without it, and
  writes it to `lib/brand_data.dart`, which `--check` does not compare. An
  editor still underlines the key if the file has the `$schema` line.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Questions go to
[Discussions](https://github.com/Franklyn-R-Silva/brand_design_system/discussions/categories/q-a).
Report security problems privately, as [SECURITY.md](SECURITY.md) describes.

## License

[MIT](LICENSE)
