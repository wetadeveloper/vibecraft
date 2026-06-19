import 'dart:ui' show Color;

import '../entities/mood.dart';

/// Deterministic procedural cover generator (MASTER_PLAN §1.6).
///
/// `hash(prompt + mood)` → a stable two-colour gradient + a wave phase. The
/// same input always yields the same cover, with **no** external image. Pure:
/// no framework imports beyond `dart:ui`'s [Color] value type.
class CoverSeed {
  const CoverSeed(this.value);

  /// The opaque seed string persisted on a [Generation].
  final String value;

  /// Build a seed from the user's input. Stable for identical input.
  factory CoverSeed.from(String prompt, Mood mood) {
    final normalized = prompt.trim().toLowerCase();
    return CoverSeed('${mood.id}:${_fnv1a('$normalized|${mood.id}')}');
  }

  int get _hash {
    final colon = value.lastIndexOf(':');
    return int.tryParse(value.substring(colon + 1)) ?? _fnv1a(value);
  }

  /// Two-stop gradient — hue derived from the hash, anchored near the mood's
  /// base hue so covers feel "on-vibe" yet unique per prompt.
  List<Color> get gradient {
    final h = _hash;
    final base = _moodBaseHue(Mood.fromId(value.split(':').first));
    final hue1 = (base + (h % 40) - 20) % 360;
    final hue2 = (hue1 + 24 + (h >> 8) % 36) % 360;
    return [
      _hsl(hue1.toDouble(), 0.52, 0.30),
      _hsl(hue2.toDouble(), 0.58, 0.52),
    ];
  }

  /// 0..1 phase offset so each cover's painted wave starts differently.
  double get wavePhase => (_hash % 1000) / 1000.0;

  static double _moodBaseHue(Mood mood) => switch (mood) {
    Mood.chill => 200, // teal-blue
    Mood.energetic => 14, // coral-red
    Mood.lofi => 268, // indigo (cover art only — never used as a brand colour)
    Mood.epic => 38, // amber-gold
    Mood.romantic => 338, // rose
  };

  /// FNV-1a 32-bit — small, stable, dependency-free hash.
  static int _fnv1a(String input) {
    var hash = 0x811c9dc5;
    for (final code in input.codeUnits) {
      hash ^= code;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash;
  }

  static Color _hsl(double h, double s, double l) {
    final c = (1 - (2 * l - 1).abs()) * s;
    final x = c * (1 - ((h / 60) % 2 - 1).abs());
    final m = l - c / 2;
    final (r, g, b) = switch (h) {
      < 60 => (c, x, 0.0),
      < 120 => (x, c, 0.0),
      < 180 => (0.0, c, x),
      < 240 => (0.0, x, c),
      < 300 => (x, 0.0, c),
      _ => (c, 0.0, x),
    };
    return Color.fromARGB(
      255,
      ((r + m) * 255).round(),
      ((g + m) * 255).round(),
      ((b + m) * 255).round(),
    );
  }
}
