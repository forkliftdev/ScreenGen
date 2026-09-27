import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screengen/models/screenshot_config.dart';
import 'package:screengen/models/target_size.dart';
import 'package:screengen/services/template_service.dart';
import 'package:screengen/utils/color_utils.dart';

void main() {
  group('ColorUtils Hex Parsing & Conversion', () {
    test('parses 6-character hex strings correctly', () {
      final color = ColorUtils.parseHex('#FF007A');
      expect(color.r * 255, closeTo(255, 1));
      expect(color.g * 255, closeTo(0, 1));
      expect(color.b * 255, closeTo(122, 2));
    });

    test('parses 3-character hex shorthand', () {
      final color = ColorUtils.parseHex('#FFF');
      expect(color, Colors.white);
    });

    test('converts Color to uppercase Hex string', () {
      const color = Color(0xFF1E1B4B);
      final hex = ColorUtils.toHex(color);
      expect(hex, '#1E1B4B');
    });
  });

  group('TargetSize Presets', () {
    test('contains Apple iPad 13" target preset (2064 x 2752)', () {
      final ipadTarget = TargetSize.presets.firstWhere(
        (t) => t.width == 2064 && t.height == 2752,
      );
      expect(ipadTarget, isNotNull);
      expect(ipadTarget.category, TargetDeviceCategory.iPad);
    });

    test('contains Apple iPhone 6.5" target preset (1242 x 2688)', () {
      final iphoneTarget = TargetSize.presets.firstWhere(
        (t) => t.width == 1242 && t.height == 2688,
      );
      expect(iphoneTarget, isNotNull);
      expect(iphoneTarget.category, TargetDeviceCategory.iPhone);
    });
  });

  group('ScreenshotConfig Gradient Generation', () {
    test('generates linear gradient from hex colors', () {
      final config = ScreenshotConfig(
        hexColors: ['#0F172A', '#1E1B4B', '#4338CA'],
        gradientType: GradientType.linear,
      );

      final gradient = config.buildGradient();
      expect(gradient, isA<LinearGradient>());
      expect((gradient as LinearGradient).colors.length, 3);
    });
  });

  group('SavedTemplate & TemplateService', () {
    test('converts ScreenshotConfig to SavedTemplate and re-applies cleanly', () {
      final initialConfig = ScreenshotConfig(
        headlineFontFamily: 'PT Serif',
        headlineFontSize: 72.0,
        subheadFontFamily: 'Lora',
        cropTopStatusBar: 44.0,
        frameCornerRadius: 30.0,
      );

      final template = TemplateService.configToTemplate(initialConfig, 'Test Times Style');
      expect(template.name, 'Test Times Style');
      expect(template.headlineFontFamily, 'PT Serif');
      expect(template.cropTopStatusBar, 44.0);

      final blankConfig = ScreenshotConfig();
      final restoredConfig = TemplateService.applyTemplateToConfig(template, blankConfig);

      expect(restoredConfig.headlineFontFamily, 'PT Serif');
      expect(restoredConfig.headlineFontSize, 72.0);
      expect(restoredConfig.subheadFontFamily, 'Lora');
      expect(restoredConfig.cropTopStatusBar, 44.0);
      expect(restoredConfig.frameCornerRadius, 30.0);
    });
  });
}
