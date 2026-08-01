import 'package:flutter/material.dart';

class ColorUtils {
  /// Parses a hex string like "#1E1B4B", "1E1B4B", "#FFF", etc., returning a valid Color.
  static Color parseHex(String hexString, {Color fallback = Colors.deepPurple}) {
    String cleanHex = hexString.replaceAll('#', '').trim();
    if (cleanHex.length == 3) {
      cleanHex = cleanHex.split('').map((c) => '$c$c').join();
    }
    if (cleanHex.length == 6) {
      cleanHex = 'FF$cleanHex';
    }
    if (cleanHex.length != 8) {
      return fallback;
    }
    final intValue = int.tryParse(cleanHex, radix: 16);
    if (intValue == null) return fallback;
    return Color(intValue);
  }

  /// Converts a Color object to a uppercase hex string `#RRGGBB` or `#AARRGGBB`.
  static String toHex(Color color, {bool includeAlpha = false}) {
    final argb = color.toARGB32();
    if (includeAlpha) {
      return '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';
    } else {
      final rgb = argb & 0x00FFFFFF;
      return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
    }
  }

  /// Curated color palettes with matching hex codes for quick gradient generation.
  static const List<Map<String, dynamic>> presetPalettes = [
    {
      'name': 'Midnight Indigo',
      'colors': ['#0F172A', '#1E1B4B', '#4338CA'],
      'angle': 135.0,
    },
    {
      'name': 'Cyber Neon',
      'colors': ['#18002E', '#490066', '#FF007A'],
      'angle': 45.0,
    },
    {
      'name': 'Sunset Glow',
      'colors': ['#2E1065', '#7E22CE', '#E11D48', '#F59E0B'],
      'angle': 90.0,
    },
    {
      'name': 'Ocean Depth',
      'colors': ['#042F2E', '#0D9488', '#06B6D4'],
      'angle': 160.0,
    },
    {
      'name': 'Obsidian Dark',
      'colors': ['#09090B', '#18181B', '#27272A'],
      'angle': 180.0,
    },
    {
      'name': 'Soft Rose Gold',
      'colors': ['#31121F', '#831843', '#BE185D', '#F472B6'],
      'angle': 120.0,
    },
    {
      'name': 'Emerald Forest',
      'colors': ['#022C22', '#065F46', '#10B981'],
      'angle': 45.0,
    },
    {
      'name': 'Clean Slate Light',
      'colors': ['#F1F5F9', '#E2E8F0', '#CBD5E1'],
      'angle': 90.0,
    },
  ];
}
