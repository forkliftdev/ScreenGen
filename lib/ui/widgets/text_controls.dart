import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/screenshot_config.dart';

class TextControls extends StatelessWidget {
  final ScreenshotConfig config;
  final ValueChanged<ScreenshotConfig> onConfigChanged;

  const TextControls({
    super.key,
    required this.config,
    required this.onConfigChanged,
  });

  static const List<Map<String, String>> fontList = [
    // Serif Fonts (Times-like, Garamond, Editorial)
    {'family': 'PT Serif', 'label': 'PT Serif (Times-like)', 'type': 'Serif'},
    {'family': 'Lora', 'label': 'Lora (Editorial Serif)', 'type': 'Serif'},
    {'family': 'Merriweather', 'label': 'Merriweather (News Serif)', 'type': 'Serif'},
    {'family': 'EB Garamond', 'label': 'EB Garamond (Classic Serif)', 'type': 'Serif'},
    {'family': 'Baskervville', 'label': 'Baskervville (Baskerville)', 'type': 'Serif'},
    {'family': 'Cormorant Garamond', 'label': 'Cormorant Garamond (Display)', 'type': 'Serif'},
    {'family': 'Playfair Display', 'label': 'Playfair Display (High-Contrast)', 'type': 'Serif'},
    {'family': 'Cinzel', 'label': 'Cinzel (Roman Serif)', 'type': 'Serif'},

    // Sans-Serif Fonts (Modern, Tech, Rounded)
    {'family': 'Inter', 'label': 'Inter (Clean Sans)', 'type': 'Sans'},
    {'family': 'Outfit', 'label': 'Outfit (Geometric Sans)', 'type': 'Sans'},
    {'family': 'Roboto', 'label': 'Roboto (Standard Sans)', 'type': 'Sans'},
    {'family': 'Poppins', 'label': 'Poppins (Geometric Rounded)', 'type': 'Sans'},
    {'family': 'Space Grotesk', 'label': 'Space Grotesk (Tech Sans)', 'type': 'Sans'},
    {'family': 'Montserrat', 'label': 'Montserrat (Bold Sans)', 'type': 'Sans'},
  ];

  void _applyFont(String fontName) {
    try {
      // Pre-fetch GoogleFont into cache
      GoogleFonts.getFont(fontName);
    } catch (_) {}
  }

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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Headline',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            TextButton.icon(
              onPressed: () => onConfigChanged(
                config.copyWith(
                  headlineOffsetX: 0.0,
                  headlineOffsetY: 0.0,
                ),
              ),
              icon: const Icon(Icons.center_focus_strong, size: 14),
              label: const Text('Reset Position', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: config.headlineText,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: 'Enter main headline (Press Return for new line)...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: (text) => onConfigChanged(config.copyWith(headlineText: text)),
        ),
        const SizedBox(height: 12),

