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
        backgroundColor: const Color(0xFF0F172A),
        title: Text('Select Color #${index + 1}', style: const TextStyle(color: Colors.white)),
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
            child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            onPressed: () {
              final newHex = ColorUtils.toHex(currentColor);
              final updatedList = List<String>.from(config.hexColors);
              updatedList[index] = newHex;
              onConfigChanged(config.copyWith(hexColors: updatedList));
              Navigator.of(context).pop();
            },
            child: const Text('Apply Color', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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

        // Dynamic Hex Inputs Header with Reorder Hint
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Custom Hex Colors',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                ),
                Text(
                  'Drag ☰ handle to reorder stops',
                  style: TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline, size: 20, color: Colors.blueAccent),
              tooltip: 'Add Stop Color',
              onPressed: config.hexColors.length < 6
                  ? () {
                      final updated = List<String>.from(config.hexColors)..add('#38BDF8');
                      onConfigChanged(config.copyWith(hexColors: updated));
                    }
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Drag and Drop Reorderable List of Hex Colors
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: config.hexColors.length,
          onReorderItem: (oldIndex, newIndex) {
            final updatedList = List<String>.from(config.hexColors);
            final item = updatedList.removeAt(oldIndex);
            updatedList.insert(newIndex, item);
            onConfigChanged(config.copyWith(hexColors: updatedList));
          },
          itemBuilder: (context, index) {
            final hex = config.hexColors[index];
            final color = ColorUtils.parseHex(hex);

            return Container(
              key: ValueKey('hex_item_${index}_$hex'),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  // Reorder Handle
                  ReorderableDragStartListener(
                    index: index,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Icon(
                          Icons.drag_handle_rounded,
                          color: Colors.white.withValues(alpha: 0.5),
                          size: 20,
                        ),
                      ),
                    ),
                  ),

                  // Color Picker Circle Swatch
                  GestureDetector(
                    onTap: () => _showColorPicker(context, index),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white30, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Editable Hex Input Field
                  Expanded(
                    child: TextFormField(
                      initialValue: hex,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        prefixText: '# ',
                        prefixStyle: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: Colors.white12),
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

                  // Remove Color Button
                  if (config.hexColors.length > 2) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                      tooltip: 'Remove Color',
                      onPressed: () {
                        final updated = List<String>.from(config.hexColors)..removeAt(index);
                        onConfigChanged(config.copyWith(hexColors: updated));
                      },
                    ),
                  ],
                ],
              ),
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
            value: config.gradientAngle.clamp(0.0, 360.0),
            min: 0.0,
            max: 360.0,
            divisions: 72,
            label: '${config.gradientAngle.round()}°',
            onChanged: (val) {
              onConfigChanged(config.copyWith(gradientAngle: val));
            },
          ),
        ],

        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Vertical Start / Position (Y)', style: TextStyle(color: Colors.white70, fontSize: 13)),
            Row(
              children: [
                Text(
                  config.gradientOffsetY == 0.0
                      ? 'Center (0%)'
                      : (config.gradientOffsetY < 0.0
                          ? '${(config.gradientOffsetY * 100).round()}% (Up)'
                          : '+${(config.gradientOffsetY * 100).round()}% (Down)'),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueAccent),
                ),
                if (config.gradientOffsetY != 0.0) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () => onConfigChanged(config.copyWith(gradientOffsetY: 0.0)),
                    child: const Icon(Icons.refresh, size: 14, color: Colors.white54),
                  ),
                ],
              ],
            ),
          ],
        ),
        Slider(
          value: config.gradientOffsetY.clamp(-2.0, 2.0),
          min: -2.0,
          max: 2.0,
          divisions: 80,
          label: '${(config.gradientOffsetY * 100).round()}%',
          onChanged: (val) {
            onConfigChanged(config.copyWith(gradientOffsetY: val));
          },
        ),
      ],
    );
  }
}
