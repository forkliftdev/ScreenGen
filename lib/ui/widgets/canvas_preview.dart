import 'dart:math' as math;
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
        // Crop the top status bar (in scale-aware pixels) and shrink the card height cleanly
        final topCropPx = config.cropTopStatusBar * scale;
        imageContent = _TopCropBox(
          cropTop: topCropPx,
          child: rawImage,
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

    final cornerRadius = config.frameCornerRadius * scale;
    final hasShadow = config.frameShadowOpacity > 0 &&
        (config.frameShadowBlur > 0 || config.frameShadowOffsetY > 0);

    return CustomPaint(
      painter: hasShadow
          ? _DirectionalDropShadowPainter(
              color: shadowColor,
              blurRadius: config.frameShadowBlur * scale,
              distance: math.max(0.0, config.frameShadowOffsetY) * scale,
              lightAngleDegrees: config.frameShadowLightAngle,
              cornerRadius: cornerRadius,
            )
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(cornerRadius),
        child: Container(
          decoration: BoxDecoration(
            border: config.frameBorderWidth > 0
                ? Border.all(
                    color: borderColor,
                    width: config.frameBorderWidth * scale,
                  )
                : null,
            borderRadius: BorderRadius.circular(cornerRadius),
          ),
          child: imageContent,
        ),
      ),
    );
  }
}

class _DirectionalDropShadowPainter extends CustomPainter {
  final Color color;
  final double blurRadius;
  final double distance;
  final double lightAngleDegrees;
  final double cornerRadius;

  const _DirectionalDropShadowPainter({
    required this.color,
    required this.blurRadius,
    required this.distance,
    required this.lightAngleDegrees,
    required this.cornerRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || color.a <= 0) return;
    if (blurRadius <= 0 && distance <= 0) return;

    final double clampedDistance = math.max(0.0, distance);
    final double clampedAngle = lightAngleDegrees.clamp(-60.0, 60.0);
    final double angleRad = clampedAngle * math.pi / 180.0;

    // Single overhead light source:
    // 0° = 12 o'clock (casts straight down: dx = 0, dy = +distance)
    // Negative = light from Left (casts down & right: dx > 0, dy > 0)
    // Positive = light from Right (casts down & left: dx < 0, dy > 0)
    final double sinA = -math.sin(angleRad);
    final double cosA = math.cos(angleRad);
    final double dx = clampedDistance * sinA;
    final double dy = clampedDistance * cosA;

    // Inset the top edge of the shadow shape behind the card so Gaussian blur
    // fades out before reaching y = 0 (never casts a shadow above the top edge).
    final double topBlurInset = math.min(size.height * 0.45, blurRadius * 1.6);
    final double sTop = math.max(dy, topBlurInset);
    final double sBottom = size.height + dy;

    // Smoothly inset the lit side(s) so shadow only casts beneath the bottom
    // and away from the light source.
    final double baseSideInset = math.min(size.width * 0.15, blurRadius * 0.45);
    final double litSideInset = math.min(size.width * 0.45, blurRadius * 1.5);
    final double absSin = sinA.abs();
    final double lerpedLitInset = baseSideInset + (litSideInset - baseSideInset) * absSin;

    final double sLeft;
    final double sRight;
    if (sinA >= 0) {
      sLeft = math.max(dx, lerpedLitInset);
      sRight = size.width + dx - baseSideInset * (1.0 - absSin);
    } else {
      sLeft = dx + baseSideInset * (1.0 - absSin);
      sRight = size.width - math.max(-dx, lerpedLitInset);
    }

    if (sLeft >= sRight || sTop >= sBottom) return;

    final cardRRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(cornerRadius),
    );
    final shadowRRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(sLeft, sTop, sRight, sBottom),
      Radius.circular(cornerRadius),
    );

    final double pad = blurRadius * 3.0 + clampedDistance + 64.0;
    final outerBounds = Rect.fromLTWH(
      -pad,
      -pad,
      size.width + pad * 2.0,
      size.height + pad * 2.0,
    );
    final clipPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(outerBounds)
      ..addRRect(cardRRect);

    canvas.save();
    canvas.clipPath(clipPath);

    final paint = Paint()..color = color;
    if (blurRadius > 0) {
      paint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        Shadow.convertRadiusToSigma(blurRadius),
      );
    }
    canvas.drawRRect(shadowRRect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DirectionalDropShadowPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.blurRadius != blurRadius ||
        oldDelegate.distance != distance ||
        oldDelegate.lightAngleDegrees != lightAngleDegrees ||
        oldDelegate.cornerRadius != cornerRadius;
  }
}

class _TopCropBox extends SingleChildRenderObjectWidget {
  final double cropTop;

  const _TopCropBox({
    required this.cropTop,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderTopCropBox(cropTop);
  }

  @override
  void updateRenderObject(BuildContext context, _RenderTopCropBox renderObject) {
    renderObject.cropTop = cropTop;
  }
}

class _RenderTopCropBox extends RenderProxyBox {
  double _cropTop;

  _RenderTopCropBox(this._cropTop);

  double get cropTop => _cropTop;
  set cropTop(double value) {
    if (_cropTop == value) return;
    _cropTop = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    if (child != null) {
      child!.layout(constraints, parentUsesSize: true);
      final croppedHeight = math.max(0.0, child!.size.height - _cropTop);
      size = constraints.constrain(Size(child!.size.width, croppedHeight));
    } else {
      size = constraints.smallest;
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || size.isEmpty) return;
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      (context, offset) {
        context.paintChild(child!, offset - Offset(0, _cropTop));
      },
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (child == null) return false;
    return result.addWithPaintOffset(
      offset: Offset(0, -_cropTop),
      position: position,
      hitTest: (result, transformed) {
        return child!.hitTest(result, position: transformed);
      },
    );
  }
}
