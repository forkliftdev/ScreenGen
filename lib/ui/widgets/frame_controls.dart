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

        // Frame Corner Radius
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Corner Radius', style: TextStyle(color: Colors.white70)),
            Text('${config.frameCornerRadius.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameCornerRadius,
          min: 0.0,
          max: 60.0,
          divisions: 60,
          onChanged: (val) => onConfigChanged(config.copyWith(frameCornerRadius: val)),
        ),

        const SizedBox(height: 16),

        // Screenshot Scale & Offset
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Card Scale', style: TextStyle(color: Colors.white70)),
            Text('${(config.imageScale * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.imageScale,
          min: 0.3,
          max: 1.5,
          divisions: 24,
          onChanged: (val) => onConfigChanged(config.copyWith(imageScale: val)),
        ),

        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Vertical Offset (Y)', style: TextStyle(color: Colors.white70)),
            Text('${config.imageOffsetY.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.imageOffsetY,
          min: -200.0,
          max: 200.0,
          divisions: 80,
          onChanged: (val) => onConfigChanged(config.copyWith(imageOffsetY: val)),
        ),

        const SizedBox(height: 20),

        // Shadow Controls
        const Text(
          'Drop Shadow',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
        ),
        const SizedBox(height: 8),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shadow Blur', style: TextStyle(color: Colors.white70)),
            Text('${config.frameShadowBlur.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameShadowBlur,
          min: 0.0,
          max: 80.0,
          divisions: 40,
          onChanged: (val) => onConfigChanged(config.copyWith(frameShadowBlur: val)),
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shadow Y Offset', style: TextStyle(color: Colors.white70)),
            Text('${config.frameShadowOffsetY.round()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: config.frameShadowOffsetY,
          min: -20.0,
          max: 60.0,
          divisions: 40,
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
          value: config.frameShadowOpacity,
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
          value: config.frameBorderWidth,
          min: 0.0,
          max: 12.0,
          divisions: 24,
          onChanged: (val) => onConfigChanged(config.copyWith(frameBorderWidth: val)),
        ),
      ],
    );
  }
}
