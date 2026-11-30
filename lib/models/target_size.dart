enum TargetDeviceCategory { iPhone, iPad, android }

enum TargetFormFactor { phone, tablet }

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
  final TargetFormFactor formFactor;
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
    required this.formFactor,
    required this.description,
  });

  String get folderName => id;
  double get aspectRatio => width / height;
  bool get isLandscape => width > height;
  bool get isTablet => formFactor == TargetFormFactor.tablet;

  /// Sole required 2026 Apple App Store Connect iPhone target (6.3" Dynamic Island).
  /// 402 × 874 logical @ 3.0x = exact 1206 × 2622 physical pixels.
  static const TargetSize apple = TargetSize(
    id: 'apple_1206x2622',
    name: 'Apple Phone (1206 × 2622)',
    shortLabel: 'iPhone',
    width: 1206,
    height: 2622,
    logicalWidth: 402.0,
    logicalHeight: 874.0,
    pixelRatio: 3.0,
    category: TargetDeviceCategory.iPhone,
    formFactor: TargetFormFactor.phone,
    description: 'iPhone 6.3" Dynamic Island (App Store Connect)',
  );

  /// Google Play 9:16 phone portrait target.
  /// 360 × 640 logical @ 4.0x = exact 1440 × 2560 physical pixels.
  static const TargetSize googlePlay = TargetSize(
    id: 'play_1440x2560',
    name: 'Android Phone (1440 × 2560)',
    shortLabel: 'Android',
    width: 1440,
    height: 2560,
    logicalWidth: 360.0,
    logicalHeight: 640.0,
    pixelRatio: 4.0,
    category: TargetDeviceCategory.android,
    formFactor: TargetFormFactor.phone,
    description: 'Google Play 9:16 Phone Portrait',
  );

  /// Apple App Store Connect iPad 13" Portrait target.
  /// 516 × 688 logical @ 4.0x = exact 2064 × 2752 physical pixels.
  static const TargetSize appleIpad = TargetSize(
    id: 'apple_ipad_2064x2752',
    name: 'Apple iPad (2064 × 2752)',
    shortLabel: 'iPad',
    width: 2064,
    height: 2752,
    logicalWidth: 516.0,
    logicalHeight: 688.0,
    pixelRatio: 4.0,
    category: TargetDeviceCategory.iPad,
    formFactor: TargetFormFactor.tablet,
    description: 'iPad 13" Air & Pro Portrait (App Store Connect)',
  );

  /// Google Play 10" Tablet Portrait target (10:16, >=1080p).
  /// 400 × 640 logical @ 4.0x = exact 1600 × 2560 physical pixels.
  static const TargetSize googlePlayTablet = TargetSize(
    id: 'play_tablet_1600x2560',
    name: 'Android Tablet (1600 × 2560)',
    shortLabel: 'Tablet',
    width: 1600,
    height: 2560,
    logicalWidth: 400.0,
    logicalHeight: 640.0,
    pixelRatio: 4.0,
    category: TargetDeviceCategory.android,
    formFactor: TargetFormFactor.tablet,
    description: 'Google Play 10" Tablet Portrait (10:16)',
  );

  /// Only 4 supported targets: Apple Phone, Android Phone, Apple iPad, Android Tablet.
  static const List<TargetSize> presets = [
    apple,
    googlePlay,
    appleIpad,
    googlePlayTablet,
  ];

  static const List<TargetSize> phoneTargets = [
    apple,
    googlePlay,
  ];

  static const List<TargetSize> tabletTargets = [
    appleIpad,
    googlePlayTablet,
  ];

  /// Default phone dual-store targets.
  static const List<TargetSize> exportTargets = phoneTargets;

  static List<TargetSize> targetsForFormFactor(TargetFormFactor formFactor) {
    return formFactor == TargetFormFactor.tablet ? tabletTargets : phoneTargets;
  }
}
