import '../../domain/entities/mood.dart';
import '../../l10n/app_localizations.dart';

/// UI mapping for [Mood] labels (the enum stays framework-free).
extension MoodLabel on Mood {
  String label(AppLocalizations l10n) => switch (this) {
    Mood.chill => l10n.moodChill,
    Mood.energetic => l10n.moodEnergetic,
    Mood.lofi => l10n.moodLofi,
    Mood.epic => l10n.moodEpic,
    Mood.romantic => l10n.moodRomantic,
  };
}
