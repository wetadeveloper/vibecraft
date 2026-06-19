import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:vibecraft/domain/entities/mood.dart';
import 'package:vibecraft/domain/services/cover_seed.dart';

void main() {
  group('CoverSeed.from', () {
    test('is deterministic — same input yields the same seed and outputs', () {
      final a = CoverSeed.from('sunset drive', Mood.energetic);
      final b = CoverSeed.from('sunset drive', Mood.energetic);

      expect(a.value, b.value);
      expect(a.gradient, b.gradient);
      expect(a.wavePhase, b.wavePhase);
    });

    test('normalizes case and surrounding whitespace', () {
      final a = CoverSeed.from('Lofi Beats', Mood.lofi);
      final b = CoverSeed.from('  lofi beats  ', Mood.lofi);

      expect(a.value, b.value);
      expect(a.gradient, b.gradient);
    });

    test('different prompts produce different seeds and gradients', () {
      final a = CoverSeed.from('rainy night', Mood.chill);
      final b = CoverSeed.from('summer festival', Mood.chill);

      expect(a.value, isNot(b.value));
      expect(a.gradient, isNot(b.gradient));
    });

    test('same prompt under different moods produces different seeds', () {
      final chill = CoverSeed.from('open road', Mood.chill);
      final epic = CoverSeed.from('open road', Mood.epic);

      expect(chill.value, isNot(epic.value));
      expect(chill.value, startsWith('${Mood.chill.id}:'));
      expect(epic.value, startsWith('${Mood.epic.id}:'));
    });
  });

  group('CoverSeed outputs', () {
    test('gradient has two fully opaque colours', () {
      final seed = CoverSeed.from('midnight', Mood.romantic);

      expect(seed.gradient, hasLength(2));
      for (final Color c in seed.gradient) {
        expect(c.a, 1.0); // alpha normalized 0..1
      }
    });

    test('wavePhase stays within [0, 1)', () {
      for (final prompt in ['a', 'beat', 'long winding prompt text', 'zzz']) {
        for (final mood in Mood.values) {
          final phase = CoverSeed.from(prompt, mood).wavePhase;
          expect(phase, inInclusiveRange(0.0, 1.0));
          expect(phase, lessThan(1.0));
        }
      }
    });

    test('the persisted value round-trips back into a usable seed', () {
      final original = CoverSeed.from('echoes', Mood.epic);
      final restored = CoverSeed(original.value);

      expect(restored.gradient, original.gradient);
      expect(restored.wavePhase, original.wavePhase);
    });
  });
}
