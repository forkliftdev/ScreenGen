import 'dart:ui' as ui;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class ExportService {
  /// Captures the RepaintBoundary specified by [boundaryKey] and scales it to match target dimensions.
  /// Guarantees the output PNG image is exact [targetWidth] × [targetHeight] pixels.
  static Future<bool> saveScreenshot({
    required GlobalKey boundaryKey,
    required int targetWidth,
    required int targetHeight,
    required String defaultFileName,
  }) async {
    try {
      final RenderRepaintBoundary? boundary =
          boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        if (kDebugMode) print('Export error: RenderRepaintBoundary not found.');
        return false;
      }

      final double actualWidth = boundary.size.width;
      final double pixelRatio = targetWidth / actualWidth;

      final ui.Image capturedImage = await boundary.toImage(pixelRatio: pixelRatio);

      // Force exact pixel dimensions to avoid off-by-1 floating point rounding errors (e.g., 2064x2753)
      ui.Image finalImage = capturedImage;
      if (capturedImage.width != targetWidth || capturedImage.height != targetHeight) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(
          recorder,
          Rect.fromLTWH(0, 0, targetWidth.toDouble(), targetHeight.toDouble()),
        );
        final src = Rect.fromLTWH(
          0,
          0,
          capturedImage.width.toDouble(),
          capturedImage.height.toDouble(),
        );
        final dst = Rect.fromLTWH(
          0,
          0,
          targetWidth.toDouble(),
          targetHeight.toDouble(),
        );
        canvas.drawImageRect(
          capturedImage,
          src,
          dst,
          Paint()..filterQuality = FilterQuality.high,
        );
        final picture = recorder.endRecording();
        finalImage = await picture.toImage(targetWidth, targetHeight);
      }

      final ByteData? byteData = await finalImage.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        if (kDebugMode) print('Export error: Failed to get byteData.');
        return false;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final FileSaveLocation? saveLocation = await getSaveLocation(
        suggestedName: defaultFileName.endsWith('.png') ? defaultFileName : '$defaultFileName.png',
        acceptedTypeGroups: [
          const XTypeGroup(
            label: 'PNG Image',
            extensions: ['png'],
          ),
        ],
      );

      if (saveLocation == null) {
        // User cancelled the save dialog
        return false;
      }

      final XFile xFile = XFile.fromData(
        pngBytes,
        mimeType: 'image/png',
        name: saveLocation.path,
      );

      await xFile.saveTo(saveLocation.path);
      return true;
    } catch (e, stack) {
      if (kDebugMode) print('Export failed: $e\n$stack');
      return false;
    }
  }
}
