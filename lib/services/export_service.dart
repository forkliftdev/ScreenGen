import 'dart:io';
import 'dart:ui' as ui;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;
import '../models/screenshot_config.dart';
import '../models/target_size.dart';
import '../ui/widgets/screenshot_canvas.dart';

class SlideExportItem {
  final String slideName;
  final ScreenshotConfig config;

  const SlideExportItem({
    required this.slideName,
    required this.config,
  });
}

class VerifiedExportArtifact {
  final TargetSize target;
  final String slideName;
  final Uint8List bytes;
  final int width;
  final int height;
  final int numChannels;
  final bool hasAlpha;
  final String? filePath;

  const VerifiedExportArtifact({
    required this.target,
    required this.slideName,
    required this.bytes,
    required this.width,
    required this.height,
    required this.numChannels,
    required this.hasAlpha,
    this.filePath,
  });

  String get relativePath => '${target.folderName}/$slideName.png';
}

class DualExportResult {
  final bool cancelled;
  final String? outputDirectory;
  final List<VerifiedExportArtifact> artifacts;

  const DualExportResult({
    required this.cancelled,
    required this.outputDirectory,
    required this.artifacts,
  });

  const DualExportResult.cancelled()
      : cancelled = true,
        outputDirectory = null,
        artifacts = const [];

  bool get success => !cancelled && artifacts.isNotEmpty;
}

class _RgbEncodeRequest {
  final Uint8List rgbaBytes;
  final int width;
  final int height;

  const _RgbEncodeRequest(this.rgbaBytes, this.width, this.height);
}

Uint8List _encodeOpaqueRgbPngIsolate(_RgbEncodeRequest request) {
  return ExportService.encodeOpaqueRgbPng(
    request.rgbaBytes,
    request.width,
    request.height,
  );
}

class ExportService {
  /// Derives a clean, filesystem-safe slide name from [config].
  static String deriveSlideName(ScreenshotConfig config, {int index = 0}) {
    String? raw = config.imageName;
    if (raw != null && raw.trim().isNotEmpty) {
      final dotIndex = raw.lastIndexOf('.');
      if (dotIndex > 0) {
        raw = raw.substring(0, dotIndex);
      }
    } else if (config.headlineText.trim().isNotEmpty) {
      raw = config.headlineText.trim();
    }

    if (raw != null) {
      final cleaned = raw
          .replaceAll(RegExp(r'[^a-zA-Z0-9_\- ]'), '')
          .trim()
          .replaceAll(RegExp(r'\s+'), '_');
      if (cleaned.isNotEmpty) {
        return cleaned.length > 48 ? cleaned.substring(0, 48) : cleaned;
      }
    }

    return 'Slide_${(index + 1).toString().padLeft(2, '0')}';
  }

  /// Converts a raw 32-bit RGBA pixel buffer into a strict 24-bit RGB PNG
  /// (`numChannels: 3`, no alpha channel) so App Store Connect and Google Play
  /// never reject the screenshot for transparency.
  static Uint8List encodeOpaqueRgbPng(
    Uint8List rgbaBytes,
    int width,
    int height,
  ) {
    final expectedLength = width * height * 4;
    if (rgbaBytes.length < expectedLength) {
      throw ArgumentError(
        'RGBA buffer too small: got ${rgbaBytes.length}, expected $expectedLength for ${width}x$height',
      );
    }

    final rgbImage = img.Image(
      width: width,
      height: height,
      numChannels: 3,
    );
    final dst = rgbImage.buffer.asUint8List();
    final pixelCount = width * height;

    for (int i = 0, s = 0, d = 0; i < pixelCount; i++, s += 4, d += 3) {
      dst[d] = rgbaBytes[s];
      dst[d + 1] = rgbaBytes[s + 1];
      dst[d + 2] = rgbaBytes[s + 2];
    }

    // Level 1 produces a standard lossless 24-bit RGB PNG while staying fast
    // for 1206×2622 and 1440×2560 canvases.
    return Uint8List.fromList(img.encodePng(rgbImage, level: 1));
  }

