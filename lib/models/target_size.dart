enum TargetDeviceCategory { iPhone, android }

class TargetSize {
  final String id;
  final String name;
  final String shortLabel;
  final int width;
  final int height;
  final double logicalWidth;
  final double logicalHeight;
  final double pixelRatio;
  final TargetDeviceCategory category;
  final String description;

  const TargetSize({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.width,
    required this.height,
    required this.logicalWidth,
    required this.logicalHeight,
    required this.pixelRatio,
    required this.category,
    required this.description,
  });

  String get folderName => id;
  double get aspectRatio => width / height;
  bool get isLandscape => width > height;

  /// Sole required 2026 Apple App Store Connect iPhone target (6.3" Dynamic Island).
  /// 402 × 874 logical @ 3.0x = exact 1206 × 2622 physical pixels.
  static const TargetSize apple = TargetSize(
    id: 'apple_1206x2622',
    name: 'App Store (1206 × 2622)',
    shortLabel: 'Apple 6.3"',
    width: 1206,
    height: 2622,
    logicalWidth: 402.0,
    logicalHeight: 874.0,
    pixelRatio: 3.0,
    category: TargetDeviceCategory.iPhone,
    description: 'iPhone 6.3" Dynamic Island (App Store Connect)',
  );

  /// Google Play 9:16 portrait target (Phone, Play Games featuring, Tablet portrait).
  /// 360 × 640 logical @ 4.0x = exact 1440 × 2560 physical pixels.
  static const TargetSize googlePlay = TargetSize(
    id: 'play_1440x2560',
    name: 'Google Play (1440 × 2560)',
    shortLabel: 'Play 9:16',
    width: 1440,
    height: 2560,
    logicalWidth: 360.0,
    logicalHeight: 640.0,
    pixelRatio: 4.0,
    category: TargetDeviceCategory.android,
    description: 'Google Play 9:16 Portrait (Phone / Games / Tablet)',
  );

  /// All supported preview & export targets.
  static const List<TargetSize> presets = [
    apple,
    googlePlay,
  ];

  /// Store targets exported simultaneously in a dual-store export run.
  static const List<TargetSize> exportTargets = [
    apple,
    googlePlay,
  ];
}
