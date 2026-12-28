// Pure Dart, without dart:ui: the generator runs under `dart run`, where
// Flutter's Color.computeLuminance is not available.
import 'dart:math' as math;

/// The smallest contrast ratio WCAG 2 AA allows for normal-size text.
const double minTextContrast = 4.5;

/// The WCAG 2 contrast ratio between two `0xRRGGBB` colors, from 1 to 21.
///
/// The order does not matter. WCAG says not to round the result: 4.499 fails
/// [minTextContrast].
double contrastRatio(int a, int b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Black (`0x000000`) or white (`0xFFFFFF`), whichever is easier to read on
/// [background].
///
/// The answer always passes [minTextContrast]: the two ratios multiply to 21,
/// so the larger one is at least √21 ≈ 4.58.
int readableTextOn(int background) =>
    contrastRatio(background, 0x000000) >= contrastRatio(background, 0xFFFFFF)
    ? 0x000000
    : 0xFFFFFF;

double _relativeLuminance(int rgb) =>
    0.2126 * _linear(rgb >> 16) +
    0.7152 * _linear(rgb >> 8) +
    0.0722 * _linear(rgb);

double _linear(int channel) {
  final c = (channel & 0xFF) / 255;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4) as double;
}
