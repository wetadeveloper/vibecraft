import 'package:flutter/material.dart';
import 'package:vibecraft/l10n/app_localizations.dart' show AppLocalizations;

import '../theme/vibe_colors.dart';

/// BuildContext shortcuts used frequently across the app.
extension ContextX on BuildContext {
  // ── Theme ────────────────────────────────────────────────

  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Semantic vibecraft design tokens (surfaces, text, borders).
  VibeColors get vibe =>
      Theme.of(this).extension<VibeColors>() ?? VibeColors.light;

  // ── Localization ─────────────────────────────────────────
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  // ── MediaQuery ───────────────────────────────────────────
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  EdgeInsets get padding => MediaQuery.paddingOf(this);
  double get bottomPadding => MediaQuery.paddingOf(this).bottom;
  double get topPadding => MediaQuery.paddingOf(this).top;

  // ── Navigation ───────────────────────────────────────────
  void pop<T>([T? result]) => Navigator.of(this).pop(result);
  Future<T?> push<T>(Widget page) => Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));
  Future<T?> pushReplacement<T>(Widget page) =>
      Navigator.of(this).pushReplacement<T, dynamic>(MaterialPageRoute(builder: (_) => page));

  // ── Focus ────────────────────────────────────────────────
  void hideKeyboard() => FocusScope.of(this).unfocus();
}
