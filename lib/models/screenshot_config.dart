import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'target_size.dart';
import '../utils/color_utils.dart';

enum GradientType { linear, radial, sweep }

enum ImagePosition { center, top, bottom }

class ScreenshotConfig {
  // Target Canvas Dimensions
  TargetSize targetSize;
  int customWidth;
  int customHeight;

  // Background & Gradient
  List<String> hexColors;
  GradientType gradientType;
  double gradientAngle;
  double gradientOffsetY;
  bool showNoise;

  // Typography - Headline
  String headlineText;
  String headlineFontFamily;
  double headlineFontSize;
  FontWeight headlineWeight;
  TextAlign headlineAlignment;
  String headlineColorHex;
  double headlineOffsetX;
  double headlineOffsetY;

  // Typography - Subhead
  String subheadText;
  String subheadFontFamily;
  double subheadFontSize;
  FontWeight subheadWeight;
  TextAlign subheadAlignment;
  String subheadColorHex;
  double subheadOffsetX;
  double subheadOffsetY;

  // Typography - Badge / Tag
  String badgeText;
  String badgeBgHex;
  String badgeTextColorHex;
  bool showBadge;

  // Screenshot Image & Framing
  Uint8List? imageBytes;
  String? imageName;
  double frameCornerRadius;
  double frameShadowBlur;
  double frameShadowOpacity;
  double frameShadowOffsetY;
  double frameShadowLightAngle;
  String frameShadowColorHex;
  double frameBorderWidth;
  String frameBorderColorHex;
  ImagePosition imagePosition;
  double imageScale;
  double imageOffsetX;
  double imageOffsetY;

  // Status Bar Removal / Crop
  double cropTopStatusBar;

  ScreenshotConfig({
    TargetSize? targetSize,
    this.customWidth = 1242,
    this.customHeight = 2688,
    List<String>? hexColors,
    this.gradientType = GradientType.linear,
    this.gradientAngle = 135.0,
    this.gradientOffsetY = 0.0,
    this.showNoise = false,
    this.headlineText = 'Transform Your Workflow',
    this.headlineFontFamily = 'Inter',
    this.headlineFontSize = 64.0,
    this.headlineWeight = FontWeight.bold,
    this.headlineAlignment = TextAlign.center,
    this.headlineColorHex = '#FFFFFF',
    this.headlineOffsetX = 0.0,
    this.headlineOffsetY = 0.0,
    this.subheadText = 'Fast, intuitive, and designed for maximum productivity.',
    this.subheadFontFamily = 'Inter',
    this.subheadFontSize = 32.0,
    this.subheadWeight = FontWeight.w400,
    this.subheadAlignment = TextAlign.center,
    this.subheadColorHex = '#CBD5E1',
    this.subheadOffsetX = 0.0,
    this.subheadOffsetY = 0.0,
    this.badgeText = 'NEW FEATURE',
    this.badgeBgHex = '#38BDF8',
    this.badgeTextColorHex = '#0F172A',
    this.showBadge = false,
    this.imageBytes,
    this.imageName,
    this.frameCornerRadius = 24.0,
    this.frameShadowBlur = 32.0,
    this.frameShadowOpacity = 0.4,
    this.frameShadowOffsetY = 16.0,
    this.frameShadowLightAngle = 0.0,
    this.frameShadowColorHex = '#000000',
    this.frameBorderWidth = 0.0,
    this.frameBorderColorHex = '#FFFFFF',
    this.imagePosition = ImagePosition.center,
    this.imageScale = 0.85,
    this.imageOffsetX = 0.0,
    this.imageOffsetY = 0.0,
    this.cropTopStatusBar = 0.0,
  })  : targetSize = targetSize ?? TargetSize.presets[4],
        hexColors = hexColors ?? ['#0F172A', '#1E1B4B', '#4338CA'];

  int get exportWidth => targetSize.category == TargetDeviceCategory.custom
      ? customWidth
      : targetSize.width;

  int get exportHeight => targetSize.category == TargetDeviceCategory.custom
      ? customHeight
      : targetSize.height;

  List<Color> get parsedColors =>
      hexColors.map((h) => ColorUtils.parseHex(h)).toList();

  Gradient buildGradient() {
    final colors = parsedColors.length < 2
        ? [parsedColors.first, parsedColors.first]
        : parsedColors;

    switch (gradientType) {
      case GradientType.radial:
        return RadialGradient(
          colors: colors,
          radius: 1.2,
          center: Alignment(0.0, gradientOffsetY),
        );
      case GradientType.sweep:
        return SweepGradient(
          colors: colors,
          center: Alignment(0.0, gradientOffsetY),
        );
      case GradientType.linear:
        final dx = 1.0 * (1.0 - (gradientAngle / 180.0));
        final dy = 1.0;

        return LinearGradient(
          begin: Alignment(-dx, -dy + gradientOffsetY),
          end: Alignment(dx, dy + gradientOffsetY),
          colors: colors,
        );
    }
  }

