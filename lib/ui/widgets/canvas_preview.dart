import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/screenshot_config.dart';
import '../../utils/color_utils.dart';

class CanvasPreview extends StatefulWidget {
  final ScreenshotConfig config;
  final GlobalKey boundaryKey;
  final ValueChanged<ScreenshotConfig> onConfigChanged;

  const CanvasPreview({
    super.key,
    required this.config,
    required this.boundaryKey,
    required this.onConfigChanged,
  });

  @override
  State<CanvasPreview> createState() => _CanvasPreviewState();
}

class _CanvasPreviewState extends State<CanvasPreview> {
  bool _isDraggingOver = false;

  TextStyle _getGoogleTextStyle(
    String family, {
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
  }) {
    try {
      return GoogleFonts.getFont(
        family,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: 1.15,
      );
    } catch (_) {
      return TextStyle(
        fontFamily: family,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: 1.15,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final targetWidth = config.exportWidth.toDouble();
    final targetHeight = config.exportHeight.toDouble();
    final aspectRatio = targetWidth / targetHeight;

    return DropTarget(
      onDragEntered: (_) => setState(() => _isDraggingOver = true),
      onDragExited: (_) => setState(() => _isDraggingOver = false),
      onDragDone: (detail) async {
        setState(() => _isDraggingOver = false);
        if (detail.files.isNotEmpty) {
          final file = detail.files.first;
          final bytes = await file.readAsBytes();
          widget.onConfigChanged(
            config.copyWith(
              imageBytes: bytes,
              imageName: file.name,
            ),
          );
        }
      },
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(24.0),
          child: AspectRatio(
            aspectRatio: aspectRatio,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: Stack(
                  children: [
                    RepaintBoundary(
                      key: widget.boundaryKey,
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          gradient: config.buildGradient(),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            // Scale factor for text & elements based on preview resolution vs native target
                            final scale = constraints.maxWidth / targetWidth;

                            final headlineStyle = _getGoogleTextStyle(
                              config.headlineFontFamily,
                              fontSize: config.headlineFontSize * scale,
                              fontWeight: config.headlineWeight,
                              color: ColorUtils.parseHex(config.headlineColorHex),
                            );

                            final subheadStyle = _getGoogleTextStyle(
                              config.subheadFontFamily,
                              fontSize: config.subheadFontSize * scale,
                              fontWeight: config.subheadWeight,
                              color: ColorUtils.parseHex(config.subheadColorHex),
                            );

                            return Column(
                              children: [
                                SizedBox(height: 36 * scale),

                                // Optional Badge
                                if (config.showBadge && config.badgeText.isNotEmpty) ...[
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16 * scale,
                                      vertical: 6 * scale,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ColorUtils.parseHex(config.badgeBgHex),
                                      borderRadius: BorderRadius.circular(20 * scale),
                                    ),
                                    child: Text(
                                      config.badgeText.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 14 * scale,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                        color: ColorUtils.parseHex(config.badgeTextColorHex),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 16 * scale),
                                ],

                                // Headline
                                if (config.headlineText.isNotEmpty)
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 32 * scale),
                                    child: Text(
                                      config.headlineText,
                                      textAlign: config.headlineAlignment,
                                      style: headlineStyle,
                                    ),
                                  ),

                                // Subhead
                                if (config.subheadText.isNotEmpty) ...[
                                  SizedBox(height: 12 * scale),
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 48 * scale),
                                    child: Text(
                                      config.subheadText,
                                      textAlign: config.subheadAlignment,
                                      style: subheadStyle,
                                    ),
                                  ),
                                ],

                                SizedBox(height: 24 * scale),

                                // Screenshot Frame Area
                                Expanded(
                                  child: Container(
                                    alignment: Alignment.topCenter,
                                    transform: Matrix4.translationValues(
                                      0,
                                      config.imageOffsetY * scale,
                                      0,
                                    ),
                                    child: Transform.scale(
                                      scale: config.imageScale,
                                      alignment: Alignment.topCenter,
                                      child: _buildScreenshotCard(config, scale),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    // Drag Over Overlay
                    if (_isDraggingOver)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        color: Colors.blueAccent.withValues(alpha: 0.25),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blueAccent, width: 2),
                            ),
                            child: const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.cloud_upload, color: Colors.blueAccent, size: 48),
                                SizedBox(height: 12),
                                Text(
                                  'Drop Screenshot Here',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScreenshotCard(ScreenshotConfig config, double scale) {
    final hasImage = config.imageBytes != null;
    final shadowColor = ColorUtils.parseHex(config.frameShadowColorHex)
        .withValues(alpha: config.frameShadowOpacity);
    final borderColor = ColorUtils.parseHex(config.frameBorderColorHex);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(config.frameCornerRadius * scale),
        boxShadow: [
          if (config.frameShadowBlur > 0)
            BoxShadow(
              color: shadowColor,
              blurRadius: config.frameShadowBlur * scale,
              offset: Offset(0, config.frameShadowOffsetY * scale),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(config.frameCornerRadius * scale),
        child: Container(
          decoration: BoxDecoration(
            border: config.frameBorderWidth > 0
                ? Border.all(
                    color: borderColor,
                    width: config.frameBorderWidth * scale,
                  )
                : null,
            borderRadius: BorderRadius.circular(config.frameCornerRadius * scale),
          ),
          child: hasImage
              ? Image.memory(
                  config.imageBytes!,
                  fit: BoxFit.contain,
                )
              : Container(
                  width: 320 * scale,
                  height: 600 * scale,
                  color: Colors.white10,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 64 * scale,
                        color: Colors.white54,
                      ),
                      SizedBox(height: 12 * scale),
                      Text(
                        'Drag & Drop Screenshot\nor select from sidebar',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
