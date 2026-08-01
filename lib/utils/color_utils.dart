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

  /// Curated color palettes matching the 9 Free Themes & Premium Themes from the Theme Catalog.
  static const List<Map<String, dynamic>> presetPalettes = [
    // --- 9 FREE GAME THEMES ---
    {
      'name': 'Daily FlexWord (Free)',
      'colors': ['#0D0F14', '#007ACC', '#FFC72C', '#FFA500'],
      'angle': 135.0,
    },
    {
      'name': 'FlexPlay (Free)',
      'colors': ['#0D0F14', '#B87333', '#94A3B8', '#64748B'],
      'angle': 135.0,
    },
    {
      'name': 'FlexBard (Free)',
      'colors': ['#0D0F14', '#2D6B6B', '#E0B830', '#A88510'],
      'angle': 135.0,
    },
    {
      'name': 'FlexArena (Free)',
      'colors': ['#0D0F14', '#E07040', '#EAC97E', '#C4943A'],
      'angle': 135.0,
    },
    {
      'name': 'FlexStarter (Free)',
      'colors': ['#0D0F14', '#2AAFA0', '#F97316', '#C2410C'],
      'angle': 135.0,
    },
    {
      'name': 'FlexHint (Free)',
      'colors': ['#0D0F14', '#6E7F63', '#E8C170', '#A9762D'],
      'angle': 135.0,
    },
    {
      'name': 'Dusk (Colorblind Safe - Free)',
      'colors': ['#0D0F14', '#785EF0', '#FE6100', '#C74C00'],
      'angle': 135.0,
    },
    {
      'name': 'deLUX(e) (Free)',
      'colors': ['#0D0F14', '#427F3B', '#D1851E', '#895A45'],
      'angle': 135.0,
    },
    {
      'name': 'Gloam (Free)',
      'colors': ['#0D0F14', '#4A7A96', '#EE8695', '#E64C63'],
      'angle': 135.0,
    },

    // --- PREMIUM THEMES ---
    {
      'name': 'Midnight (Premium)',
      'colors': ['#0D0F14', '#818CF8', '#C084FC', '#9333EA'],
      'angle': 135.0,
    },
    {
      'name': 'Glacier (Premium)',
      'colors': ['#0D0F14', '#BAE6FD', '#38BDF8', '#0284C7'],
      'angle': 135.0,
    },
    {
      'name': 'Neon Chalk (Premium)',
      'colors': ['#0D0F14', '#DB2777', '#22D3EE', '#0891B2'],
      'angle': 135.0,
    },
    {
      'name': 'Chalk Neon (Premium)',
      'colors': ['#0D0F14', '#0891B2', '#F472B6', '#DB2777'],
      'angle': 135.0,
    },
    {
      'name': 'Lavender (Premium)',
      'colors': ['#0D0F14', '#8B5CF6', '#FFC943', '#EAB308'],
      'angle': 135.0,
    },
    {
      'name': 'Red (Premium)',
      'colors': ['#0D0F14', '#EF4444', '#FFD040', '#FFA500'],
      'angle': 135.0,
    },
    {
      'name': 'Slate (Premium)',
      'colors': ['#0D0F14', '#94A3B8', '#FBBF24', '#B45309'],
      'angle': 135.0,
    },
    {
      'name': 'Ember (Premium)',
      'colors': ['#0D0F14', '#C2410C', '#FDBA74', '#F97316'],
      'angle': 135.0,
    },
  ];
}
