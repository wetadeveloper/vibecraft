import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../domain/services/cover_seed.dart';

/// Procedural cover art (MASTER_PLAN §1.6): a deterministic two-colour gradient
/// plus an overlaid waveform, derived entirely from the generation's
/// [CoverSeed]. Identical input → identical art, no network image.
class ProceduralCover extends StatelessWidget {
  const ProceduralCover({
    super.key,
    required this.seed,
    this.radius = 11,
  });

  final String seed;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(
        size: Size.infinite,
        painter: _CoverPainter(CoverSeed(seed)),
      ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  _CoverPainter(this.seed);
  final CoverSeed seed;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = seed.gradient;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );

    // Centered waveform, phase-shifted per seed so every cover differs.
    final midY = size.height * 0.5;
    final amp = size.height * 0.22;
    final phase = seed.wavePhase * math.pi * 2;
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, size.width * 0.018)
      ..strokeCap = StrokeCap.round;

    final path = Path();
    const steps = 48;
    for (var i = 0; i <= steps; i++) {
      final x = size.width * i / steps;
      final t = i / steps * math.pi * 4 + phase;
      final env = math.sin(math.pi * i / steps); // taper at the edges
      final y = midY + math.sin(t) * amp * env;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, stroke);

    // Faint echo line for depth.
    canvas.drawPath(
      path.shift(Offset(0, amp * 0.5)),
      stroke..color = Colors.white.withValues(alpha: 0.25),
    );
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.seed.value != seed.value;
}
