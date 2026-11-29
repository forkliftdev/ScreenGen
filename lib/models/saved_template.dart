import 'dart:convert';

class SavedTemplate {
  final String id;
  final String name;
  final DateTime createdAt;

  // Background & Gradient
  final List<String> hexColors;
  final String gradientType;
  final double gradientAngle;
  final double gradientOffsetY;

  // Headline Typography
  final String headlineFontFamily;
  final double headlineFontSize;
  final String headlineColorHex;
  final int headlineAlignmentIndex;
  final double headlineOffsetX;
  final double headlineOffsetY;

  // Subhead Typography
  final String subheadFontFamily;
  final double subheadFontSize;
  final String subheadColorHex;
  final int subheadAlignmentIndex;
  final double subheadOffsetX;
  final double subheadOffsetY;

  // Badge
  final bool showBadge;
  final String badgeText;
  final String badgeBgHex;
  final String badgeTextColorHex;

  // Frame & Styling
  final double frameCornerRadius;
  final double frameShadowBlur;
  final double frameShadowOpacity;
  final double frameShadowOffsetY;
  final double frameShadowLightAngle;
  final String frameShadowColorHex;
  final double frameBorderWidth;
  final String frameBorderColorHex;
  final double imageScale;
  final double imageOffsetX;
  final double imageOffsetY;
  final double cropTopStatusBar;

  const SavedTemplate({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.hexColors,
    required this.gradientType,
    required this.gradientAngle,
    this.gradientOffsetY = 0.0,
    required this.headlineFontFamily,
    required this.headlineFontSize,
    required this.headlineColorHex,
    required this.headlineAlignmentIndex,
    required this.headlineOffsetX,
    required this.headlineOffsetY,
    required this.subheadFontFamily,
    required this.subheadFontSize,
    required this.subheadColorHex,
    required this.subheadAlignmentIndex,
    required this.subheadOffsetX,
    required this.subheadOffsetY,
    required this.showBadge,
    required this.badgeText,
    required this.badgeBgHex,
    required this.badgeTextColorHex,
    required this.frameCornerRadius,
    required this.frameShadowBlur,
    required this.frameShadowOpacity,
    required this.frameShadowOffsetY,
    this.frameShadowLightAngle = 0.0,
    required this.frameShadowColorHex,
    required this.frameBorderWidth,
    required this.frameBorderColorHex,
    required this.imageScale,
    required this.imageOffsetX,
    required this.imageOffsetY,
    required this.cropTopStatusBar,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt.toIso8601String(),
      'hexColors': hexColors,
      'gradientType': gradientType,
      'gradientAngle': gradientAngle,
      'gradientOffsetY': gradientOffsetY,
      'headlineFontFamily': headlineFontFamily,
      'headlineFontSize': headlineFontSize,
      'headlineColorHex': headlineColorHex,
      'headlineAlignmentIndex': headlineAlignmentIndex,
      'headlineOffsetX': headlineOffsetX,
      'headlineOffsetY': headlineOffsetY,
      'subheadFontFamily': subheadFontFamily,
      'subheadFontSize': subheadFontSize,
      'subheadColorHex': subheadColorHex,
      'subheadAlignmentIndex': subheadAlignmentIndex,
      'subheadOffsetX': subheadOffsetX,
      'subheadOffsetY': subheadOffsetY,
      'showBadge': showBadge,
      'badgeText': badgeText,
      'badgeBgHex': badgeBgHex,
      'badgeTextColorHex': badgeTextColorHex,
      'frameCornerRadius': frameCornerRadius,
      'frameShadowBlur': frameShadowBlur,
      'frameShadowOpacity': frameShadowOpacity,
      'frameShadowOffsetY': frameShadowOffsetY,
      'frameShadowLightAngle': frameShadowLightAngle,
      'frameShadowColorHex': frameShadowColorHex,
      'frameBorderWidth': frameBorderWidth,
      'frameBorderColorHex': frameBorderColorHex,
      'imageScale': imageScale,
      'imageOffsetX': imageOffsetX,
      'imageOffsetY': imageOffsetY,
      'cropTopStatusBar': cropTopStatusBar,
    };
  }

