import 'package:flutter/material.dart';
import '../../models/screenshot_config.dart';

class TextControls extends StatelessWidget {
  final ScreenshotConfig config;
  final ValueChanged<ScreenshotConfig> onConfigChanged;

  const TextControls({
    super.key,
    required this.config,
    required this.onConfigChanged,
  });

  static const List<String> fontOptions = [
    'Inter',
    'Outfit',
    'Roboto',
    'Poppins',
    'Playfair Display',
    'Space Grotesk',
    'Montserrat',
    'Cinzel',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TYPOGRAPHY & OVERLAYS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white60,
          ),
        ),
        const SizedBox(height: 16),

        // Headline Section
        const Text(
          'Headline',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: config.headlineText,
          decoration: InputDecoration(
            hintText: 'Enter main headline...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: (text) => onConfigChanged(config.copyWith(headlineText: text)),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: fontOptions.contains(config.headlineFontFamily)
                    ? config.headlineFontFamily
                    : 'Inter',
                decoration: InputDecoration(
                  labelText: 'Font Family',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: fontOptions
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    onConfigChanged(config.copyWith(headlineFontFamily: val));
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                initialValue: config.headlineColorHex,
                decoration: InputDecoration(
                  labelText: 'Hex Color',
                  prefixText: '# ',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onChanged: (val) {
                  String clean = val.trim();
                  if (!clean.startsWith('#')) clean = '#$clean';
                  onConfigChanged(config.copyWith(headlineColorHex: clean));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Size', style: TextStyle(color: Colors.white70)),
            Text('${config.headlineFontSize.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.headlineFontSize,
          min: 24.0,
          max: 120.0,
          divisions: 96,
          onChanged: (val) => onConfigChanged(config.copyWith(headlineFontSize: val)),
        ),

        const SizedBox(height: 20),

        // Subhead Section
        const Text(
          'Subhead',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: config.subheadText,
          decoration: InputDecoration(
            hintText: 'Enter subhead description...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: (text) => onConfigChanged(config.copyWith(subheadText: text)),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: fontOptions.contains(config.subheadFontFamily)
                    ? config.subheadFontFamily
                    : 'Inter',
                decoration: InputDecoration(
                  labelText: 'Font Family',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: fontOptions
                    .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    onConfigChanged(config.copyWith(subheadFontFamily: val));
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                initialValue: config.subheadColorHex,
                decoration: InputDecoration(
                  labelText: 'Hex Color',
                  prefixText: '# ',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onChanged: (val) {
                  String clean = val.trim();
                  if (!clean.startsWith('#')) clean = '#$clean';
                  onConfigChanged(config.copyWith(subheadColorHex: clean));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Subhead Size', style: TextStyle(color: Colors.white70)),
            Text('${config.subheadFontSize.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.subheadFontSize,
          min: 16.0,
          max: 60.0,
          divisions: 44,
          onChanged: (val) => onConfigChanged(config.copyWith(subheadFontSize: val)),
        ),

        const SizedBox(height: 20),

        // Text Alignment Segmented Buttons
        const Text(
          'Text Alignment',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),
        SegmentedButton<TextAlign>(
          segments: const [
            ButtonSegment(value: TextAlign.left, icon: Icon(Icons.format_align_left)),
            ButtonSegment(value: TextAlign.center, icon: Icon(Icons.format_align_center)),
            ButtonSegment(value: TextAlign.right, icon: Icon(Icons.format_align_right)),
          ],
          selected: {config.headlineAlignment},
          onSelectionChanged: (set) {
            onConfigChanged(
              config.copyWith(
                headlineAlignment: set.first,
                subheadAlignment: set.first,
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Badge Switch & Field
        SwitchListTile(
          title: const Text('Show Top Badge / Tag', style: TextStyle(fontWeight: FontWeight.w600)),
          value: config.showBadge,
          onChanged: (val) => onConfigChanged(config.copyWith(showBadge: val)),
          contentPadding: EdgeInsets.zero,
        ),
        if (config.showBadge) ...[
          const SizedBox(height: 8),
          TextFormField(
            initialValue: config.badgeText,
            decoration: InputDecoration(
              labelText: 'Badge Text',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onChanged: (text) => onConfigChanged(config.copyWith(badgeText: text)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: config.badgeBgHex,
                  decoration: InputDecoration(
                    labelText: 'Badge BG Hex',
                    prefixText: '# ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onChanged: (val) {
                    String clean = val.trim();
                    if (!clean.startsWith('#')) clean = '#$clean';
                    onConfigChanged(config.copyWith(badgeBgHex: clean));
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: config.badgeTextColorHex,
                  decoration: InputDecoration(
                    labelText: 'Badge Text Hex',
                    prefixText: '# ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onChanged: (val) {
                    String clean = val.trim();
                    if (!clean.startsWith('#')) clean = '#$clean';
                    onConfigChanged(config.copyWith(badgeTextColorHex: clean));
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
