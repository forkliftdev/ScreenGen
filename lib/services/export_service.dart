import 'dart:ui' as ui;
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class ExportService {
  /// Captures the RepaintBoundary specified by [boundaryKey] and scales it to match target dimensions.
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

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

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
