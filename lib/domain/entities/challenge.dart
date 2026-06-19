import 'package:equatable/equatable.dart';

import 'mood.dart';

/// The "theme of the day" (K15.1), read from `challenges/{YYYY-MM-DD}`.
///
/// Title and prompt are stored per-locale (`{tr, en}`) so the same doc serves
/// both languages; the UI resolves them against the active locale via [title] /
/// [prompt]. Tapping the Home card preloads [prompt] into the composer.
class Challenge extends Equatable {
  const Challenge({
    required this.date,
    required this.theme,
    required this.mood,
    required this.titleByLocale,
    required this.promptByLocale,
  });

  /// The UTC calendar day this challenge belongs to (YYYY-MM-DD).
  final String date;

  /// Stable theme key (never localized) — handy for analytics / dedupe.
  final String theme;

  final Mood mood;
  final Map<String, String> titleByLocale;
  final Map<String, String> promptByLocale;

  /// Localized card heading, falling back to English then any value.
  String title(String locale) => _resolve(titleByLocale, locale);

  /// Localized composer prompt, falling back to English then any value.
  String prompt(String locale) => _resolve(promptByLocale, locale);

  static String _resolve(Map<String, String> m, String locale) =>
      m[locale] ?? m['en'] ?? (m.isEmpty ? '' : m.values.first);

  @override
  List<Object?> get props => [date, theme, mood, titleByLocale, promptByLocale];
}
