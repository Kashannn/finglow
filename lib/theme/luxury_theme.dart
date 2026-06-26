import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LuxuryColors {
  // --- Light theme palette ---
  static const Color primaryBg = Color(0xFFF4F6FB);     // Soft cool white app background
  static const Color cardBg = Color(0xFFFFFFFF);        // Clean white cards
  static const Color surfaceAlt = Color(0xFFEDF0F6);    // Light inset surface (avatars, toggles, keypad)
  static const Color accentGold = Color(0xFFB7891B);    // Deep readable gold for text/icons on white
  static const Color accentGoldBright = Color(0xFFD4AF37); // Bright gold for gradients & glows
  static const Color trendUp = Color(0xFF059669);       // Emerald (readable on white)
  static const Color trendDown = Color(0xFFDC2626);     // Red (readable on white)
  static const Color borderGray = Color(0xFFE2E7F0);    // Light hairline borders & dividers
  static const Color textPrimary = Color(0xFF0E1626);   // Near-black primary text
  static const Color textSecondary = Color(0xFF6B7686); // Muted gray secondary text
  static const Color onAccent = Color(0xFF1A1404);      // Dark text/icons that sit on gold buttons
  static const Color neonGlow = Color(0x1AB7891B);
}

class LuxuryShadows {
  // Soft elevation for cards on the light background.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x141B2A4A), blurRadius: 20.0, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x0A000000), blurRadius: 2.0, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x0F1B2A4A), blurRadius: 12.0, offset: Offset(0, 4)),
  ];
}

class LuxuryGradients {
  static const LinearGradient goldMesh = LinearGradient(
    colors: [
      Color(0xFFFCF6E6), // Warm champagne cream
      Color(0xFFFFFFFF), // White
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardMesh = LinearGradient(
    colors: [
      Color(0xFFFFFFFF), // White
      Color(0xFFF1F4FA), // Cool light slate
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldButton = LinearGradient(
    colors: [
      Color(0xFFE6C667), // Medina Gold Highlight
      Color(0xFFC09B25), // Medina Gold Shadow
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient trendUpButton = LinearGradient(
    colors: [
      Color(0xFF34D399), // Bright Emerald
      Color(0xFF059669), // Emerald Shadow
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class LuxuryTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: LuxuryColors.accentGold,
      scaffoldBackgroundColor: LuxuryColors.primaryBg,
      cardColor: LuxuryColors.cardBg,
      colorScheme: const ColorScheme.light(
        primary: LuxuryColors.accentGold,
        secondary: LuxuryColors.accentGold,
        surface: LuxuryColors.cardBg,
        onSurface: LuxuryColors.textPrimary,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.spaceGrotesk(
          color: LuxuryColors.textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        headlineLarge: GoogleFonts.spaceGrotesk(
          color: LuxuryColors.textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          color: LuxuryColors.textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.2,
        ),
        bodyLarge: GoogleFonts.outfit(
          color: LuxuryColors.textPrimary,
          letterSpacing: 0.1,
        ),
        bodyMedium: GoogleFonts.outfit(
          color: LuxuryColors.textSecondary,
          letterSpacing: 0.1,
        ),
        labelLarge: GoogleFonts.outfit(
          color: LuxuryColors.textSecondary,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  // Common styles
  static TextStyle headlineStyle({double size = 24, FontWeight weight = FontWeight.bold, Color color = LuxuryColors.textPrimary, double tracking = -0.3}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: tracking,
    );
  }

  static TextStyle dataStyle({double size = 16, FontWeight weight = FontWeight.bold, Color color = LuxuryColors.textPrimary, double tracking = -0.2}) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: tracking,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  static TextStyle bodyStyle({double size = 14, FontWeight weight = FontWeight.normal, Color color = LuxuryColors.textPrimary, double tracking = 0.1}) {
    return GoogleFonts.outfit(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: tracking,
    );
  }

  static TextStyle labelStyle({double size = 12, FontWeight weight = FontWeight.normal, Color color = LuxuryColors.textSecondary, double tracking = 0.8}) {
    return GoogleFonts.outfit(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: tracking,
    );
  }

  static TextStyle tickerStyle({double size = 14, FontWeight weight = FontWeight.bold, Color color = LuxuryColors.textPrimary, double tracking = 0.4}) {
    return GoogleFonts.firaCode(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: tracking,
    );
  }
}
