import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/app_colors.dart';
import 'spectrum_waveform.dart';

/// Two distinct, multi-phase onboarding heroes — a faithful Flutter port of
/// `docs/design/project/Onboarding.dc.html`.
///
/// * [TypingWaveHero] (page 1): a sentence types itself → the letters scatter
///   into glowing particles → they settle into the signature sound spectrum.
/// * [RingPlayHero] (page 2): a generation ring fills → it resolves into a
///   pulsing play button radiating sound rings.
///
/// Both loop forever on their own [AnimationController] and are colour-driven by
/// the brand [AppColors.spectrum] (cool → warm).

// Non-uniform brand gradient stops, mirroring the design's `colorAt()`.
const List<(double, Color)> _spectrumStops = [
  (0.0, AppColors.waveCool),
  (0.42, AppColors.sparkStart),
  (0.72, AppColors.sparkMid),
  (1.0, AppColors.sparkEnd),
];

Color _spectrumAt(double t) {
  t = t.clamp(0.0, 1.0);
  for (var i = 0; i < _spectrumStops.length - 1; i++) {
    final (aPos, aCol) = _spectrumStops[i];
    final (bPos, bCol) = _spectrumStops[i + 1];
    if (t >= aPos && t <= bPos) {
      final span = bPos - aPos;
      final lt = span == 0 ? 0.0 : (t - aPos) / span;
      return Color.lerp(aCol, bCol, lt)!;
    }
  }
  return _spectrumStops.last.$2;
}

/// Soft radial glow disc shared behind the wave / ring.
class _GlowDisc extends StatelessWidget {
  const _GlowDisc({this.size = 240});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.sparkMid.withValues(alpha: 0.42),
            AppColors.waveCool.withValues(alpha: 0.16),
            AppColors.sparkMid.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 0.75],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 1 — type → scatter → wave
// ─────────────────────────────────────────────────────────────────────────────

class TypingWaveHero extends StatefulWidget {
  const TypingWaveHero({super.key});

  @override
  State<TypingWaveHero> createState() => _TypingWaveHeroState();
}

