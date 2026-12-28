# Security Policy

## Supported versions

Security fixes are applied to the
[latest release](https://github.com/Franklyn-R-Silva/brand_design_system/releases).
Please upgrade to the most recent version before reporting an issue.

| Version | Supported |
|---------|-----------|
| Latest release | ✅ |
| Older releases | ❌ |

## Reporting a vulnerability

`brand_design_system` reads a brand file and the files it points to, and its
generator writes Dart code and copies assets into your app at build time. A
vulnerability is possible there — for example a brand file that makes the
generator read or write outside the folders you gave it — or in this
repository's GitHub Actions workflows. If you find one, please report it
privately rather than in a public issue.

**Preferred:** use GitHub's
[private vulnerability reporting](https://github.com/Franklyn-R-Silva/brand_design_system/security/advisories/new)
("Report a vulnerability" under the Security tab).

**Alternative:** email the maintainer at franklyn.dev.mobile@gmail.com with:

- a description of the vulnerability and its impact;
- steps to reproduce, or a proof of concept;
- the `brand_design_system` and Flutter versions affected.

## Response expectations

- **Acknowledgement:** within 5 business days.
- **Assessment and fix timeline:** communicated after triage.
- **Disclosure:** coordinated — please allow a reasonable window to release a
  fix before any public disclosure. Reporters are credited in the release
  notes unless they prefer to stay anonymous.