        // Headline Font Dropdown & Apply Button
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: fontList.any((f) => f['family'] == config.headlineFontFamily)
                    ? config.headlineFontFamily
                    : 'Inter',
                decoration: InputDecoration(
                  labelText: 'Font Family',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: fontList.map((f) {
                  final family = f['family']!;
                  final label = f['label']!;
                  final isSerif = f['type'] == 'Serif';

                  return DropdownMenuItem(
                    value: family,
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: isSerif ? FontWeight.bold : FontWeight.normal,
                        color: isSerif ? Colors.blueAccent : Colors.white,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    _applyFont(val);
                    onConfigChanged(config.copyWith(headlineFontFamily: val));
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                backgroundColor: const Color(0xFF1E293B),
                foregroundColor: Colors.blueAccent,
                side: const BorderSide(color: Colors.blueAccent),
              ),
              onPressed: () {
                _applyFont(config.headlineFontFamily);
                onConfigChanged(config.copyWith(headlineFontFamily: config.headlineFontFamily));
              },
              child: const Text('Apply Font', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: config.headlineColorHex,
                decoration: InputDecoration(
                  labelText: 'Headline Hex Color',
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
          value: config.headlineFontSize.clamp(24.0, 120.0),
          min: 24.0,
          max: 120.0,
          divisions: 96,
          onChanged: (val) => onConfigChanged(config.copyWith(headlineFontSize: val)),
        ),

        // Headline Position Sliders
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Headline Position (X)', style: TextStyle(color: Colors.white70, fontSize: 12)),
            Text('${config.headlineOffsetX.round()} px', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        Slider(
          value: config.headlineOffsetX.clamp(-1000.0, 1000.0),
          min: -1000.0,
          max: 1000.0,
          divisions: 400,
          onChanged: (val) => onConfigChanged(config.copyWith(headlineOffsetX: val)),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Headline Position (Y)', style: TextStyle(color: Colors.white70, fontSize: 12)),
            Text('${config.headlineOffsetY.round()} px', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        Slider(
          value: config.headlineOffsetY.clamp(-1000.0, 1000.0),
          min: -1000.0,
          max: 1000.0,
          divisions: 400,
          onChanged: (val) => onConfigChanged(config.copyWith(headlineOffsetY: val)),
        ),

        const SizedBox(height: 24),

        // Subhead Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Subhead',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            TextButton.icon(
              onPressed: () => onConfigChanged(
                config.copyWith(
                  subheadOffsetX: 0.0,
                  subheadOffsetY: 0.0,
                ),
              ),
              icon: const Icon(Icons.center_focus_strong, size: 14),
              label: const Text('Reset Position', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: config.subheadText,
          maxLines: null,
          minLines: 1,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: 'Enter subhead description (Press Return for new line)...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onChanged: (text) => onConfigChanged(config.copyWith(subheadText: text)),
        ),
        const SizedBox(height: 12),

        // Subhead Font Dropdown & Apply Button
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: fontList.any((f) => f['family'] == config.subheadFontFamily)
                    ? config.subheadFontFamily
                    : 'Inter',
                decoration: InputDecoration(
                  labelText: 'Font Family',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                items: fontList.map((f) {
                  final family = f['family']!;
                  final label = f['label']!;
                  final isSerif = f['type'] == 'Serif';

                  return DropdownMenuItem(
                    value: family,
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: TextStyle(
                        fontWeight: isSerif ? FontWeight.bold : FontWeight.normal,
                        color: isSerif ? Colors.blueAccent : Colors.white,
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    _applyFont(val);
                    onConfigChanged(config.copyWith(subheadFontFamily: val));
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                backgroundColor: const Color(0xFF1E293B),
                foregroundColor: Colors.blueAccent,
                side: const BorderSide(color: Colors.blueAccent),
              ),
              onPressed: () {
                _applyFont(config.subheadFontFamily);
                onConfigChanged(config.copyWith(subheadFontFamily: config.subheadFontFamily));
              },
              child: const Text('Apply Font', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: config.subheadColorHex,
                decoration: InputDecoration(
                  labelText: 'Subhead Hex Color',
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
          value: config.subheadFontSize.clamp(16.0, 60.0),
          min: 16.0,
          max: 60.0,
          divisions: 44,
          onChanged: (val) => onConfigChanged(config.copyWith(subheadFontSize: val)),
        ),

        // Subhead Position Sliders
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Subhead Position (X)', style: TextStyle(color: Colors.white70, fontSize: 12)),
            Text('${config.subheadOffsetX.round()} px', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        Slider(
          value: config.subheadOffsetX.clamp(-1000.0, 1000.0),
          min: -1000.0,
          max: 1000.0,
          divisions: 400,
          onChanged: (val) => onConfigChanged(config.copyWith(subheadOffsetX: val)),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Subhead Position (Y)', style: TextStyle(color: Colors.white70, fontSize: 12)),
            Text('${config.subheadOffsetY.round()} px', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        Slider(
          value: config.subheadOffsetY.clamp(-1000.0, 1000.0),
          min: -1000.0,
          max: 1000.0,
          divisions: 400,
          onChanged: (val) => onConfigChanged(config.copyWith(subheadOffsetY: val)),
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