  ScreenshotConfig copyWith({
    TargetSize? targetSize,
    int? customWidth,
    int? customHeight,
    List<String>? hexColors,
    GradientType? gradientType,
    double? gradientAngle,
    double? gradientOffsetY,
    bool? showNoise,
    String? headlineText,
    String? headlineFontFamily,
    double? headlineFontSize,
    FontWeight? headlineWeight,
    TextAlign? headlineAlignment,
    String? headlineColorHex,
    double? headlineOffsetX,
    double? headlineOffsetY,
    String? subheadText,
    String? subheadFontFamily,
    double? subheadFontSize,
    FontWeight? subheadWeight,
    TextAlign? subheadAlignment,
    String? subheadColorHex,
    double? subheadOffsetX,
    double? subheadOffsetY,
    String? badgeText,
    String? badgeBgHex,
    String? badgeTextColorHex,
    bool? showBadge,
    Uint8List? imageBytes,
    String? imageName,
    double? frameCornerRadius,
    double? frameShadowBlur,
    double? frameShadowOpacity,
    double? frameShadowOffsetY,
    double? frameShadowLightAngle,
    String? frameShadowColorHex,
    double? frameBorderWidth,
    String? frameBorderColorHex,
    ImagePosition? imagePosition,
    double? imageScale,
    double? imageOffsetX,
    double? imageOffsetY,
    double? cropTopStatusBar,
  }) {
    return ScreenshotConfig(
      targetSize: targetSize ?? this.targetSize,
      customWidth: customWidth ?? this.customWidth,
      customHeight: customHeight ?? this.customHeight,
      hexColors: hexColors ?? List.from(this.hexColors),
      gradientType: gradientType ?? this.gradientType,
      gradientAngle: gradientAngle ?? this.gradientAngle,
      gradientOffsetY: gradientOffsetY ?? this.gradientOffsetY,
      showNoise: showNoise ?? this.showNoise,
      headlineText: headlineText ?? this.headlineText,
      headlineFontFamily: headlineFontFamily ?? this.headlineFontFamily,
      headlineFontSize: headlineFontSize ?? this.headlineFontSize,
      headlineWeight: headlineWeight ?? this.headlineWeight,
      headlineAlignment: headlineAlignment ?? this.headlineAlignment,
      headlineColorHex: headlineColorHex ?? this.headlineColorHex,
      headlineOffsetX: headlineOffsetX ?? this.headlineOffsetX,
      headlineOffsetY: headlineOffsetY ?? this.headlineOffsetY,
      subheadText: subheadText ?? this.subheadText,
      subheadFontFamily: subheadFontFamily ?? this.subheadFontFamily,
      subheadFontSize: subheadFontSize ?? this.subheadFontSize,
      subheadWeight: subheadWeight ?? this.subheadWeight,
      subheadAlignment: subheadAlignment ?? this.subheadAlignment,
      subheadColorHex: subheadColorHex ?? this.subheadColorHex,
      subheadOffsetX: subheadOffsetX ?? this.subheadOffsetX,
      subheadOffsetY: subheadOffsetY ?? this.subheadOffsetY,
      badgeText: badgeText ?? this.badgeText,
      badgeBgHex: badgeBgHex ?? this.badgeBgHex,
      badgeTextColorHex: badgeTextColorHex ?? this.badgeTextColorHex,
      showBadge: showBadge ?? this.showBadge,
      imageBytes: imageBytes ?? this.imageBytes,
      imageName: imageName ?? this.imageName,
      frameCornerRadius: frameCornerRadius ?? this.frameCornerRadius,
      frameShadowBlur: frameShadowBlur ?? this.frameShadowBlur,
      frameShadowOpacity: frameShadowOpacity ?? this.frameShadowOpacity,
      frameShadowOffsetY: frameShadowOffsetY ?? this.frameShadowOffsetY,
      frameShadowLightAngle: frameShadowLightAngle ?? this.frameShadowLightAngle,
      frameShadowColorHex: frameShadowColorHex ?? this.frameShadowColorHex,
      frameBorderWidth: frameBorderWidth ?? this.frameBorderWidth,
      frameBorderColorHex: frameBorderColorHex ?? this.frameBorderColorHex,
      imagePosition: imagePosition ?? this.imagePosition,
      imageScale: imageScale ?? this.imageScale,
      imageOffsetX: imageOffsetX ?? this.imageOffsetX,
      imageOffsetY: imageOffsetY ?? this.imageOffsetY,
      cropTopStatusBar: cropTopStatusBar ?? this.cropTopStatusBar,
    );
  }
}
