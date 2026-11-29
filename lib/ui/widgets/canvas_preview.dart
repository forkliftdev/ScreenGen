import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import '../../models/screenshot_config.dart';
import 'screenshot_canvas.dart';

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

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final aspectRatio = config.targetSize.aspectRatio;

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
                      child: ScreenshotCanvas(
                        config: config,
                        targetSize: config.targetSize,
                        interactive: true,
                        isDraggingHeadline: _isDraggingHeadline,
                        isDraggingSubhead: _isDraggingSubhead,
                        onHeadlinePanStart: () => setState(() => _isDraggingHeadline = true),
                        onHeadlinePanEnd: () => setState(() {
                          _isDraggingHeadline = false;
                          _isHeadlineSnappedX = false;
                          _isHeadlineSnappedY = false;
                        }),
                        onHeadlinePanUpdate: (details, scale) {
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
                        onSubheadPanStart: () => setState(() => _isDraggingSubhead = true),
                        onSubheadPanEnd: () => setState(() {
                          _isDraggingSubhead = false;
                          _isSubheadSnappedX = false;
                          _isSubheadSnappedY = false;
                        }),
                        onSubheadPanUpdate: (details, scale) {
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
                        onCardPanStart: () => setState(() => _isDraggingCard = true),
                        onCardPanEnd: () => setState(() {
                          _isDraggingCard = false;
                          _isCardSnappedX = false;
                          _isCardSnappedY = false;
                        }),
                        onCardPanUpdate: (details, scale) {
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
                        onCardScroll: (pointerSignal) {
                          final zoomFactor = pointerSignal.scrollDelta.dy > 0 ? -0.05 : 0.05;
                          final newScale = (config.imageScale + zoomFactor).clamp(0.1, 2.5);
                          widget.onConfigChanged(config.copyWith(imageScale: newScale));
                        },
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
}
