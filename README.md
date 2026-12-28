# brand_design_system

<p>
  <a href="https://github.com/Franklyn-R-Silva/brand_design_system/actions/workflows/ci.yaml"><img src="https://github.com/Franklyn-R-Silva/brand_design_system/actions/workflows/ci.yaml/badge.svg" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"></a>
</p>

**A brand design system for white-label Flutter apps: one brand JSON file
becomes the app's colors, theme, logo and fonts, chosen at build time.**

> **Work in progress.** This is the `0.1.0-dev` skeleton: the package has no
> API yet and is not on pub.dev. The sections below describe where it is
> going, not what you can call today.

## What it will do

You ship the same app to several companies, and each wants its own colors,
logo and font. Instead of editing screens per company, each brand lives in a
folder with a `brand.json` (colors, names, logo files, font files), and the
brand is picked when you build:

- **Brand file.** Read and validate the JSON: colors in `#rrggbb`, every
  referenced file present, required keys not empty, with defaults for the
  optional ones.
- **Generator.** A command-line tool writes a Dart class with the colors as
  `const Color` and the asset paths as `const String`, so `const` widgets stay
  `const`, and copies only the chosen brand's files into the app's assets.
- **Runtime helpers.** A `ThemeExtension` with the brand colors, a light and a
  dark theme built from them, and a logo widget that picks the variant for the
  current brightness.
- **Catalog.** The [example app](example/) becomes a visual catalog of common
  components under fictional brands, with brand and brightness switches.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Report security problems privately, as
[SECURITY.md](SECURITY.md) describes.

## License

[MIT](LICENSE)
