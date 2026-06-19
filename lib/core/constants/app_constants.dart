/// API constants.
class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.example.com';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  // Auth endpoints
  static const String loginEndpoint = '/auth/login';
  static const String refreshEndpoint = '/auth/refresh';
  static const String registerEndpoint = '/auth/register';

  // Header keys
  static const String contentType = 'Content-Type';
  static const String authorization = 'Authorization';
  static const String applicationJson = 'application/json';
}

/// SharedPreferences / storage keys.
class StorageConstants {
  StorageConstants._();

  static const String themeMode = 'app_theme_mode';
  static const String languageCode = 'app_language_code';
  static const String onboardingCompleted = 'app_onboarding_completed';
  static const String pushPromptShown = 'app_push_prompt_shown';
}

/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'My App';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
}

/// Durations used across the app.
class AppDurations {
  AppDurations._();

  static const Duration snackBarShort = Duration(seconds: 2);
  static const Duration snackBarLong = Duration(seconds: 4);
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 600);
  static const Duration debounce = Duration(milliseconds: 400);
}

/// Input validation constants.
class ValidationConstants {
  ValidationConstants._();

  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 50;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 50;
}