  factory SavedTemplate.fromMap(Map<String, dynamic> map) {
    return SavedTemplate(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Untitled Template',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt']) ?? DateTime.now()
          : DateTime.now(),
      hexColors: List<String>.from(map['hexColors'] ?? ['#0D0F14', '#007ACC']),
      gradientType: map['gradientType'] ?? 'linear',
      gradientAngle: (map['gradientAngle'] as num?)?.toDouble() ?? 135.0,
      gradientOffsetY: (map['gradientOffsetY'] as num?)?.toDouble() ?? 0.0,
      headlineFontFamily: map['headlineFontFamily'] ?? 'PT Serif',
      headlineFontSize: (map['headlineFontSize'] as num?)?.toDouble() ?? 64.0,
      headlineColorHex: map['headlineColorHex'] ?? '#FFFFFF',
      headlineAlignmentIndex: (map['headlineAlignmentIndex'] as int?) ?? 1,
      headlineOffsetX: (map['headlineOffsetX'] as num?)?.toDouble() ?? 0.0,
      headlineOffsetY: (map['headlineOffsetY'] as num?)?.toDouble() ?? 0.0,
      subheadFontFamily: map['subheadFontFamily'] ?? 'Lora',
      subheadFontSize: (map['subheadFontSize'] as num?)?.toDouble() ?? 32.0,
      subheadColorHex: map['subheadColorHex'] ?? '#CBD5E1',
      subheadAlignmentIndex: (map['subheadAlignmentIndex'] as int?) ?? 1,
      subheadOffsetX: (map['subheadOffsetX'] as num?)?.toDouble() ?? 0.0,
      subheadOffsetY: (map['subheadOffsetY'] as num?)?.toDouble() ?? 0.0,
      showBadge: map['showBadge'] ?? false,
      badgeText: map['badgeText'] ?? 'NEW',
      badgeBgHex: map['badgeBgHex'] ?? '#38BDF8',
      badgeTextColorHex: map['badgeTextColorHex'] ?? '#0F172A',
      frameCornerRadius: (map['frameCornerRadius'] as num?)?.toDouble() ?? 24.0,
      frameShadowBlur: (map['frameShadowBlur'] as num?)?.toDouble() ?? 32.0,
      frameShadowOpacity: (map['frameShadowOpacity'] as num?)?.toDouble() ?? 0.4,
      frameShadowOffsetY: (map['frameShadowOffsetY'] as num?)?.toDouble() ?? 16.0,
      frameShadowLightAngle: (map['frameShadowLightAngle'] as num?)?.toDouble() ?? 0.0,
      frameShadowColorHex: map['frameShadowColorHex'] ?? '#000000',
      frameBorderWidth: (map['frameBorderWidth'] as num?)?.toDouble() ?? 0.0,
      frameBorderColorHex: map['frameBorderColorHex'] ?? '#FFFFFF',
      imageScale: (map['imageScale'] as num?)?.toDouble() ?? 0.85,
      imageOffsetX: (map['imageOffsetX'] as num?)?.toDouble() ?? 0.0,
      imageOffsetY: (map['imageOffsetY'] as num?)?.toDouble() ?? 0.0,
      cropTopStatusBar: (map['cropTopStatusBar'] as num?)?.toDouble() ?? 0.0,
    );
  }

  String toJson() => json.encode(toMap());

  factory SavedTemplate.fromJson(String source) =>
      SavedTemplate.fromMap(json.decode(source));

  static final List<SavedTemplate> builtInTemplates = [
    SavedTemplate(
      id: 'builtin_1',
      name: 'App Store Classic Times/Serif',
      createdAt: DateTime(2026, 1, 1),
      hexColors: ['#0D0F14', '#007ACC', '#FFC72C', '#FFA500'],
      gradientType: 'linear',
      gradientAngle: 135.0,
      headlineFontFamily: 'PT Serif',
      headlineFontSize: 68.0,
      headlineColorHex: '#FFFFFF',
      headlineAlignmentIndex: 1,
      headlineOffsetX: 0.0,
      headlineOffsetY: 0.0,
      subheadFontFamily: 'Lora',
      subheadFontSize: 32.0,
      subheadColorHex: '#CBD5E1',
      subheadAlignmentIndex: 1,
      subheadOffsetX: 0.0,
      subheadOffsetY: 0.0,
      showBadge: false,
      badgeText: 'FEATURED',
      badgeBgHex: '#FFC72C',
      badgeTextColorHex: '#0F172A',
      frameCornerRadius: 28.0,
      frameShadowBlur: 40.0,
      frameShadowOpacity: 0.45,
      frameShadowOffsetY: 20.0,
      frameShadowColorHex: '#000000',
      frameBorderWidth: 0.0,
      frameBorderColorHex: '#FFFFFF',
      imageScale: 0.85,
      imageOffsetX: 0.0,
      imageOffsetY: 0.0,
      cropTopStatusBar: 44.0,
    ),
    SavedTemplate(
      id: 'builtin_2',
      name: 'Clean Minimal Slate (Sans)',
      createdAt: DateTime(2026, 1, 1),
      hexColors: ['#09090B', '#18181B', '#27272A'],
      gradientType: 'linear',
      gradientAngle: 180.0,
      headlineFontFamily: 'Inter',
      headlineFontSize: 64.0,
      headlineColorHex: '#FFFFFF',
      headlineAlignmentIndex: 1,
      headlineOffsetX: 0.0,
      headlineOffsetY: 0.0,
      subheadFontFamily: 'Inter',
      subheadFontSize: 28.0,
      subheadColorHex: '#94A3B8',
      subheadAlignmentIndex: 1,
      subheadOffsetX: 0.0,
      subheadOffsetY: 0.0,
      showBadge: false,
      badgeText: 'MINIMAL',
      badgeBgHex: '#38BDF8',
      badgeTextColorHex: '#0F172A',
      frameCornerRadius: 24.0,
      frameShadowBlur: 24.0,
      frameShadowOpacity: 0.35,
      frameShadowOffsetY: 12.0,
      frameShadowColorHex: '#000000',
      frameBorderWidth: 1.0,
      frameBorderColorHex: '#3F3F46',
      imageScale: 0.85,
      imageOffsetX: 0.0,
      imageOffsetY: 0.0,
      cropTopStatusBar: 0.0,
    ),
    SavedTemplate(
      id: 'builtin_3',
      name: 'Editorial Luxury (Garamond/Playfair)',
      createdAt: DateTime(2026, 1, 1),
      hexColors: ['#0D0F14', '#427F3B', '#D1851E', '#895A45'],
      gradientType: 'linear',
      gradientAngle: 135.0,
      headlineFontFamily: 'Playfair Display',
      headlineFontSize: 72.0,
      headlineColorHex: '#FFFBEB',
      headlineAlignmentIndex: 1,
      headlineOffsetX: 0.0,
      headlineOffsetY: 0.0,
      subheadFontFamily: 'EB Garamond',
      subheadFontSize: 34.0,
      subheadColorHex: '#FEF3C7',
      subheadAlignmentIndex: 1,
      subheadOffsetX: 0.0,
      subheadOffsetY: 0.0,
      showBadge: true,
      badgeText: 'EDITOR CHOICE',
      badgeBgHex: '#D1851E',
      badgeTextColorHex: '#FFFBEB',
      frameCornerRadius: 20.0,
      frameShadowBlur: 36.0,
      frameShadowOpacity: 0.5,
      frameShadowOffsetY: 18.0,
      frameShadowColorHex: '#000000',
      frameBorderWidth: 2.0,
      frameBorderColorHex: '#D1851E',
      imageScale: 0.82,
      imageOffsetX: 0.0,
      imageOffsetY: 0.0,
      cropTopStatusBar: 54.0,
    ),
  ];
}
