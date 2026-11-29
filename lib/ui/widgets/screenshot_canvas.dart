import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/screenshot_config.dart';
import '../../models/target_size.dart';
import '../../utils/color_utils.dart';

/// Pure, adaptive screenshot canvas shared by both the live interactive preview
/// and the offscreen dual-store export pipeline.
///
/// Always paints a 100% opaque base layer beneath the ombre gradient so that
/// captured pixels never contain transparency.
class ScreenshotCanvas extends StatelessWidget {
  /// Reference design dimensions (Apple 6.3" 1206×2622).
  /// Layout metrics scale proportionally to height/width using the contain
  /// ratio so typography and card proportions reflow cleanly onto 9:16 Android
  /// (1440×2560) without stretching or clipping.
  static const double referenceWidth = 1206.0;
  static const double referenceHeight = 2622.0;

  final ScreenshotConfig config;
  final TargetSize targetSize;
  final bool interactive;

  // Optional interactive editor state & callbacks (unused during export)
  final bool isDraggingHeadline;
  final bool isDraggingSubhead;
  final VoidCallback? onHeadlinePanStart;
  final void Function(DragUpdateDetails details, double scale)? onHeadlinePanUpdate;
  final VoidCallback? onHeadlinePanEnd;
  final VoidCallback? onSubheadPanStart;
  final void Function(DragUpdateDetails details, double scale)? onSubheadPanUpdate;
  final VoidCallback? onSubheadPanEnd;
  final VoidCallback? onCardPanStart;
  final void Function(DragUpdateDetails details, double scale)? onCardPanUpdate;
  final VoidCallback? onCardPanEnd;
  final void Function(PointerScrollEvent event)? onCardScroll;

  const ScreenshotCanvas({
    super.key,
    required this.config,
    required this.targetSize,
    this.interactive = false,
    this.isDraggingHeadline = false,
    this.isDraggingSubhead = false,
    this.onHeadlinePanStart,
    this.onHeadlinePanUpdate,
    this.onHeadlinePanEnd,
    this.onSubheadPanStart,
    this.onSubheadPanUpdate,
    this.onSubheadPanEnd,
    this.onCardPanStart,
    this.onCardPanUpdate,
    this.onCardPanEnd,
    this.onCardScroll,
  });

