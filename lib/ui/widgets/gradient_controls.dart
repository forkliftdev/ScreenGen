import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../models/screenshot_config.dart';
import '../../utils/color_utils.dart';

class GradientControls extends StatelessWidget {
  final ScreenshotConfig config;
  final ValueChanged<ScreenshotConfig> onConfigChanged;

  const GradientControls({
    super.key,
    required this.config,
    required this.onConfigChanged,
  });

  void _showColorPicker(BuildContext context, int index) {
    Color currentColor = ColorUtils.parseHex(config.hexColors[index]);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Hex Color #${index + 1}'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: currentColor,
            onColorChanged: (color) {
              currentColor = color;
            },
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newHex = ColorUtils.toHex(currentColor);
              final updatedList = List<String>.from(config.hexColors);
              updatedList[index] = newHex;
              onConfigChanged(config.copyWith(hexColors: updatedList));
              Navigator.of(context).pop();
            },
            child: const Text('Apply Color'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'HEX GRADIENT GENERATOR',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white60,
          ),
        ),
        const SizedBox(height: 12),

        // Quick Preset Palettes
        const Text(
          'Preset Palettes',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ColorUtils.presetPalettes.map((preset) {
            final name = preset['name'] as String;
            final colors = (preset['colors'] as List).cast<String>();
            final angle = (preset['angle'] as double);

            return ActionChip(
              avatar: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: colors.map((h) => ColorUtils.parseHex(h)).toList(),
                  ),
                ),
              ),
              label: Text(name),
              onPressed: () {
                onConfigChanged(
                  config.copyWith(
                    hexColors: colors,
                    gradientAngle: angle,
                    gradientType: GradientType.linear,
                  ),
                );
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 20),

        // Dynamic Hex Inputs
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Custom Hex Colors',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, size: 20),
              tooltip: 'Add Stop Color',
              onPressed: config.hexColors.length < 5
                  ? () {
                      final updated = List<String>.from(config.hexColors)..add('#38BDF8');
                      onConfigChanged(config.copyWith(hexColors: updated));
                    }
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 8),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: config.hexColors.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final hex = config.hexColors[index];
            final color = ColorUtils.parseHex(hex);

            return Row(
              children: [
                GestureDetector(
                  onTap: () => _showColorPicker(context, index),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: hex,
                    key: ValueKey('hex_${index}_$hex'),
                    decoration: InputDecoration(
                      isDense: true,
                      prefixText: '# ',
                      prefixStyle: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (val) {
                      String clean = val.trim();
                      if (!clean.startsWith('#')) clean = '#$clean';
                      if (clean.length == 7 || clean.length == 4) {
                        final updated = List<String>.from(config.hexColors);
                        updated[index] = clean;
                        onConfigChanged(config.copyWith(hexColors: updated));
                      }
                    },
                  ),
                ),
                if (config.hexColors.length > 2) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 20),
                    tooltip: 'Remove Color',
                    onPressed: () {
                      final updated = List<String>.from(config.hexColors)..removeAt(index);
                      onConfigChanged(config.copyWith(hexColors: updated));
                    },
                  ),
                ],
              ],
            );
          },
        ),

        const SizedBox(height: 20),

        // Gradient Type & Angle
        const Text(
          'Gradient Style',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),
        SegmentedButton<GradientType>(
          segments: const [
            ButtonSegment(value: GradientType.linear, label: Text('Linear')),
            ButtonSegment(value: GradientType.radial, label: Text('Radial')),
            ButtonSegment(value: GradientType.sweep, label: Text('Sweep')),
          ],
          selected: {config.gradientType},
          onSelectionChanged: (set) {
            onConfigChanged(config.copyWith(gradientType: set.first));
          },
        ),

        if (config.gradientType == GradientType.linear) ...[
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Angle', style: TextStyle(color: Colors.white70)),
              Text('${config.gradientAngle.round()}°', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: config.gradientAngle,
            min: 0.0,
            max: 360.0,
            divisions: 72,
            label: '${config.gradientAngle.round()}°',
            onChanged: (val) {
              onConfigChanged(config.copyWith(gradientAngle: val));
            },
          ),
        ],
      ],
    );
  }
}
