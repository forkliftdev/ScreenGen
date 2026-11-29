import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../models/saved_template.dart';
import '../models/screenshot_config.dart';

class TemplateService {
  static const String _fileName = 'saved_templates.json';

  static Future<File> _getLocalFile() async {
    final directory = await getApplicationSupportDirectory();
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return File('${directory.path}/$_fileName');
  }

  /// Loads custom saved templates from disk.
  static Future<List<SavedTemplate>> loadSavedTemplates() async {
    try {
      final file = await _getLocalFile();
      if (!await file.exists()) {
        return [];
      }
      final contents = await file.readAsString();
      if (contents.trim().isEmpty) return [];

      final List<dynamic> jsonList = json.decode(contents);
      return jsonList.map((map) => SavedTemplate.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Saves a new custom template to disk.
  static Future<bool> saveTemplate(SavedTemplate template) async {
    try {
      final templates = await loadSavedTemplates();
      templates.removeWhere((t) => t.id == template.id);
      templates.insert(0, template);

      final file = await _getLocalFile();
      final jsonString = json.encode(templates.map((t) => t.toMap()).toList());
      await file.writeAsString(jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Deletes a saved template by id.
  static Future<bool> deleteTemplate(String id) async {
    try {
      final templates = await loadSavedTemplates();
      templates.removeWhere((t) => t.id == id);

      final file = await _getLocalFile();
      final jsonString = json.encode(templates.map((t) => t.toMap()).toList());
      await file.writeAsString(jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Converts a [ScreenshotConfig] into a [SavedTemplate].
  static SavedTemplate configToTemplate(ScreenshotConfig config, String name) {
    int getAlignIndex(TextAlign align) {
      switch (align) {
        case TextAlign.left:
          return 0;
        case TextAlign.right:
          return 2;
        case TextAlign.center:
        default:
          return 1;
      }
    }

    return SavedTemplate(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      createdAt: DateTime.now(),
      hexColors: List.from(config.hexColors),
      gradientType: config.gradientType.name,
      gradientAngle: config.gradientAngle,
      gradientOffsetY: config.gradientOffsetY,
      headlineFontFamily: config.headlineFontFamily,
      headlineFontSize: config.headlineFontSize,
      headlineColorHex: config.headlineColorHex,
      headlineAlignmentIndex: getAlignIndex(config.headlineAlignment),
      headlineOffsetX: config.headlineOffsetX,
      headlineOffsetY: config.headlineOffsetY,
      subheadFontFamily: config.subheadFontFamily,
      subheadFontSize: config.subheadFontSize,
      subheadColorHex: config.subheadColorHex,
      subheadAlignmentIndex: getAlignIndex(config.subheadAlignment),
      subheadOffsetX: config.subheadOffsetX,
      subheadOffsetY: config.subheadOffsetY,
      showBadge: config.showBadge,
      badgeText: config.badgeText,
      badgeBgHex: config.badgeBgHex,
      badgeTextColorHex: config.badgeTextColorHex,
      frameCornerRadius: config.frameCornerRadius,
      frameShadowBlur: config.frameShadowBlur,
      frameShadowOpacity: config.frameShadowOpacity,
      frameShadowOffsetY: config.frameShadowOffsetY,
      frameShadowLightAngle: config.frameShadowLightAngle,
      frameShadowColorHex: config.frameShadowColorHex,
      frameBorderWidth: config.frameBorderWidth,
      frameBorderColorHex: config.frameBorderColorHex,
      imageScale: config.imageScale,
      imageOffsetX: config.imageOffsetX,
      imageOffsetY: config.imageOffsetY,
      cropTopStatusBar: config.cropTopStatusBar,
    );
  }

  /// Applies a [SavedTemplate] onto an existing [ScreenshotConfig] (preserving current image bytes).
  static ScreenshotConfig applyTemplateToConfig(
    SavedTemplate template,
    ScreenshotConfig currentConfig,
  ) {
    TextAlign getTextAlign(int index) {
      switch (index) {
        case 0:
          return TextAlign.left;
        case 2:
          return TextAlign.right;
        case 1:
        default:
          return TextAlign.center;
      }
    }

    GradientType getGradientType(String typeStr) {
      switch (typeStr) {
        case 'radial':
          return GradientType.radial;
        case 'sweep':
          return GradientType.sweep;
        case 'linear':
        default:
          return GradientType.linear;
      }
    }

    return currentConfig.copyWith(
      hexColors: List.from(template.hexColors),
      gradientType: getGradientType(template.gradientType),
      gradientAngle: template.gradientAngle,
      gradientOffsetY: template.gradientOffsetY,
      headlineFontFamily: template.headlineFontFamily,
      headlineFontSize: template.headlineFontSize,
      headlineColorHex: template.headlineColorHex,
      headlineAlignment: getTextAlign(template.headlineAlignmentIndex),
      headlineOffsetX: template.headlineOffsetX,
      headlineOffsetY: template.headlineOffsetY,
      subheadFontFamily: template.subheadFontFamily,
      subheadFontSize: template.subheadFontSize,
      subheadColorHex: template.subheadColorHex,
      subheadAlignment: getTextAlign(template.subheadAlignmentIndex),
      subheadOffsetX: template.subheadOffsetX,
      subheadOffsetY: template.subheadOffsetY,
      showBadge: template.showBadge,
      badgeText: template.badgeText,
      badgeBgHex: template.badgeBgHex,
      badgeTextColorHex: template.badgeTextColorHex,
      frameCornerRadius: template.frameCornerRadius,
      frameShadowBlur: template.frameShadowBlur,
      frameShadowOpacity: template.frameShadowOpacity,
      frameShadowOffsetY: template.frameShadowOffsetY,
      frameShadowLightAngle: template.frameShadowLightAngle,
      frameShadowColorHex: template.frameShadowColorHex,
      frameBorderWidth: template.frameBorderWidth,
      frameBorderColorHex: template.frameBorderColorHex,
      imageScale: template.imageScale,
      imageOffsetX: template.imageOffsetX,
      imageOffsetY: template.imageOffsetY,
      cropTopStatusBar: template.cropTopStatusBar,
    );
  }
}