  /// Decodes the PNG header of [pngBytes] and asserts exact
  /// [target.width] × [target.height] with strictly 3 channels (RGB24) and
  /// zero alpha channel.
  static VerifiedExportArtifact verifyExportedPng({
    required Uint8List pngBytes,
    required TargetSize target,
    required String slideName,
    String? filePath,
  }) {
    final decoder = img.PngDecoder();
    final info = decoder.startDecode(pngBytes);
    if (info is! img.PngInfo) {
      throw StateError(
        'Export verification failed: could not decode PNG header for ${target.folderName}/$slideName.png',
      );
    }

    final widthOk = info.width == target.width;
    final heightOk = info.height == target.height;
    final isRgb24 = info.colorType == img.PngColorType.rgb;
    final hasAlpha = info.colorType == img.PngColorType.rgba ||
        info.colorType == img.PngColorType.grayscaleAlpha;
    final numChannels = switch (info.colorType) {
      img.PngColorType.rgb => 3,
      img.PngColorType.rgba => 4,
      img.PngColorType.grayscale => 1,
      img.PngColorType.grayscaleAlpha => 2,
      _ => 0,
    };
    final channelsOk = isRgb24 && numChannels == 3 && !hasAlpha;

    assert(
      widthOk && heightOk && channelsOk,
      'Export verification failed for ${target.folderName}/$slideName.png: '
      'got ${info.width}x${info.height} (channels=$numChannels, hasAlpha=$hasAlpha), '
      'expected ${target.width}x${target.height} (channels=3, hasAlpha=false)',
    );

    if (!widthOk || !heightOk || !channelsOk) {
      throw StateError(
        'Export verification failed for ${target.folderName}/$slideName.png: '
        'got ${info.width}x${info.height} (channels=$numChannels, hasAlpha=$hasAlpha), '
        'expected ${target.width}x${target.height} (channels=3, hasAlpha=false)',
      );
    }

    debugPrint(
      '[ScreenGen Export] Verified ${target.folderName}/$slideName.png -> '
      '${info.width}x${info.height} px, channels=$numChannels, '
      'hasAlpha=$hasAlpha, size=${pngBytes.length} bytes',
    );

    return VerifiedExportArtifact(
      target: target,
      slideName: slideName,
      bytes: pngBytes,
      width: info.width,
      height: info.height,
      numChannels: numChannels,
      hasAlpha: hasAlpha,
      filePath: filePath,
    );
  }

