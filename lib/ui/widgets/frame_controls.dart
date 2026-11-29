import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import '../../models/screenshot_config.dart';

class FrameControls extends StatelessWidget {
  final ScreenshotConfig config;
  final ValueChanged<ScreenshotConfig> onConfigChanged;

  const FrameControls({
    super.key,
    required this.config,
    required this.onConfigChanged,
  });

  Future<void> _pickImage() async {
    const XTypeGroup typeGroup = XTypeGroup(
      label: 'images',
      extensions: ['png', 'jpg', 'jpeg', 'webp'],
    );
    final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file != null) {
      final bytes = await file.readAsBytes();
      onConfigChanged(
        config.copyWith(
          imageBytes: bytes,
          imageName: file.name,
        ),
      );
    }
  }

  String _formatLightAngle(double angle) {
    final rounded = angle.round();
    if (rounded == 0) return '12 o\'clock (0°)';
    if (rounded < 0) return 'Left ($rounded°)';
    return 'Right (+$rounded°)';
  }

  Widget _buildLightPresetButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected
          ? Colors.blueAccent.withValues(alpha: 0.2)
          : const Color(0xFF1E293B),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.blueAccent : Colors.white12,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.blueAccent : Colors.white60,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SCREENSHOT & CARD STYLING',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white60,
          ),
        ),
        const SizedBox(height: 16),

        // Image Picker Button & Info
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.file_upload_outlined),
                label: Text(config.imageBytes != null ? 'Change Screenshot' : 'Select Screenshot'),
              ),
            ),
            if (config.imageBytes != null) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                tooltip: 'Remove Screenshot',
                onPressed: () {
                  onConfigChanged(
                    config.copyWith(
                      imageBytes: null,
                      imageName: null,
                    ),
                  );
                },
              ),
            ],
          ],
        ),
        if (config.imageName != null) ...[
          const SizedBox(height: 6),
          Text(
            'File: ${config.imageName}',
            style: const TextStyle(fontSize: 12, color: Colors.white54),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],

        const SizedBox(height: 20),

        // Status Bar Crop Section
        const Text(
          'Cover / Crop Top Status Bar',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 4),
        const Text(
          'Cleanly removes the top iOS status bar (time, battery, notch) from your screenshot.',
          style: TextStyle(fontSize: 11, color: Colors.white54),
        ),
        const SizedBox(height: 8),

        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ActionChip(
              label: const Text('None (0px)'),
              onPressed: () => onConfigChanged(config.copyWith(cropTopStatusBar: 0.0)),
            ),
            ActionChip(
              label: const Text('iPad (24px)'),
              onPressed: () => onConfigChanged(config.copyWith(cropTopStatusBar: 24.0)),
            ),
            ActionChip(
              label: const Text('iPhone Notch (44px)'),
              onPressed: () => onConfigChanged(config.copyWith(cropTopStatusBar: 44.0)),
            ),
            ActionChip(
              label: const Text('Dynamic Island (54px)'),
              onPressed: () => onConfigChanged(config.copyWith(cropTopStatusBar: 54.0)),
            ),
          ],
        ),
        const SizedBox(height: 8),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Top Crop Amount', style: TextStyle(color: Colors.white70)),
            Text('${config.cropTopStatusBar.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.cropTopStatusBar.clamp(0.0, 120.0),
          min: 0.0,
          max: 120.0,
          divisions: 120,
          onChanged: (val) => onConfigChanged(config.copyWith(cropTopStatusBar: val)),
        ),

        const SizedBox(height: 20),

        // Position & Scaling (Shrink / Move)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Move & Shrink Screenshot',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            TextButton.icon(
              onPressed: () => onConfigChanged(
                config.copyWith(
                  imageScale: 0.85,
                  imageOffsetX: 0.0,
                  imageOffsetY: 0.0,
                ),
              ),
              icon: const Icon(Icons.center_focus_strong, size: 14),
              label: const Text('Reset', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 4),

        // Scale (Shrink / Enlarge)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Scale (Shrink / Grow)', style: TextStyle(color: Colors.white70)),
            Text('${(config.imageScale * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.imageScale.clamp(0.1, 3.0),
          min: 0.1,
          max: 3.0,
          divisions: 58,
          onChanged: (val) => onConfigChanged(config.copyWith(imageScale: val)),
        ),

        // Horizontal Offset X
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Horizontal Position (X)', style: TextStyle(color: Colors.white70)),
            Text('${config.imageOffsetX.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.imageOffsetX.clamp(-1000.0, 1000.0),
          min: -1000.0,
          max: 1000.0,
          divisions: 400,
          onChanged: (val) => onConfigChanged(config.copyWith(imageOffsetX: val)),
        ),

        // Vertical Offset Y
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Vertical Position (Y)', style: TextStyle(color: Colors.white70)),
            Text('${config.imageOffsetY.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.imageOffsetY.clamp(-1000.0, 1000.0),
          min: -1000.0,
          max: 1000.0,
          divisions: 400,
          onChanged: (val) => onConfigChanged(config.copyWith(imageOffsetY: val)),
        ),

        const SizedBox(height: 20),

        // Frame Corner Radius
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Corner Radius', style: TextStyle(color: Colors.white70)),
            Text('${config.frameCornerRadius.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameCornerRadius.clamp(0.0, 60.0),
          min: 0.0,
          max: 60.0,
          divisions: 60,
          onChanged: (val) => onConfigChanged(config.copyWith(frameCornerRadius: val)),
        ),

        const SizedBox(height: 20),

        // Shadow Controls
        const Text(
          'Drop Shadow',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),

        // Single Light Source Direction Presets (Left / 12 o'clock / Right)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Light Source', style: TextStyle(color: Colors.white70)),
            Text(
              _formatLightAngle(config.frameShadowLightAngle),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildLightPresetButton(
                label: 'Left',
                icon: Icons.south_east,
                isSelected: config.frameShadowLightAngle < -5.0,
                onTap: () => onConfigChanged(config.copyWith(frameShadowLightAngle: -35.0)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildLightPresetButton(
                label: '12 o\'clock',
                icon: Icons.south,
                isSelected: config.frameShadowLightAngle.abs() <= 5.0,
                onTap: () => onConfigChanged(config.copyWith(frameShadowLightAngle: 0.0)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildLightPresetButton(
                label: 'Right',
                icon: Icons.south_west,
                isSelected: config.frameShadowLightAngle > 5.0,
                onTap: () => onConfigChanged(config.copyWith(frameShadowLightAngle: 35.0)),
              ),
            ),
          ],
        ),
        Slider(
          value: config.frameShadowLightAngle.clamp(-60.0, 60.0),
          min: -60.0,
          max: 60.0,
          divisions: 24,
          onChanged: (val) => onConfigChanged(config.copyWith(frameShadowLightAngle: val)),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shadow Blur', style: TextStyle(color: Colors.white70)),
            Text('${config.frameShadowBlur.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameShadowBlur.clamp(0.0, 80.0),
          min: 0.0,
          max: 80.0,
          divisions: 40,
          onChanged: (val) => onConfigChanged(config.copyWith(frameShadowBlur: val)),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shadow Distance', style: TextStyle(color: Colors.white70)),
            Text('${config.frameShadowOffsetY.clamp(0.0, 60.0).round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameShadowOffsetY.clamp(0.0, 60.0),
          min: 0.0,
          max: 60.0,
          divisions: 30,
          onChanged: (val) => onConfigChanged(config.copyWith(frameShadowOffsetY: val)),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shadow Opacity', style: TextStyle(color: Colors.white70)),
            Text('${(config.frameShadowOpacity * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameShadowOpacity.clamp(0.0, 1.0),
          min: 0.0,
          max: 1.0,
          divisions: 20,
          onChanged: (val) => onConfigChanged(config.copyWith(frameShadowOpacity: val)),
        ),

        const SizedBox(height: 16),

        // Border Options
        const Text(
          'Card Border',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: config.frameBorderColorHex,
                decoration: InputDecoration(
                  labelText: 'Border Hex',
                  prefixText: '# ',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onChanged: (val) {
                  String clean = val.trim();
                  if (!clean.startsWith('#')) clean = '#$clean';
                  onConfigChanged(config.copyWith(frameBorderColorHex: clean));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Border Width', style: TextStyle(color: Colors.white70)),
            Text('${config.frameBorderWidth.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameBorderWidth.clamp(0.0, 12.0),
          min: 0.0,
          max: 12.0,
          divisions: 24,
          onChanged: (val) => onConfigChanged(config.copyWith(frameBorderWidth: val)),
        ),
      ],
    );
  }
}
