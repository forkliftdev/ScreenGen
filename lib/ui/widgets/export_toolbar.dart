import 'package:flutter/material.dart';
import '../../models/screenshot_config.dart';
import '../../models/target_size.dart';
import '../../services/export_service.dart';

class ExportToolbar extends StatefulWidget {
  final ScreenshotConfig config;
  final GlobalKey boundaryKey;
  final ValueChanged<ScreenshotConfig> onConfigChanged;

  const ExportToolbar({
    super.key,
    required this.config,
    required this.boundaryKey,
    required this.onConfigChanged,
  });

  @override
  State<ExportToolbar> createState() => _ExportToolbarState();
}

class _ExportToolbarState extends State<ExportToolbar> {
  bool _isExporting = false;

  Future<void> _exportScreenshot() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final config = widget.config;
      final width = config.exportWidth;
      final height = config.exportHeight;
      final filename = 'ScreenGen_${config.targetSize.name.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';

      final success = await ExportService.saveScreenshot(
        boundaryKey: widget.boundaryKey,
        targetWidth: width,
        targetHeight: height,
        defaultFileName: filename,
      );

      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.greenAccent),
                const SizedBox(width: 12),
                Text('Successfully exported $width × $height px PNG!'),
              ],
            ),
            backgroundColor: const Color(0xFF1E293B),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(
          bottom: BorderSide(color: Colors.white10, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Logo & Branding
          const Icon(Icons.art_track_rounded, color: Colors.blueAccent, size: 28),
          const SizedBox(width: 10),
          const Text(
            'ScreenGen',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3)),
            ),
            child: const Text(
              'macOS',
              style: TextStyle(fontSize: 10, color: Colors.blueAccent, fontWeight: FontWeight.bold),
            ),
          ),

          const Spacer(),

          // Target Size Selector
          const Icon(Icons.devices, size: 18, color: Colors.white54),
          const SizedBox(width: 8),
          DropdownButton<TargetSize>(
            value: config.targetSize,
            dropdownColor: const Color(0xFF1E293B),
            underline: const SizedBox(),
            items: TargetSize.presets.map((size) {
              return DropdownMenuItem(
                value: size,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(size.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    Text(size.description, style: const TextStyle(fontSize: 10, color: Colors.white54)),
                  ],
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                widget.onConfigChanged(config.copyWith(targetSize: val));
              }
            },
          ),

          const SizedBox(width: 16),

          // Dimension badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.white12),
            ),
            child: Text(
              '${config.exportWidth} × ${config.exportHeight} px',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ),

          const SizedBox(width: 20),

          // Export Button
          ElevatedButton.icon(
            onPressed: _isExporting ? null : _exportScreenshot,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: _isExporting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.file_download, size: 20),
            label: Text(
              _isExporting ? 'Exporting...' : 'Export High-Res PNG',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
