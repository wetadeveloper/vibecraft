import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'vibe_colors.dart';

/// Material 3 theme engine for vibecraft.
///
/// Colours come from the semantic [VibeColors] tokens (light + dark), mirrored
/// from `docs/design/design-system.html`. Typography pairs **Bricolage
/// Grotesque** (display / headlines) with **Hanken Grotesk** (body) — both with
/// full Turkish glyph support.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(VibeColors.light, Brightness.light);
  static ThemeData get dark => _build(VibeColors.dark, Brightness.dark);

  static ThemeData _build(VibeColors v, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: v.primary,
          brightness: brightness,
        ).copyWith(
          primary: v.primary,
          onPrimary: v.onPrimary,
          surface: v.surface,
          onSurface: v.text,
          error: v.danger,
          outline: v.border,
          outlineVariant: v.border,
        );

    final baseText = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    // Hanken Grotesk for body/UI text; Bricolage Grotesque for display levels.
    final text = GoogleFonts.hankenGroteskTextTheme(baseText).apply(
      bodyColor: v.text,
      displayColor: v.text,
    );
    final display = GoogleFonts.bricolageGrotesqueTextTheme(baseText).apply(
      bodyColor: v.text,
      displayColor: v.text,
    );
    final textTheme = text.copyWith(
      displayLarge: display.displayLarge?.copyWith(letterSpacing: -1),
      displayMedium: display.displayMedium?.copyWith(letterSpacing: -0.8),
      displaySmall: display.displaySmall?.copyWith(letterSpacing: -0.6),
      headlineLarge: display.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
      ),
      headlineMedium: display.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineSmall: display.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: display.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: v.bg,
      textTheme: textTheme,
      extensions: [v],

      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: v.bg,
        foregroundColor: v.text,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.bricolageGrotesque(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: v.text,
        ),
      ),

      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: v.border),
        ),
        color: v.surface,
        surfaceTintColor: Colors.transparent,
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: v.primary,
          foregroundColor: v.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.hankenGrotesk(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: v.text,
          side: BorderSide(color: v.border),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.hankenGrotesk(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: v.primary),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: EdgeInsets.zero,
        hintStyle: GoogleFonts.hankenGrotesk(
          fontSize: 16,
          color: v.textMuted,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: v.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: v.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),

      dividerTheme: DividerThemeData(color: v.border, thickness: 1),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
