import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/domain/services/prompt_validator.dart';

void main() {
  group('PromptValidator', () {
    test('rejects an empty prompt', () {
      expect(PromptValidator.isValid(''), isFalse);
    });

    test('rejects whitespace-only prompts', () {
      expect(PromptValidator.isValid('   '), isFalse);
      expect(PromptValidator.isValid('\n\t '), isFalse);
    });

    test('rejects prompts shorter than the minimum after trimming', () {
      expect(PromptValidator.isValid('ab'), isFalse);
      expect(PromptValidator.isValid('  a '), isFalse);
    });

    test('accepts a prompt exactly at the minimum length', () {
      expect(PromptValidator.minLength, 3);
      expect(PromptValidator.isValid('abc'), isTrue);
    });

    test('trims surrounding whitespace before measuring length', () {
      expect(PromptValidator.isValid('   lofi   '), isTrue);
    });

    test('accepts a normal prompt', () {
      expect(PromptValidator.isValid('chill lofi beats for studying'), isTrue);
    });
  });
}
