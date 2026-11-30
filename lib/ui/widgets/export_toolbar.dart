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

  Future<void> _exportBothStores() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      final result = await ExportService.exportBothStores(
        context: context,
        config: widget.config,
      );

      if (mounted && result.success) {
        final summary = result.artifacts
            .map((a) => '${a.target.folderName}/${a.slideName}.png (${a.width}×${a.height})')
            .join(' • ');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.greenAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Exported 24-bit opaque PNGs: $summary',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF1E293B),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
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

  Widget _buildPreviewToggleButton({
    required TargetSize target,
    required IconData icon,
    required String label,
    required String subtitle,
    required bool selected,
  }) {
    return InkWell(
      onTap: () {
        if (!selected) {
          widget.onConfigChanged(widget.config.copyWith(targetSize: target));
        }
      },
      borderRadius: BorderRadius.circular(6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.blueAccent.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: selected ? Colors.blueAccent : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.blueAccent : Colors.white54,
            ),
            const SizedBox(width: 6),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : Colors.white70,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    color: selected ? Colors.blueAccent.shade100 : Colors.white38,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final activeId = config.targetSize.id;
    final isTablet = config.targetSize.isTablet;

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

          const SizedBox(width: 16),

          // Right-side controls (horizontally scrollable on narrow windows to prevent overflow)
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 4 Canonical Store Targets: Apple Phone, Android Phone | Apple iPad, Android Tablet
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF020617),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildPreviewToggleButton(
                            target: TargetSize.apple,
                            icon: Icons.phone_iphone,
                            label: 'iPhone',
                            subtitle: '1206×2622',
                            selected: activeId == TargetSize.apple.id,
                          ),
                          const SizedBox(width: 4),
                          _buildPreviewToggleButton(
                            target: TargetSize.googlePlay,
                            icon: Icons.phone_android,
                            label: 'Android',
                            subtitle: '1440×2560',
                            selected: activeId == TargetSize.googlePlay.id,
                          ),
                          Container(
                            width: 1,
                            height: 24,
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            color: Colors.white12,
                          ),
                          _buildPreviewToggleButton(
                            target: TargetSize.appleIpad,
                            icon: Icons.tablet_mac,
                            label: 'iPad',
                            subtitle: '2064×2752',
                            selected: activeId == TargetSize.appleIpad.id,
                          ),
                          const SizedBox(width: 4),
                          _buildPreviewToggleButton(
                            target: TargetSize.googlePlayTablet,
                            icon: Icons.tablet_android,
                            label: 'Tablet',
                            subtitle: '1600×2560',
                            selected: activeId == TargetSize.googlePlayTablet.id,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Active Preview Dimension + Color Format Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Text(
                        '${config.exportWidth} × ${config.exportHeight} · RGB24',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Primary Dual-Store Export Button (exports both stores for active Phone or Tablet form factor)
                    ElevatedButton.icon(
                      onPressed: _isExporting ? null : _exportBothStores,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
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
                        _isExporting
                            ? 'Exporting Both...'
                            : (isTablet ? 'Export Tablets (iPad + Play)' : 'Export Phones (Apple + Play)'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
