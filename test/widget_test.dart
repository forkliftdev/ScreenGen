import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screengen/models/saved_template.dart';
import 'package:screengen/models/screenshot_config.dart';
import 'package:screengen/models/target_size.dart';
import 'package:screengen/services/template_service.dart';
import 'package:screengen/ui/widgets/frame_controls.dart';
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

    test('contains Android Phone Portrait target preset (1080 x 1920)', () {
      final androidTarget = TargetSize.presets.firstWhere(
        (t) => t.width == 1080 && t.height == 1920,
      );
      expect(androidTarget, isNotNull);
      expect(androidTarget.category, TargetDeviceCategory.android);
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
      expect(restoredConfig.frameShadowLightAngle, 0.0);
    });

    test('preserves frameShadowLightAngle across template save/load and defaults legacy maps to 0.0', () {
      final angledConfig = ScreenshotConfig(frameShadowLightAngle: -35.0);
      final template = TemplateService.configToTemplate(angledConfig, 'Left Light');
      final roundTrip = SavedTemplate.fromJson(template.toJson());
      expect(roundTrip.frameShadowLightAngle, -35.0);

      final applied = TemplateService.applyTemplateToConfig(roundTrip, ScreenshotConfig());
      expect(applied.frameShadowLightAngle, -35.0);

      final legacy = SavedTemplate.fromMap({'id': 'legacy', 'name': 'Old'});
      expect(legacy.frameShadowLightAngle, 0.0);
    });
  });

  group('FrameControls Drop Shadow Light Source', () {
    testWidgets('switches light source between Left, 12 o\'clock, and Right', (tester) async {
      ScreenshotConfig current = ScreenshotConfig();
      expect(current.frameShadowLightAngle, 0.0);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StatefulBuilder(
                builder: (context, setState) {
                  return FrameControls(
                    config: current,
                    onConfigChanged: (updated) {
                      setState(() => current = updated);
                    },
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('12 o\'clock (0°)'), findsOneWidget);

      await tester.ensureVisible(find.text('Left'));
      await tester.tap(find.text('Left'));
      await tester.pump();
      expect(current.frameShadowLightAngle, -35.0);
      expect(find.text('Left (-35°)'), findsOneWidget);

      await tester.tap(find.text('Right'));
      await tester.pump();
      expect(current.frameShadowLightAngle, 35.0);
      expect(find.text('Right (+35°)'), findsOneWidget);

      await tester.tap(find.text('12 o\'clock'));
      await tester.pump();
      expect(current.frameShadowLightAngle, 0.0);
      expect(find.text('12 o\'clock (0°)'), findsOneWidget);
    });
  });
}