class _TypingWaveHeroState extends State<TypingWaveHero>
    with SingleTickerProviderStateMixin {
  // type 2.6s · scatter 1.0s · wave 2.8s  (= 6.4s loop)
  static const _typeEnd = 2.6 / 6.4;
  static const _scatterEnd = 3.6 / 6.4;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final String phase;
          final double local;
          if (t < _typeEnd) {
            phase = 'type';
            local = t / _typeEnd;
          } else if (t < _scatterEnd) {
            phase = 'scatter';
            local = (t - _typeEnd) / (_scatterEnd - _typeEnd);
          } else {
            phase = 'wave';
            local = (t - _scatterEnd) / (1 - _scatterEnd);
          }

          return Center(
            child: SizedBox(
              width: double.infinity,
              height: 280,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: switch (phase) {
                  'type' => _TypeStage(
                      key: const ValueKey('type'),
                      progress: local,
                      clock: t,
                    ),
                  'scatter' => _ScatterStage(key: const ValueKey('scatter'), progress: local),
                  _ => _WaveStage(key: const ValueKey('wave'), progress: local),
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TypeStage extends StatelessWidget {
  const _TypeStage({super.key, required this.progress, required this.clock});
  final double progress;
  final double clock;

  @override
  Widget build(BuildContext context) {
    final phrase = context.l10n.onbTypePhrase;
    final chars = phrase.characters.toList();
    final n = chars.length;
    final revealed = progress * n; // how many glyphs are in
    final caretOn = (clock * 9).floor().isEven;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          context.l10n.onbTypingLabel.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            height: 1,
            letterSpacing: 2.4,
            fontWeight: FontWeight.w600,
            color: Color(0x66FFFFFF),
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 250),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < n; i++)
                _Glyph(
                  char: chars[i],
                  color: _spectrumAt(n == 1 ? 0 : i / (n - 1)),
                  reveal: (revealed - i).clamp(0.0, 1.0),
                ),
              // Blinking caret.
              Opacity(
                opacity: caretOn ? 1 : 0,
                child: Container(
                  width: 3,
                  height: 24,
                  margin: const EdgeInsets.only(left: 3),
                  decoration: BoxDecoration(
                    color: AppColors.waveCool,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(color: AppColors.waveCool.withValues(alpha: 0.8), blurRadius: 10),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({required this.char, required this.color, required this.reveal});
  final String char;
  final Color color;
  final double reveal;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: reveal,
      child: Transform.translate(
        offset: Offset(0, (1 - reveal) * 7),
        child: Text(
          char == ' ' ? ' ' : char,
          style: TextStyle(
            fontSize: 23,
            height: 1.35,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            color: color,
            shadows: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 12)],
          ),
        ),
      ),
    );
  }
}

class _ScatterStage extends StatelessWidget {
  const _ScatterStage({super.key, required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _ScatterPainter(progress),
    );
  }
}

class _ScatterPainter extends CustomPainter {
  _ScatterPainter(this.progress);
  final double progress;

  double _rand(double s) {
    final x = math.sin(s * 127.1 + 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    const n = 26;
    final startY = size.height * 0.44;
    final left = size.width * 0.12;
    final span = size.width * 0.76;
    for (var i = 0; i < n; i++) {
      // Each particle staggers in, then falls + fades.
      final delay = _rand(i * 2.2) * 0.18;
      final p = ((progress - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (p <= 0) continue;
      final fade = p < 0.18 ? p / 0.18 : (1 - (p - 0.18) / 0.82);
      final dx = (_rand(i * 7.3) - 0.5) * 90;
      final x = left + (i / (n - 1)) * span + dx * p;
      final y = startY + 120 * p * p;
      final col = _spectrumAt(i / (n - 1));
      final radius = (2 + _rand(i * 3.1) * 2.5) * (1 - 0.5 * p);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()
          ..color = col.withValues(alpha: fade.clamp(0.0, 1.0))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4),
      );
    }
  }

  @override
  bool shouldRepaint(_ScatterPainter old) => old.progress != progress;
}

class _WaveStage extends StatelessWidget {
  const _WaveStage({super.key, required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        const _GlowDisc(size: 250),
        Opacity(
          opacity: progress.clamp(0.0, 1.0),
          child: const SizedBox(
            width: 270,
            height: 150,
            child: SpectrumWaveform(intensity: 1.0),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAGE 2 — fill ring → play pulse + sound rings
// ─────────────────────────────────────────────────────────────────────────────

class RingPlayHero extends StatefulWidget {
  const RingPlayHero({super.key});

  @override
  State<RingPlayHero> createState() => _RingPlayHeroState();
}

class _RingPlayHeroState extends State<RingPlayHero>
    with SingleTickerProviderStateMixin {
  // fill 2.7s · play 3.3s  (= 6.0s loop)
  static const _fillEnd = 2.7 / 6.0;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 6000),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final filling = t < _fillEnd;
          final local = filling ? t / _fillEnd : (t - _fillEnd) / (1 - _fillEnd);

          return Center(
            child: SizedBox(
              width: double.infinity,
              height: 280,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                child: filling
                    ? _FillStage(key: const ValueKey('fill'), progress: local)
                    : _PlayStage(key: const ValueKey('play'), progress: local),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FillStage extends StatelessWidget {
  const _FillStage({super.key, required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    // Ease the fill so it lands smoothly at 100%.
    final eased = Curves.easeInOutCubic.transform(progress.clamp(0.0, 1.0));
    return Stack(
      alignment: Alignment.center,
      children: [
        const _GlowDisc(size: 200),
        SizedBox(
          width: 170,
          height: 170,
          child: CustomPaint(painter: _RingFillPainter(eased)),
        ),
        Text(
          context.l10n.onbComposingLabel,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0x9EFFFFFF),
          ),
        ),
      ],
    );
  }
}

class _RingFillPainter extends CustomPainter {
  _RingFillPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    final shader = const SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: math.pi * 1.5,
      colors: [AppColors.waveCool, AppColors.sparkStart, AppColors.sparkEnd],
      stops: [0.0, 0.55, 1.0],
    ).createShader(rect);

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingFillPainter old) => old.progress != progress;
}

class _PlayStage extends StatelessWidget {
  const _PlayStage({super.key, required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final pulse = 1 + 0.05 * math.sin(progress * 2 * math.pi * 2);
    // Pop the button in at the start of the phase.
    final pop = Curves.easeOutBack.transform((progress / 0.18).clamp(0.0, 1.0));

    return Stack(
      alignment: Alignment.center,
      children: [
        const _GlowDisc(size: 220),
        CustomPaint(size: const Size(220, 220), painter: _RipplePainter(progress)),
        // Static gradient ring.
        SizedBox(
          width: 170,
          height: 170,
          child: CustomPaint(painter: _StaticRingPainter()),
        ),
        Transform.scale(
          scale: pop * pulse,
          child: Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryGradient(),
              boxShadow: [
                BoxShadow(
                  color: AppColors.sparkMid.withValues(alpha: 0.6),
                  blurRadius: 40,
                  spreadRadius: -4,
                ),
              ],
            ),
            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 44),
          ),
        ),
      ],
    );
  }
}

class _StaticRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final shader = const SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: math.pi * 1.5,
      colors: [AppColors.waveCool, AppColors.sparkStart, AppColors.sparkEnd],
      stops: [0.0, 0.55, 1.0],
    ).createShader(rect);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = shader
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_StaticRingPainter old) => false;
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final p = ((t + i / 3) % 1);
      final radius = 48 + 60 * p;
      final opacity = (1 - p) * 0.6;
      final color = i.isEven ? AppColors.sparkMid : AppColors.waveCool;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withValues(alpha: opacity.clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.t != t;
}
