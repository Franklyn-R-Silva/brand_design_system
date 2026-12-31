# Contributing to brand_design_system

Thanks for stopping by. brand_design_system has one maintainer, so every bug
report, question and pull request helps, and none of them has to be perfect: a
two-line issue is enough to start.

- **Something broke, or you want a feature?**
  [Open an issue](https://github.com/Franklyn-R-Silva/brand_design_system/issues/new/choose).
  Only "what happened" and one checkbox are required.
- **A question, or not sure it is a bug?** Ask in
  [Discussions](https://github.com/Franklyn-R-Silva/brand_design_system/discussions/categories/q-a).
- **A small fix you'll make yourself?** No issue needed: open the pull request
  directly and describe the problem in it.
- **A new feature or a change to the public API?** Open an issue first, so we
  can agree on the approach before you spend the time.

Please be kind ([Code of Conduct](CODE_OF_CONDUCT.md)), and report security
problems [privately](SECURITY.md), not in an issue.

## Your first contribution in 5 minutes

You need Git and **Flutter 3.32 or newer**, the oldest version `pubspec.yaml`
supports; CI checks it.

```sh
# Fork the repository on GitHub, then:
git clone https://github.com/<your-user>/brand_design_system.git
cd brand_design_system
flutter pub get          # also resolves example/

git checkout -b fix/short-description
```

Make the change, push the branch and open a pull request. CI runs the checks.

### Before you push

```sh
dart format .                  # auto-format
flutter analyze --fatal-infos  # static analysis; infos fail the build
flutter test                   # CI also holds lib/ to a line-coverage floor
```

### After you open the pull request

- **First PR here?** GitHub holds the CI run until the maintainer approves it.
  That is GitHub's default for forks, not a judgement on your change.
- **CI goes red and you don't know why?** Say so in the PR. Help is part of the
  review.
- **No version bump, no changelog entry needed.** Both are written when a
  release is cut, and you are credited there.
- Draft PRs are welcome when you want feedback early.

## Guidelines

- All **public** members need `///` documentation comments, in **English**
  (`public_member_api_docs` is on, and pub.dev scores dartdoc coverage).
- No real company's name, logo or colors in the repository: examples and tests
  use fictional brands.
- A new feature or a bug fix comes with a test that fails without it.
- Match the existing style; `analysis_options.yaml` is the source of truth.
- A change to the public API also updates `llms.txt` in the same PR: AI
  assistants read it to learn and recommend the package. If it changes what a
  widget should use, it also updates the skill in `skills/`, which ships to the
  apps' coding agents.
- A new `brand.json` key (`BrandKey`), or a new rule for one, also goes into
  `brand_design_system.schema.json`, which gives editors completion and inline
  errors; a test compares it with the reader.

### Updating the README media

The banner is `tool/banner.html` and the diagram is
`screenshots/how-it-works.svg`; the command that renders each to its PNG is in
its first lines. Both images are drawings, not screenshots of the package, so
they only change when the idea they show changes.

`screenshots/generate.gif` is a real run: when what the generator prints or
writes changes, rebuild it with `python3 tool/build_media.py` (needs Pillow).

`screenshots/catalog.gif` is recorded from the catalog: when what the catalog
shows changes, rebuild it with `python3 tool/build_catalog_gif.py`, after the
web build that its first lines describe.

### The catalog

`example/` is a [Widgetbook](https://pub.dev/packages/widgetbook) catalog;
[its README](example/README.md) says how to run it. Add a use case in
`example/lib/use_cases.dart`, with its colors taken from the theme:
`flutter test`, run from `example/`, renders it under every brand in light and
dark. A push to `main` publishes the catalog to
[GitHub Pages](https://franklyn-r-silva.github.io/brand_design_system/).

### Commit messages

This project uses **Conventional Commits**: they keep the history readable and
make the next version bump obvious at a glance. Don't let it block you; a
title can be fixed before merge.

| Prefix | When to use | Version effect |
|---|---|---|
| `feat: ...` | New feature | minor bump |
| `fix: ...` | Bug fix | patch bump |
| `feat!: ...` | Breaking change | major bump |
| `docs: ...` | Documentation only | no bump |
| `test: ...` | Adding/fixing tests | no bump |
| `refactor: ...` | Refactor without behavior change | no bump |
| `chore: ...` / `ci: ...` | Maintenance, CI, tooling | no bump |

### What CI checks

`main` is protected: every change arrives through a PR, and the branch ruleset
holds the merge until `check`, `test (stable)`, `test (beta)`, `pana` and
`min Flutter (3.32.0)` are green.

| Check | What it runs |
|---|---|
| `check` | format, `flutter analyze --fatal-infos`, `flutter pub publish --dry-run`, `skills_lint` on `skills/` |
| `test (stable)`, `test (beta)` | `flutter test` in the package, with a coverage floor, and in `example/` |
| `pana` | the pub.dev score; any point below the maximum fails |
| `build catalog` | builds `example/` for the web |
| `min Flutter (3.32.0)` | analyze on the oldest Flutter `pubspec.yaml` claims |
| `dependency review` | fails if the PR adds a package or action with a known vulnerability |

Pushes to `main` also run `scorecard` (`.github/workflows/scorecard.yml`, also
weekly): OpenSSF Scorecard grades how the repository is run and files every
gap under Security > Code scanning.

Actions in `.github/workflows/` are pinned to a full commit SHA with the version
as a trailing comment (`uses: owner/action@<sha> # vX.Y.Z`); Dependabot keeps
both up to date. A tag can be moved to point at other code; a SHA cannot.

## For maintainers

### Release process

1. In one commit, set `version:` in `pubspec.yaml` and add a section at the top
   of `CHANGELOG.md` crediting outside contributors.
2. Merge it, then push the tag from `main`:

   ```sh
   git tag vX.Y.Z
   git push origin vX.Y.Z
   ```

   The `Release` workflow refuses a tag that is not on `main` or does not
   match `pubspec.yaml` and the top `CHANGELOG.md` heading, re-runs analyze and
   the tests, publishes to pub.dev (automated publishing through the `pub.dev`
   environment, no secret involved), and then creates the GitHub Release from
   the changelog section plus GitHub's generated notes, grouped by PR label
   (`.github/release.yml`). The tag also asks Context7 to re-index the docs
   (`.github/workflows/context7.yml`, which needs the `CONTEXT7_API_KEY`
   secret), so AI assistants read the new version; after a docs-only change on
   `main`, run that workflow by hand from the Actions tab.
3. **The first version is the exception.** pub.dev only turns on automated
   publishing for a package that already exists, so publish it by hand with
   `flutter pub publish`, then enable automated publishing in the package's
   Admin tab (this repository, tag pattern `v{{version}}`, environment
   `pub.dev`). Its tag run stops at `publish` (the version already exists), so
   also create its GitHub Release by hand:
   `gh release create v0.1.0 --notes-file <the 0.1.0 section of CHANGELOG.md>`.
   From then on, never publish by hand: the tag does it.

### Dependency updates

Dependabot opens PRs monthly for the GitHub Actions and for the pub
dependencies (package and example), each ecosystem grouped. Updates wait seven
days after a release, so a hijacked one is usually pulled before it reaches a
PR.

## License

By contributing, you agree that your contributions will be licensed under the
project's [MIT License](LICENSE).
