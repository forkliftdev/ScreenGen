import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/gestures.dart';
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

  // Screenshot Card Drag State
  bool _isDraggingCard = false;
  bool _isCardSnappedX = false;
  bool _isCardSnappedY = false;

  // Headline Drag State
  bool _isDraggingHeadline = false;
  bool _isHeadlineSnappedX = false;
  bool _isHeadlineSnappedY = false;

  // Subhead Drag State
  bool _isDraggingSubhead = false;
  bool _isSubheadSnappedX = false;
  bool _isSubheadSnappedY = false;

  static const double _snapThreshold = 14.0;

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

    final showCardVertGuide = (_isDraggingCard && (_isCardSnappedX || config.imageOffsetX == 0.0));
    final showCardHorizGuide = (_isDraggingCard && (_isCardSnappedY || config.imageOffsetY == 0.0));

    final showHeadlineVertGuide = (_isDraggingHeadline && (_isHeadlineSnappedX || config.headlineOffsetX == 0.0));
    final showHeadlineHorizGuide = (_isDraggingHeadline && (_isHeadlineSnappedY || config.headlineOffsetY == 0.0));

    final showSubheadVertGuide = (_isDraggingSubhead && (_isSubheadSnappedX || config.subheadOffsetX == 0.0));
    final showSubheadHorizGuide = (_isDraggingSubhead && (_isSubheadSnappedY || config.subheadOffsetY == 0.0));

    final showVertGuide = showCardVertGuide || showHeadlineVertGuide || showSubheadVertGuide;
    final showHorizGuide = showCardHorizGuide || showHeadlineHorizGuide || showSubheadHorizGuide;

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
                    // Render Canvas RepaintBoundary (Clean, without UI guide overlays)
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

                                // Headline & Badge Draggable Box
                                MouseRegion(
                                  cursor: SystemMouseCursors.move,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onPanStart: (_) => setState(() => _isDraggingHeadline = true),
                                    onPanEnd: (_) => setState(() {
                                      _isDraggingHeadline = false;
                                      _isHeadlineSnappedX = false;
                                      _isHeadlineSnappedY = false;
                                    }),
                                    onPanCancel: () => setState(() {
                                      _isDraggingHeadline = false;
                                      _isHeadlineSnappedX = false;
                                      _isHeadlineSnappedY = false;
                                    }),
                                    onPanUpdate: (details) {
                                      final dx = details.delta.dx / scale;
                                      final dy = details.delta.dy / scale;

                                      double targetX = config.headlineOffsetX + dx;
                                      double targetY = config.headlineOffsetY + dy;

                                      bool snappedX = false;
                                      bool snappedY = false;

                                      if (targetX.abs() < _snapThreshold) {
                                        targetX = 0.0;
                                        snappedX = true;
                                      }
                                      if (targetY.abs() < _snapThreshold) {
                                        targetY = 0.0;
                                        snappedY = true;
                                      }

                                      setState(() {
                                        _isHeadlineSnappedX = snappedX;
                                        _isHeadlineSnappedY = snappedY;
                                      });

                                      widget.onConfigChanged(
                                        config.copyWith(
                                          headlineOffsetX: targetX,
                                          headlineOffsetY: targetY,
                                        ),
                                      );
                                    },
                                    child: Container(
                                      transform: Matrix4.translationValues(
                                        config.headlineOffsetX * scale,
                                        config.headlineOffsetY * scale,
                                        0,
                                      ),
                                      padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 8 * scale),
                                      decoration: BoxDecoration(
                                        color: Colors.transparent,
                                        border: _isDraggingHeadline
                                            ? Border.all(
                                                color: const Color(0xFF00F0FF).withValues(alpha: 0.8),
                                                width: 1.5,
                                              )
                                            : null,
                                        borderRadius: BorderRadius.circular(8 * scale),
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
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
                                            SizedBox(height: 12 * scale),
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
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                SizedBox(height: 12 * scale),

                                // Subhead Independently Draggable Box
                                if (config.subheadText.isNotEmpty)
                                  MouseRegion(
                                    cursor: SystemMouseCursors.move,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onPanStart: (_) => setState(() => _isDraggingSubhead = true),
                                      onPanEnd: (_) => setState(() {
                                        _isDraggingSubhead = false;
                                        _isSubheadSnappedX = false;
                                        _isSubheadSnappedY = false;
                                      }),
                                      onPanCancel: () => setState(() {
                                        _isDraggingSubhead = false;
                                        _isSubheadSnappedX = false;
                                        _isSubheadSnappedY = false;
                                      }),
                                      onPanUpdate: (details) {
                                        final dx = details.delta.dx / scale;
                                        final dy = details.delta.dy / scale;

                                        double targetX = config.subheadOffsetX + dx;
                                        double targetY = config.subheadOffsetY + dy;

                                        bool snappedX = false;
                                        bool snappedY = false;

                                        if (targetX.abs() < _snapThreshold) {
                                          targetX = 0.0;
                                          snappedX = true;
                                        }
                                        if (targetY.abs() < _snapThreshold) {
                                          targetY = 0.0;
                                          snappedY = true;
                                        }

                                        setState(() {
                                          _isSubheadSnappedX = snappedX;
                                          _isSubheadSnappedY = snappedY;
                                        });

                                        widget.onConfigChanged(
                                          config.copyWith(
                                            subheadOffsetX: targetX,
                                            subheadOffsetY: targetY,
                                          ),
                                        );
                                      },
                                      child: Container(
                                        transform: Matrix4.translationValues(
                                          config.subheadOffsetX * scale,
                                          config.subheadOffsetY * scale,
                                          0,
                                        ),
                                        padding: EdgeInsets.symmetric(horizontal: 16 * scale, vertical: 8 * scale),
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          border: _isDraggingSubhead
                                              ? Border.all(
                                                  color: const Color(0xFF00F0FF).withValues(alpha: 0.8),
                                                  width: 1.5,
                                                )
                                              : null,
                                          borderRadius: BorderRadius.circular(8 * scale),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 48 * scale),
                                          child: Text(
                                            config.subheadText,
                                            textAlign: config.subheadAlignment,
                                            style: subheadStyle,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                SizedBox(height: 24 * scale),

                                // Interactive Drag / Zoom Screenshot Frame Area
                                Expanded(
                                  child: Listener(
                                    onPointerSignal: (pointerSignal) {
                                      if (pointerSignal is PointerScrollEvent) {
                                        final zoomFactor = pointerSignal.scrollDelta.dy > 0 ? -0.05 : 0.05;
                                        final newScale = (config.imageScale + zoomFactor).clamp(0.1, 2.5);
                                        widget.onConfigChanged(config.copyWith(imageScale: newScale));
                                      }
                                    },
                                    child: MouseRegion(
                                      cursor: SystemMouseCursors.move,
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onPanStart: (_) => setState(() => _isDraggingCard = true),
                                        onPanEnd: (_) => setState(() {
                                          _isDraggingCard = false;
                                          _isCardSnappedX = false;
                                          _isCardSnappedY = false;
                                        }),
                                        onPanCancel: () => setState(() {
                                          _isDraggingCard = false;
                                          _isCardSnappedX = false;
                                          _isCardSnappedY = false;
                                        }),
                                        onPanUpdate: (details) {
                                          final dx = details.delta.dx / scale;
                                          final dy = details.delta.dy / scale;

                                          double targetX = config.imageOffsetX + dx;
                                          double targetY = config.imageOffsetY + dy;

                                          bool snappedX = false;
                                          bool snappedY = false;

                                          if (targetX.abs() < _snapThreshold) {
                                            targetX = 0.0;
                                            snappedX = true;
                                          }
                                          if (targetY.abs() < _snapThreshold) {
                                            targetY = 0.0;
                                            snappedY = true;
                                          }

                                          setState(() {
                                            _isCardSnappedX = snappedX;
                                            _isCardSnappedY = snappedY;
                                          });

                                          widget.onConfigChanged(
                                            config.copyWith(
                                              imageOffsetX: targetX,
                                              imageOffsetY: targetY,
                                            ),
                                          );
                                        },
                                        child: Container(
                                          alignment: Alignment.topCenter,
                                          transform: Matrix4.translationValues(
                                            config.imageOffsetX * scale,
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
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                    // Vertical Alignment Center Guide Line (On screen overlay)
                    if (showVertGuide)
                      Center(
                        child: Container(
                          width: 2,
                          height: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00F0FF),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00F0FF).withValues(alpha: 0.8),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Horizontal Alignment Center Guide Line (On screen overlay)
                    if (showHorizGuide)
                      Center(
                        child: Container(
                          height: 2,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00F0FF),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00F0FF).withValues(alpha: 0.8),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Center Snap Indicator Badge
                    if (showVertGuide || showHorizGuide)
                      Positioned(
                        top: 16,
                        right: 16,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00F0FF),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00F0FF).withValues(alpha: 0.5),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.center_focus_strong, size: 12, color: Colors.black),
                              const SizedBox(width: 4),
                              Text(
                                _isDraggingHeadline
                                    ? (showHeadlineVertGuide && showHeadlineHorizGuide
                                        ? 'HEADLINE CENTERED (X & Y)'
                                        : (showHeadlineVertGuide ? 'HEADLINE CENTER X' : 'HEADLINE CENTER Y'))
                                    : (_isDraggingSubhead
                                        ? (showSubheadVertGuide && showSubheadHorizGuide
                                            ? 'SUBHEAD CENTERED (X & Y)'
                                            : (showSubheadVertGuide ? 'SUBHEAD CENTER X' : 'SUBHEAD CENTER Y'))
                                        : (showCardVertGuide && showCardHorizGuide
                                            ? 'CENTER ALIGNED (X & Y)'
                                            : (showCardVertGuide ? 'CENTER X' : 'CENTER Y'))),
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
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

    Widget imageContent;
    if (hasImage) {
      final rawImage = Image.memory(
        config.imageBytes!,
        fit: BoxFit.contain,
      );

      if (config.cropTopStatusBar > 0) {
        // Crop the top status bar (in scale-aware pixels)
        final topCropPx = config.cropTopStatusBar * scale;
        imageContent = ClipRect(
          clipper: _TopCropClipper(topCropPx),
          child: Container(
            transform: Matrix4.translationValues(0, -topCropPx, 0),
            child: rawImage,
          ),
        );
      } else {
        imageContent = rawImage;
      }
    } else {
      imageContent = Container(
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
              'Drag & Drop Screenshot\nor select from sidebar\n(Drag canvas to reposition)',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14 * scale,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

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
          child: imageContent,
        ),
      ),
    );
  }
}

class _TopCropClipper extends CustomClipper<Rect> {
  final double topCropAmount;

  _TopCropClipper(this.topCropAmount);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTWH(0, topCropAmount, size.width, size.height - topCropAmount);
  }

  @override
  bool shouldReclip(_TopCropClipper oldClipper) {
    return oldClipper.topCropAmount != topCropAmount;
  }
}