  static TextStyle getGoogleTextStyle(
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

  static CrossAxisAlignment _crossAxisForTextAlign(TextAlign align) {
    switch (align) {
      case TextAlign.left:
      case TextAlign.start:
        return CrossAxisAlignment.start;
      case TextAlign.right:
      case TextAlign.end:
        return CrossAxisAlignment.end;
      case TextAlign.center:
      case TextAlign.justify:
        return CrossAxisAlignment.center;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseOpaqueColor = config.parsedColors.isNotEmpty
        ? config.parsedColors.first.withValues(alpha: 1.0)
        : const Color(0xFF0F172A);

    return ColoredBox(
      color: baseOpaqueColor,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: config.buildGradient(),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = math.min(
              constraints.maxWidth / referenceWidth,
              constraints.maxHeight / referenceHeight,
            );
            final horizontalTextPad = math.max(48.0 * scale, constraints.maxWidth * 0.065);
            final horizontalCardPad = math.max(32.0 * scale, constraints.maxWidth * 0.05);

            final headlineStyle = getGoogleTextStyle(
              config.headlineFontFamily,
              fontSize: config.headlineFontSize * scale,
              fontWeight: config.headlineWeight,
              color: ColorUtils.parseHex(config.headlineColorHex),
            );

            final subheadStyle = getGoogleTextStyle(
              config.subheadFontFamily,
              fontSize: config.subheadFontSize * scale,
              fontWeight: config.subheadWeight,
              color: ColorUtils.parseHex(config.subheadColorHex),
            );

            final headlineBox = Container(
              width: double.infinity,
              transform: Matrix4.translationValues(
                config.headlineOffsetX * scale,
                config.headlineOffsetY * scale,
                0,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: horizontalTextPad,
                vertical: 8 * scale,
              ),
              decoration: BoxDecoration(
                color: Colors.transparent,
                border: interactive && isDraggingHeadline
                    ? Border.all(
                        color: const Color(0xFF00F0FF).withValues(alpha: 0.8),
                        width: 1.5,
                      )
                    : null,
                borderRadius: BorderRadius.circular(8 * scale),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: _crossAxisForTextAlign(config.headlineAlignment),
                children: [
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
                  if (config.headlineText.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: Text(
                        config.headlineText,
                        textAlign: config.headlineAlignment,
                        style: headlineStyle,
                      ),
                    ),
                ],
              ),
            );

            final subheadBox = config.subheadText.isEmpty
                ? null
                : Container(
                    width: double.infinity,
                    transform: Matrix4.translationValues(
                      config.subheadOffsetX * scale,
                      config.subheadOffsetY * scale,
                      0,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalTextPad,
                      vertical: 8 * scale,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: interactive && isDraggingSubhead
                          ? Border.all(
                              color: const Color(0xFF00F0FF).withValues(alpha: 0.8),
                              width: 1.5,
                            )
                          : null,
                      borderRadius: BorderRadius.circular(8 * scale),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        config.subheadText,
                        textAlign: config.subheadAlignment,
                        style: subheadStyle,
                      ),
                    ),
                  );

            final cardBox = Container(
              width: double.infinity,
              alignment: Alignment.topCenter,
              padding: EdgeInsets.fromLTRB(
                horizontalCardPad,
                0,
                horizontalCardPad,
                24 * scale,
              ),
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
            );

            return Column(
              children: [
                SizedBox(height: 36 * scale),

                // Headline & Badge
                interactive
                    ? MouseRegion(
                        cursor: SystemMouseCursors.move,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanStart: (_) => onHeadlinePanStart?.call(),
                          onPanEnd: (_) => onHeadlinePanEnd?.call(),
                          onPanCancel: () => onHeadlinePanEnd?.call(),
                          onPanUpdate: (d) => onHeadlinePanUpdate?.call(d, scale),
                          child: headlineBox,
                        ),
                      )
                    : headlineBox,

                SizedBox(height: 12 * scale),

                // Subhead
                if (subheadBox != null)
                  interactive
                      ? MouseRegion(
                          cursor: SystemMouseCursors.move,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onPanStart: (_) => onSubheadPanStart?.call(),
                            onPanEnd: (_) => onSubheadPanEnd?.call(),
                            onPanCancel: () => onSubheadPanEnd?.call(),
                            onPanUpdate: (d) => onSubheadPanUpdate?.call(d, scale),
                            child: subheadBox,
                          ),
                        )
                      : subheadBox,

                SizedBox(height: 24 * scale),

                // Screenshot Frame Area
                Expanded(
                  child: interactive
                      ? Listener(
                          onPointerSignal: (pointerSignal) {
                            if (pointerSignal is PointerScrollEvent) {
                              onCardScroll?.call(pointerSignal);
                            }
                          },
                          child: MouseRegion(
                            cursor: SystemMouseCursors.move,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (_) => onCardPanStart?.call(),
                              onPanEnd: (_) => onCardPanEnd?.call(),
                              onPanCancel: () => onCardPanEnd?.call(),
                              onPanUpdate: (d) => onCardPanUpdate?.call(d, scale),
                              child: cardBox,
                            ),
                          ),
                        )
                      : cardBox,
                ),
              ],
            );
          },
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
        gaplessPlayback: true,
      );

      if (config.cropTopStatusBar > 0) {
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

    final double sinA = -math.sin(angleRad);
    final double cosA = math.cos(angleRad);
    final double dx = clampedDistance * sinA;
    final double dy = clampedDistance * cosA;

    final double topBlurInset = math.min(size.height * 0.45, blurRadius * 1.6);
    final double sTop = math.max(dy, topBlurInset);
    final double sBottom = size.height + dy;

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
