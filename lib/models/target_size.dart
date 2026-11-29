enum TargetDeviceCategory { iPhone, iPad, android, custom }

class TargetSize {
  final String name;
  final int width;
  final int height;
  final TargetDeviceCategory category;
  final String description;

  const TargetSize({
    required this.name,
    required this.width,
    required this.height,
    required this.category,
    required this.description,
  });

  double get aspectRatio => width / height;
  bool get isLandscape => width > height;

  static const List<TargetSize> presets = [
    // iPad 13" / 12.9" Displays (Apple App Store target specs)
    TargetSize(
      name: 'iPad 13" Portrait (2064 × 2752)',
      width: 2064,
      height: 2752,
      category: TargetDeviceCategory.iPad,
      description: 'iPad 12.9" / 13" Air & Pro Display',
    ),
    TargetSize(
      name: 'iPad 13" Landscape (2752 × 2064)',
      width: 2752,
      height: 2064,
      category: TargetDeviceCategory.iPad,
      description: 'iPad 12.9" / 13" Landscape',
    ),
    TargetSize(
      name: 'iPad 12.9" Portrait (2048 × 2732)',
      width: 2048,
      height: 2732,
      category: TargetDeviceCategory.iPad,
      description: 'iPad 12.9" Retina Display',
    ),
    TargetSize(
      name: 'iPad 12.9" Landscape (2732 × 2048)',
      width: 2732,
      height: 2048,
      category: TargetDeviceCategory.iPad,
      description: 'iPad 12.9" Retina Landscape',
    ),

    // iPhone 6.5" Displays
    TargetSize(
      name: 'iPhone 6.5" Portrait (1242 × 2688)',
      width: 1242,
      height: 2688,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone XS Max, 11 Pro Max',
    ),
    TargetSize(
      name: 'iPhone 6.5" Landscape (2688 × 1242)',
      width: 2688,
      height: 1242,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone 6.5" Landscape',
    ),
    TargetSize(
      name: 'iPhone 6.5" Alt (1284 × 2778)',
      width: 1284,
      height: 2778,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone 12 Pro Max, 13 Pro Max',
    ),
    TargetSize(
      name: 'iPhone 6.5" Alt Landscape (2778 × 1284)',
      width: 2778,
      height: 1284,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone 12/13 Pro Max Landscape',
    ),

    // iPhone 6.9" / 6.7" Displays
    TargetSize(
      name: 'iPhone 6.7" Portrait (1290 × 2796)',
      width: 1290,
      height: 2796,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone 14 Pro Max, 15 Pro Max',
    ),
    TargetSize(
      name: 'iPhone 6.7" Landscape (2796 × 1290)',
      width: 2796,
      height: 1290,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone 14/15 Pro Max Landscape',
    ),
    TargetSize(
      name: 'iPhone 6.9" Pro Max (1320 × 2868)',
      width: 1320,
      height: 2868,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone 16 Pro Max Target Size',
    ),
    TargetSize(
      name: 'iPhone 6.9" Landscape (2868 × 1320)',
      width: 2868,
      height: 1320,
      category: TargetDeviceCategory.iPhone,
      description: 'iPhone 16 Pro Max Landscape',
    ),

    // Android / Google Play Store Displays
    TargetSize(
      name: 'Android Phone Portrait (1080 × 1920)',
      width: 1080,
      height: 1920,
      category: TargetDeviceCategory.android,
      description: 'Google Play Store Phone (9:16)',
    ),
  ];
}
