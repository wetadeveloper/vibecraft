import 'package:flutter/material.dart';

/// Semantic design tokens, mirrored 1:1 from `docs/design/design-system.html`.
///
/// These are the **only** source of surface / text / border colours in the app.
/// Widgets read them via `context.vibe` — raw hex is forbidden in UI code.
///
/// The Material [ColorScheme] still carries `primary`/`error`/etc. for stock
/// widgets, but the bespoke vibecraft surfaces (cream cards, warm borders,
/// muted text) don't map cleanly onto ColorScheme, so they live here instead.
@immutable
class VibeColors extends ThemeExtension<VibeColors> {
  const VibeColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.primary,
    required this.onPrimary,
    required this.text,
    required this.textMuted,
    required this.border,
    required this.success,
    required this.danger,
    required this.wave,
  });

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color primary;
  final Color onPrimary;
  final Color text;
  final Color textMuted;
  final Color border;
  final Color success;
  final Color danger;
  final Color wave;

  /// Light theme — warm, editorial cream canvas with a coral "spark".
  ///
  /// [primary] is a deepened coral so **white** [onPrimary] clears WCAG AA on
  /// buttons/badges (the brighter #FF5A2C only reads ~3:1 with white, and dark
  /// text on it felt muddy). [wave] tracks [primary] like the design intends.
  static const VibeColors light = VibeColors(
    bg: Color(0xFFFAF6F0),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFF2EADF),
    primary: Color(0xFFD9430F),
    onPrimary: Color(0xFFFFFFFF),
    text: Color(0xFF211B15),
    textMuted: Color(0xFF6E6256),
    border: Color(0xFFE8DFD2),
    success: Color(0xFF1C8C57),
    danger: Color(0xFFC42E1C),
    wave: Color(0xFFD9430F),
  );

  /// Dark theme — deep warm charcoal (not pure black), brighter spark.
  static const VibeColors dark = VibeColors(
    bg: Color(0xFF17130F),
    surface: Color(0xFF211B16),
    surface2: Color(0xFF2B241D),
    primary: Color(0xFFFF6B3C),
    onPrimary: Color(0xFF1A1107),
    text: Color(0xFFF4EEE6),
    textMuted: Color(0xFFA99C8C),
    border: Color(0xFF372F28),
    success: Color(0xFF34C77B),
    danger: Color(0xFFFF6B5C),
    wave: Color(0xFFFF6B3C),
  );

  /// `color-mix(in oklab, primary X%, surface)` from the design — approximated
  /// with a straight alpha blend over [surface]. Used for the credit badge,
  /// upsell card, etc.
  Color primaryWash(double amount) => Color.alphaBlend(
    primary.withValues(alpha: amount),
    surface,
  );

  Color dangerWash(double amount) => Color.alphaBlend(
    danger.withValues(alpha: amount),
    surface,
  );

  @override
  VibeColors copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? primary,
    Color? onPrimary,
    Color? text,
    Color? textMuted,
    Color? border,
    Color? success,
    Color? danger,
    Color? wave,
  }) {
    return VibeColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      wave: wave ?? this.wave,
    );
  }

  @override
  VibeColors lerp(ThemeExtension<VibeColors>? other, double t) {
    if (other is! VibeColors) return this;
    return VibeColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      text: Color.lerp(text, other.text, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      wave: Color.lerp(wave, other.wave, t)!,
    );
  }
}
