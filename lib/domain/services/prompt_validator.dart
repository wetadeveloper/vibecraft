/// Pure validation for the generation prompt (MASTER_PLAN §1.5).
class PromptValidator {
  PromptValidator._();

  static const int minLength = 3;

  /// Returns `true` when the prompt is acceptable for generation.
  static bool isValid(String prompt) => prompt.trim().length >= minLength;
}
