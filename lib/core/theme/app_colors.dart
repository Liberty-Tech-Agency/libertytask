import 'package:flutter/material.dart';

/// LibertyTask Color System
/// Based on the UX Specification & Liberty Tech UI Requirements
/// Dark theme with Cyan/Violet/Emerald accents
class AppColors {
  AppColors._();

  // ============== Background Colors ==============
  static const Color bgPrimary = Color(0xFF020617);      // Slate 950 - Main app background
  static const Color bgSecondary = Color(0xFF0f172a);    // Slate 900 - Section backgrounds
  static const Color bgElevated = Color(0xFF1e293b);     // Slate 800 - Cards, elevated surfaces
  static const Color bgGradientEnd = Color(0xFF0f0d1d); // Indigo 950 - Gradient end (purple undertone)

  // ============== Primary Accent (Cyan-Blue) ==============
  static const Color cyan300 = Color(0xFF67e8f9);  // Text accents, glows
  static const Color cyan400 = Color(0xFF22d3ee);  // Hover states
  static const Color cyan500 = Color(0xFF06b6d4);  // Primary brand, gradients
  static const Color blue300 = Color(0xFF93c5fd);  // Text gradients
  static const Color blue500 = Color(0xFF3b82f6);  // Hover states
  static const Color blue600 = Color(0xFF2563eb);  // Gradient end

  // ============== Secondary Accent (Violet-Purple) ==============
  static const Color violet300 = Color(0xFFc4b5fd); // Text gradients
  static const Color violet400 = Color(0xFFa78bfa); // Light accents
  static const Color violet500 = Color(0xFF8b5cf6); // Secondary elements
  static const Color purple600 = Color(0xFF9333ea); // Gradient end

  // ============== Tertiary Accent (Emerald-Green) ==============
  static const Color emerald400 = Color(0xFF34d399); // Success indicators
  static const Color emerald500 = Color(0xFF10b981); // Complete actions
  static const Color green600 = Color(0xFF16a34a);   // Gradient end

  // ============== Status Colors ==============
  static const Color amber400 = Color(0xFFfbbf24);  // Medium urgency
  static const Color amber500 = Color(0xFFf59e0b);  // Medium urgency backgrounds
  static const Color rose400 = Color(0xFFfb7185);   // High urgency, delete
  static const Color rose500 = Color(0xFFf43f5e);   // High urgency backgrounds

  // ============== Text Colors ==============
  static const Color textPrimary = Color(0xFFF2F2F2);   // White 95% - Headings, important text
  static const Color textSecondary = Color(0xFFcbd5e1); // Slate 300 - Body text
  static const Color textMuted = Color(0xFF94a3b8);     // Slate 400 - Secondary, placeholders
  static const Color textDisabled = Color(0xFF64748b);  // Slate 500 - Disabled states

