import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image/image.dart' as img;
import 'package:screengen/models/saved_template.dart';
import 'package:screengen/models/screenshot_config.dart';
import 'package:screengen/models/target_size.dart';
import 'package:screengen/services/export_service.dart';
import 'package:screengen/services/template_service.dart';
import 'package:screengen/ui/widgets/export_toolbar.dart';
import 'package:screengen/ui/widgets/frame_controls.dart';
import 'package:screengen/utils/color_utils.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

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

  group('TargetSize 2026 Store Specs', () {
    test('contains only the sole 2026 Apple 6.3" target and Google Play 9:16 target', () {
      expect(TargetSize.presets.length, 2);
      expect(TargetSize.exportTargets.length, 2);

      final apple = TargetSize.apple;
      expect(apple.width, 1206);
      expect(apple.height, 2622);
      expect(apple.logicalWidth * apple.pixelRatio, 1206.0);
      expect(apple.logicalHeight * apple.pixelRatio, 2622.0);
      expect(apple.folderName, 'apple_1206x2622');
      expect(apple.category, TargetDeviceCategory.iPhone);

      final play = TargetSize.googlePlay;
      expect(play.width, 1440);
      expect(play.height, 2560);
      expect(play.logicalWidth * play.pixelRatio, 1440.0);
      expect(play.logicalHeight * play.pixelRatio, 2560.0);
      expect(play.width / play.height, closeTo(9 / 16, 1e-9));
      expect(play.folderName, 'play_1440x2560');
      expect(play.category, TargetDeviceCategory.android);

      // Legacy sizes must be removed.
      expect(
        TargetSize.presets.where((t) => t.width == 1242 || t.width == 1290),
        isEmpty,
      );
    });

    test('ScreenshotConfig defaults to Apple 1206x2622', () {
      final config = ScreenshotConfig();
      expect(config.targetSize, TargetSize.apple);
      expect(config.exportWidth, 1206);
      expect(config.exportHeight, 2622);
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

  group('Opaque 24-bit RGB PNG Export Pipeline', () {
    test('encodeOpaqueRgbPng strips alpha channel cleanly', () {
      // 4x2 RGBA buffer with semi-transparent pixels
      final rgba = Uint8List.fromList([
        10, 20, 30, 128, 40, 50, 60, 0, 70, 80, 90, 255, 100, 110, 120, 64,
        15, 25, 35, 200, 45, 55, 65, 10, 75, 85, 95, 255, 105, 115, 125, 128,
      ]);

      final pngBytes = ExportService.encodeOpaqueRgbPng(rgba, 4, 2);
      final decoded = img.decodePng(pngBytes);

      expect(decoded, isNotNull);
      expect(decoded!.width, 4);
      expect(decoded.height, 2);
      expect(decoded.numChannels, 3);
      expect(decoded.hasAlpha, isFalse);
      expect(decoded.getPixel(0, 0).r, 10);
      expect(decoded.getPixel(0, 0).g, 20);
      expect(decoded.getPixel(0, 0).b, 30);
    });

    test('verifyExportedPng rejects 32-bit RGBA PNGs with alpha', () {
      final rgbaImg = img.Image(width: 1206, height: 2622, numChannels: 4);
      final rgbaPng = Uint8List.fromList(img.encodePng(rgbaImg, level: 1));

      expect(
        () => ExportService.verifyExportedPng(
          pngBytes: rgbaPng,
          target: TargetSize.apple,
          slideName: 'AlphaTest',
        ),
        throwsA(anyOf(isA<AssertionError>(), isA<StateError>())),
      );
    });

    testWidgets(
      'exportBothStores renders exact 1206x2622 and 1440x2560 24-bit opaque PNGs',
      (tester) async {
        final tempDir = Directory.systemTemp.createTempSync('screengen_export_test_');
        addTearDown(() {
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        late BuildContext capturedContext;
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                capturedContext = context;
                return const Scaffold(body: SizedBox.expand());
              },
            ),
          ),
        );

        final config = ScreenshotConfig(
          headlineFontFamily: 'SystemTestFont',
          subheadFontFamily: 'SystemTestFont',
          headlineText: 'Focus Without Noise',
          subheadText: 'Plan your day in seconds.',
        );

        final result = await tester.runAsync(() async {
          return ExportService.exportBothStores(
            context: capturedContext,
            config: config,
            slideName: 'HeroSlide',
            outputDirectory: tempDir.path,
            useIsolateEncoding: false,
          );
        });

        expect(result, isNotNull);
        expect(result!.success, isTrue);
        expect(result.artifacts.length, 2);

        final appleFile = File('${tempDir.path}/apple_1206x2622/HeroSlide.png');
        final playFile = File('${tempDir.path}/play_1440x2560/HeroSlide.png');
        expect(appleFile.existsSync(), isTrue);
        expect(playFile.existsSync(), isTrue);

        final appleInfo = img.PngDecoder().startDecode(appleFile.readAsBytesSync()) as img.PngInfo?;
        expect(appleInfo, isNotNull);
        expect(appleInfo!.width, 1206);
        expect(appleInfo.height, 2622);
        expect(appleInfo.colorType, img.PngColorType.rgb);

        final playInfo = img.PngDecoder().startDecode(playFile.readAsBytesSync()) as img.PngInfo?;
        expect(playInfo, isNotNull);
        expect(playInfo!.width, 1440);
        expect(playInfo.height, 2560);
        expect(playInfo.colorType, img.PngColorType.rgb);

        // On macOS, also verify directly with Apple's `sips` tool that hasAlpha is strictly `no`.
        if (Platform.isMacOS) {
          final appleSips = Process.runSync('sips', [
            '-g', 'pixelWidth',
            '-g', 'pixelHeight',
            '-g', 'hasAlpha',
            appleFile.path,
          ]);
          expect(appleSips.exitCode, 0);
          final appleOut = appleSips.stdout.toString();
          expect(appleOut, contains('pixelWidth: 1206'));
          expect(appleOut, contains('pixelHeight: 2622'));
          expect(appleOut, contains('hasAlpha: no'));

          final playSips = Process.runSync('sips', [
            '-g', 'pixelWidth',
            '-g', 'pixelHeight',
            '-g', 'hasAlpha',
            playFile.path,
          ]);
          expect(playSips.exitCode, 0);
          final playOut = playSips.stdout.toString();
          expect(playOut, contains('pixelWidth: 1440'));
          expect(playOut, contains('pixelHeight: 2560'));
          expect(playOut, contains('hasAlpha: no'));
        }
      },
      timeout: const Timeout(Duration(seconds: 30)),
    );
  });

  group('ExportToolbar Preview Toggle', () {
    testWidgets('switches live preview between Apple 1206x2622 and Google Play 1440x2560', (tester) async {
      ScreenshotConfig current = ScreenshotConfig();
      final boundaryKey = GlobalKey();

      await tester.binding.setSurfaceSize(const Size(1280, 200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return ExportToolbar(
                  config: current,
                  boundaryKey: boundaryKey,
                  onConfigChanged: (updated) {
                    setState(() => current = updated);
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Export Both Stores'), findsOneWidget);
      expect(find.text('1206 × 2622 · RGB24'), findsOneWidget);

      await tester.tap(find.text('Google Play'));
      await tester.pump();
      expect(current.targetSize, TargetSize.googlePlay);
      expect(find.text('1440 × 2560 · RGB24'), findsOneWidget);

      await tester.tap(find.text('Apple 6.3"'));
      await tester.pump();
      expect(current.targetSize, TargetSize.apple);
      expect(find.text('1206 × 2622 · RGB24'), findsOneWidget);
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
