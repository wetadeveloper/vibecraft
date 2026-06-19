import 'package:flutter/material.dart';

/// Centralized color definitions — vibecraft brand.
///
/// Dark-first, "spark" accent identity. The signature look is a warm
/// coral→rose energy ("spark") over a deep, near-black studio canvas, with a
/// cool cyan used inside the vibe-spectrum waveform for contrast.
///
/// Change [primarySeed] to update the entire Material palette.
class AppColors {
  AppColors._();

  // ── Brand (seed) ─────────────────────────────────────────
  /// Signature "spark" accent.
  static const Color primarySeed = Color(0xFFFF6A3D);

  // ── Spark gradient (brand hero / CTA / waveform) ─────────
  static const Color sparkStart = Color(0xFFFF8A3D); // amber-coral
  static const Color sparkMid = Color(0xFFFF5A4E); // coral
  static const Color sparkEnd = Color(0xFFFF3D77); // rose
  static const Color waveCool = Color(0xFF2DD4DE); // cyan accent in spectrum

  /// Ordered stops for the vibe-spectrum gradient (cool → warm).
  static const List<Color> spectrum = [
    waveCool,
    sparkStart,
    sparkMid,
    sparkEnd,
  ];

  // ── Semantic ─────────────────────────────────────────────
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ── Neutral ──────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // ── Backgrounds ──────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFFAFAFA);
  /// Deep, slightly warm studio black.
  static const Color backgroundDark = Color(0xFF0B0B11);
  static const Color surfaceDark = Color(0xFF16161F);

  // ── Gradient ─────────────────────────────────────────────
  /// Primary brand gradient (the "spark").
  static LinearGradient primaryGradient({
    AlignmentGeometry begin = Alignment.topLeft,
    AlignmentGeometry end = Alignment.bottomRight,
  }) => LinearGradient(
    begin: begin,
    end: end,
    colors: const [sparkStart, sparkMid, sparkEnd],
  );
}
