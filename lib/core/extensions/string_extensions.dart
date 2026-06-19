/// Reusable String extensions.
extension StringX on String {
  /// "hello world" → "Hello World"
  String get toTitleCase => split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
      .join(' ');

  /// "hello world" → "Hello world"
  String get toSentenceCase =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1).toLowerCase()}';

  /// Capitalises the first letter only.
  String get capitalizeFirst =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Returns true when the string is non-empty after trimming.
  bool get isNotBlank => trim().isNotEmpty;

  /// Returns true when the string is a valid email address.
  bool get isValidEmail =>
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(this);

  /// At least 8 chars, one uppercase letter, one digit.
  bool get isStrongPassword =>
      length >= 8 && contains(RegExp(r'[A-Z]')) && contains(RegExp(r'[0-9]'));

  /// Truncates to [maxLength] with trailing ellipsis.
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}…';
  }
}

/// Nullable String helpers.
extension NullableStringX on String? {
  bool get isNullOrEmpty => this == null || this!.trim().isEmpty;
  String get orEmpty => this ?? '';
}