  // ============== Slate Scale (for various UI elements) ==============
  static const Color slate300 = Color(0xFFcbd5e1);
  static const Color slate400 = Color(0xFF94a3b8);
  static const Color slate500 = Color(0xFF64748b);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1e293b);

  // ============== Border Colors ==============
  static Color get borderDefault => const Color(0x14FFFFFF);  // White 8%
  static Color get borderHover => const Color(0x26FFFFFF);    // White 15%
  static Color get borderFocus => const Color(0x8006b6d4);    // Cyan 500 at 50%
  static Color get borderActive => const Color(0x9922d3ee);   // Cyan 400 at 60%

  // ============== Surface Colors (with opacity) ==============
  static Color get surfaceWhite2 => const Color(0x05FFFFFF);   // White 2%
  static Color get surfaceWhite4 => const Color(0x0AFFFFFF);   // White 4%
  static Color get surfaceWhite5 => const Color(0x0DFFFFFF);   // White 5%
  static Color get surfaceWhite8 => const Color(0x14FFFFFF);   // White 8%
  static Color get surfaceWhite10 => const Color(0x1AFFFFFF);  // White 10%
  static Color get surfaceWhite20 => const Color(0x33FFFFFF);  // White 20%

  // ============== Gradient Definitions ==============
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgPrimary, bgSecondary, bgGradientEnd],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient cyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cyan500, blue600],
  );

  static const LinearGradient violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [violet500, purple600],
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emerald500, green600],
  );

  // Planning mode header gradient overlay
  static const LinearGradient planningModeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x0D8b5cf6), // Violet 500 at 5%
      Color(0x00000000), // Transparent
    ],
  );

  // ============== Urgency Colors ==============
  static Color getUrgencyColor(int level) {
    switch (level) {
      case 2: // High
        return rose400;
      case 1: // Medium
        return amber400;
      default: // Low
        return slate500;
    }
  }

  static Color getUrgencyBackgroundColor(int level) {
    switch (level) {
      case 2: // High - Rose 500 at 20%
        return const Color(0x33f43f5e);
      case 1: // Medium - Amber 500 at 15%
        return const Color(0x26f59e0b);
      default: // Low
        return Colors.transparent;
    }
  }

  static Color getUrgencyBorderColor(int level) {
    switch (level) {
      case 2: // High - Rose 500 at 40%
        return const Color(0x66f43f5e);
      case 1: // Medium - Amber 500 at 30%
        return const Color(0x4Df59e0b);
      default: // Low
        return Colors.transparent;
    }
  }

  // ============== Glow Colors ==============
  static const Color cyanGlow = Color(0x4D06b6d4);      // Cyan 500 at 30%
  static const Color emeraldGlow = Color(0x4D10b981);   // Emerald 500 at 30%
  static const Color roseGlow = Color(0x66fb7185);      // Rose 400 at 40%
  static const Color amberGlow = Color(0x40fbbf24);     // Amber 400 at 25%

  // ============== Backdrop Colors ==============
  static const Color backdropColor = Color(0x80000000);  // Black 50%

  // ============== Grid Pattern ==============
  static const Color gridLineColor = Color(0x331e293b);  // Slate 800 at 20%

  // ============== Project Header Colors ==============
  // Each project has a unique accent color for its header
  static const Map<String, ProjectHeaderColors> projectColors = {
    'liberty-tech': ProjectHeaderColors(
      background: Color(0xFF0c4a6e), // Sky 900
      text: Color(0xFFe0f2fe),       // Sky 100
      accent: Color(0xFF0ea5e9),     // Sky 500
    ),
    'spec-liberty': ProjectHeaderColors(
      background: Color(0xFF581c87), // Purple 900
      text: Color(0xFFf3e8ff),       // Purple 100
      accent: Color(0xFFa855f7),     // Purple 500
    ),
    'liberty-syria': ProjectHeaderColors(
      background: Color(0xFF064e3b), // Emerald 900
      text: Color(0xFFd1fae5),       // Emerald 100
      accent: Color(0xFF10b981),     // Emerald 500
    ),
    'clients': ProjectHeaderColors(
      background: Color(0xFF881337), // Rose 900
      text: Color(0xFFffe4e6),       // Rose 100
      accent: Color(0xFFf43f5e),     // Rose 500
    ),
    'personal': ProjectHeaderColors(
      background: Color(0xFF78350f), // Amber 900
      text: Color(0xFFfef3c7),       // Amber 100
      accent: Color(0xFFf59e0b),     // Amber 500
    ),
    'go-to-qatar': ProjectHeaderColors(
      background: Color(0xFF134e4a), // Teal 900
      text: Color(0xFFccfbf1),       // Teal 100
      accent: Color(0xFF14b8a6),     // Teal 500
    ),
  };

  // Get project colors by ID with fallback
  static ProjectHeaderColors getProjectColors(String projectId) {
    return projectColors[projectId] ?? const ProjectHeaderColors(
      background: Color(0xFF1e293b), // Slate 800
      text: Color(0xFFF2F2F2),       // White
      accent: Color(0xFF64748b),     // Slate 500
    );
  }

  // ============== Color Derivation Utilities ==============

  /// Generate header colors from an accent color
  static ProjectHeaderColors generateHeaderColors(Color accentColor) {
    final hsl = HSLColor.fromColor(accentColor);
    return ProjectHeaderColors(
      background: hsl.withLightness(0.18).withSaturation((hsl.saturation * 0.8).clamp(0.0, 1.0)).toColor(),
      text: hsl.withLightness(0.92).withSaturation((hsl.saturation * 0.3).clamp(0.0, 1.0)).toColor(),
      accent: accentColor,
    );
  }

  /// Derive lighter subcategory colors from parent project color
  static ProjectHeaderColors deriveSubcategoryColors(Color parentAccent) {
    final hsl = HSLColor.fromColor(parentAccent);
    final lighterAccent = hsl.withLightness((hsl.lightness + 0.1).clamp(0.0, 0.85)).toColor();
    return ProjectHeaderColors(
      background: hsl.withLightness(0.25).withSaturation((hsl.saturation * 0.7).clamp(0.0, 1.0)).toColor(),
      text: hsl.withLightness(0.90).withSaturation((hsl.saturation * 0.3).clamp(0.0, 1.0)).toColor(),
      accent: lighterAccent,
    );
  }

  /// Predefined color palette for color picker
  static const List<Color> colorPalette = [
    Color(0xFF0ea5e9), // Sky 500
    Color(0xFFa855f7), // Purple 500
    Color(0xFF10b981), // Emerald 500
    Color(0xFFf43f5e), // Rose 500
    Color(0xFFf59e0b), // Amber 500
    Color(0xFF14b8a6), // Teal 500
    Color(0xFF6366f1), // Indigo 500
    Color(0xFFec4899), // Pink 500
  ];
}

/// Project header color scheme
class ProjectHeaderColors {
  final Color background;
  final Color text;
  final Color accent;

  const ProjectHeaderColors({
    required this.background,
    required this.text,
    required this.accent,
  });
}