  /// Renders [config] offscreen at [target]'s exact logical dimensions and
  /// pixel ratio using an isolated [RenderRepaintBoundary] pipeline (zero UI
  /// flicker, independent of window size), strips the alpha channel into a
  /// 24-bit RGB PNG, and verifies the resulting byte buffer.
  static Future<VerifiedExportArtifact> renderAndVerifyTarget({
    required BuildContext context,
    required ScreenshotConfig config,
    required TargetSize target,
    required String slideName,
    bool useIsolateEncoding = true,
  }) async {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.maybeOf(context) ?? const MediaQueryData();
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final assetBundle = DefaultAssetBundle.of(context);
    final view = View.of(context);

    if (config.imageBytes != null) {
      await precacheImage(MemoryImage(config.imageBytes!), context);
    }

    final logicalSize = Size(target.logicalWidth, target.logicalHeight);
    final physicalSize = Size(target.width.toDouble(), target.height.toDouble());

    final repaintBoundary = RenderRepaintBoundary();
    final renderView = RenderView(
      view: view,
      child: RenderPositionedBox(
        alignment: Alignment.center,
        child: repaintBoundary,
      ),
      configuration: ViewConfiguration(
        logicalConstraints: BoxConstraints.tight(logicalSize),
        physicalConstraints: BoxConstraints.tight(physicalSize),
        devicePixelRatio: target.pixelRatio,
      ),
    );

    final pipelineOwner = PipelineOwner();
    final buildOwner = BuildOwner(focusManager: FocusManager());
    pipelineOwner.rootNode = renderView;
    renderView.prepareInitialFrame();

    final rootElement = RenderObjectToWidgetAdapter<RenderBox>(
      container: repaintBoundary,
      child: DefaultAssetBundle(
        bundle: assetBundle,
        child: MediaQuery(
          data: mediaQuery.copyWith(
            size: logicalSize,
            devicePixelRatio: target.pixelRatio,
          ),
          child: Directionality(
            textDirection: textDirection,
            child: Theme(
              data: theme,
              child: Material(
                type: MaterialType.transparency,
                child: SizedBox(
                  width: target.logicalWidth,
                  height: target.logicalHeight,
                  child: ScreenshotCanvas(
                    config: config,
                    targetSize: target,
                    interactive: false,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ).attachToRenderTree(buildOwner);

    ui.Image? capturedImage;
    ui.Image? finalImage;

    try {
      buildOwner.buildScope(rootElement);
      buildOwner.finalizeTree();
      pipelineOwner.flushLayout();
      pipelineOwner.flushCompositingBits();
      pipelineOwner.flushPaint();

      capturedImage = repaintBoundary.toImageSync(pixelRatio: target.pixelRatio);
      finalImage = capturedImage;

      // Safety net against any floating-point off-by-1 rounding.
      if (capturedImage.width != target.width ||
          capturedImage.height != target.height) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(
          recorder,
          Rect.fromLTWH(0, 0, target.width.toDouble(), target.height.toDouble()),
        );
        final baseColor = config.parsedColors.isNotEmpty
            ? config.parsedColors.first.withValues(alpha: 1.0)
            : const Color(0xFF0F172A);
        canvas.drawRect(
          Rect.fromLTWH(0, 0, target.width.toDouble(), target.height.toDouble()),
          Paint()..color = baseColor,
        );
        canvas.drawImageRect(
          capturedImage,
          Rect.fromLTWH(
            0,
            0,
            capturedImage.width.toDouble(),
            capturedImage.height.toDouble(),
          ),
          Rect.fromLTWH(
            0,
            0,
            target.width.toDouble(),
            target.height.toDouble(),
          ),
          Paint()..filterQuality = FilterQuality.high,
        );
        final picture = recorder.endRecording();
        finalImage = await picture.toImage(target.width, target.height);
        picture.dispose();
      }

      final byteData = await finalImage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) {
        throw StateError('Failed to extract raw RGBA bytes for ${target.folderName}');
      }

      final rgbaBytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );

      final Uint8List pngBytes = useIsolateEncoding
          ? await compute(
              _encodeOpaqueRgbPngIsolate,
              _RgbEncodeRequest(rgbaBytes, target.width, target.height),
            )
          : encodeOpaqueRgbPng(rgbaBytes, target.width, target.height);

      return verifyExportedPng(
        pngBytes: pngBytes,
        target: target,
        slideName: slideName,
      );
    } finally {
      buildOwner.finalizeTree();
      if (finalImage != null && !identical(finalImage, capturedImage)) {
        finalImage.dispose();
      }
      capturedImage?.dispose();
    }
  }

  /// Exports a single slide to both stores for its active form factor:
  /// - Phone (`iPhone` / `Android Phone`): `apple_1206x2622` + `play_1440x2560`
  /// - Tablet (`iPad` / `Android Tablet`): `apple_ipad_2064x2752` + `play_tablet_1600x2560`
  /// Or to an explicit [targets] list if provided.
  static Future<DualExportResult> exportBothStores({
    required BuildContext context,
    required ScreenshotConfig config,
    String? slideName,
    String? outputDirectory,
    List<TargetSize>? targets,
    bool useIsolateEncoding = true,
  }) {
    final resolvedName = (slideName != null && slideName.trim().isNotEmpty)
        ? slideName.trim()
        : deriveSlideName(config);
    return exportAllSlides(
      context: context,
      slides: [SlideExportItem(slideName: resolvedName, config: config)],
      outputDirectory: outputDirectory,
      targets: targets ?? TargetSize.targetsForFormFactor(config.targetSize.formFactor),
      useIsolateEncoding: useIsolateEncoding,
    );
  }

  /// Exports all [slides] simultaneously into the target subfolders inside
  /// [outputDirectory] (or a user-selected directory if omitted).
  static Future<DualExportResult> exportAllSlides({
    required BuildContext context,
    required List<SlideExportItem> slides,
    String? outputDirectory,
    List<TargetSize>? targets,
    bool useIsolateEncoding = true,
  }) async {
    if (slides.isEmpty) {
      return const DualExportResult(
        cancelled: false,
        outputDirectory: null,
        artifacts: [],
      );
    }

    final exportTargets = targets ??
        TargetSize.targetsForFormFactor(slides.first.config.targetSize.formFactor);

    final String? chosenDir = outputDirectory ??
        await getDirectoryPath(
          confirmButtonText: 'Export Both Stores',
        );

    if (chosenDir == null) {
      return const DualExportResult.cancelled();
    }

    final List<VerifiedExportArtifact> exportedArtifacts = [];

    for (final target in exportTargets) {
      final targetDir = Directory('$chosenDir/${target.folderName}');
      if (!await targetDir.exists()) {
        await targetDir.create(recursive: true);
      }

      for (int i = 0; i < slides.length; i++) {
        final slide = slides[i];
        if (!context.mounted) {
          throw StateError('Export aborted: BuildContext is no longer mounted.');
        }

        final artifact = await renderAndVerifyTarget(
          context: context,
          config: slide.config,
          target: target,
          slideName: slide.slideName,
          useIsolateEncoding: useIsolateEncoding,
        );

        final filePath = '${targetDir.path}/${slide.slideName}.png';
        final file = File(filePath);
        await file.writeAsBytes(artifact.bytes, flush: true);

        exportedArtifacts.add(
          VerifiedExportArtifact(
            target: artifact.target,
            slideName: artifact.slideName,
            bytes: artifact.bytes,
            width: artifact.width,
            height: artifact.height,
            numChannels: artifact.numChannels,
            hasAlpha: artifact.hasAlpha,
            filePath: filePath,
          ),
        );
      }
    }

    return DualExportResult(
      cancelled: false,
      outputDirectory: chosenDir,
      artifacts: exportedArtifacts,
    );
  }
}
