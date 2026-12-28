import 'package:brand_design_system/src/contrast.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('contrastRatio', () {
    test('runs from 1 for the same color to 21 for black on white', () {
      expect(contrastRatio(0x336699, 0x336699), 1);
      expect(contrastRatio(0x000000, 0xFFFFFF), closeTo(21, 1e-9));
    });

    test('does not depend on the order', () {
      expect(
        contrastRatio(0xFFD600, 0x1A237E),
        contrastRatio(0x1A237E, 0xFFD600),
      );
    });

    // The well-known AA edge: #767676 is the lightest gray that passes on white.
    test('matches WCAG around the AA limit', () {
      expect(contrastRatio(0x767676, 0xFFFFFF), closeTo(4.54, 0.01));
      expect(contrastRatio(0x777777, 0xFFFFFF), closeTo(4.48, 0.01));
      expect(
        contrastRatio(0x767676, 0xFFFFFF),
        greaterThanOrEqualTo(minTextContrast),
      );
      expect(contrastRatio(0x777777, 0xFFFFFF), lessThan(minTextContrast));
    });

    test('ignores bits above 0xRRGGBB, such as an alpha byte', () {
      expect(
        contrastRatio(0xFF767676, 0xFFFFFF),
        contrastRatio(0x767676, 0xFFFFFF),
      );
    });
  });

  group('readableTextOn', () {
    test('picks black on a light color and white on a dark one', () {
      expect(readableTextOn(0xFFD600), 0x000000); // yellow accent
      expect(readableTextOn(0xFFFFFF), 0x000000);
      expect(readableTextOn(0x1A237E), 0xFFFFFF); // navy
      expect(readableTextOn(0x000000), 0xFFFFFF);
    });

    test('always passes AA, even on a mid gray', () {
      for (var v = 0; v <= 0xFF; v++) {
        final gray = v << 16 | v << 8 | v;
        expect(
          contrastRatio(gray, readableTextOn(gray)),
          greaterThanOrEqualTo(minTextContrast),
          reason: '0x${gray.toRadixString(16).padLeft(6, '0')}',
        );
      }
    });
  });
}
