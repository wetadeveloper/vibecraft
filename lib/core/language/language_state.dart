part of 'language_cubit.dart';

class LanguageState extends Equatable {
  final Locale locale;
  final bool isSystemDefault;

  const LanguageState({required this.locale, this.isSystemDefault = false});

  factory LanguageState.initial() {
    final systemLocale = PlatformDispatcher.instance.locale;
    final code = systemLocale.languageCode;
    final fallback = (code == 'tr' || code == 'en') ? Locale(code) : const Locale('en');
    return LanguageState(locale: fallback, isSystemDefault: true);
  }

  /// Returns null when system default is active so MaterialApp picks
  /// the device language automatically.
  Locale? get effectiveLocale => isSystemDefault ? null : locale;

  LanguageState copyWith({Locale? locale, bool? isSystemDefault}) {
    return LanguageState(
      locale: locale ?? this.locale,
      isSystemDefault: isSystemDefault ?? this.isSystemDefault,
    );
  }

  bool get isTurkish => !isSystemDefault && locale.languageCode == 'tr';
  bool get isEnglish => !isSystemDefault && locale.languageCode == 'en';

  @override
  List<Object?> get props => [locale, isSystemDefault];
}
