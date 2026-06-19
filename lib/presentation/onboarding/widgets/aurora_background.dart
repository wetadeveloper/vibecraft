import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Slowly drifting, soft-blurred colour "blobs" that give the dark canvas a
/// living, studio-lighting feel. Cheap: a single repeating controller drives a
/// [CustomPainter] using blurred radial gradients (no BackdropFilter).
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.colors, this.child});

  /// Blob colours, painted back-to-front.
  final List<Color> colors;
  final Widget? child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _AuroraPainter(
              t: _controller.value,
              colors: widget.colors,
            ),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({required this.t, required this.colors});

  final double t;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final twoPi = 2 * math.pi;
    for (var i = 0; i < colors.length; i++) {
      final phase = i / colors.length;
      // Each blob orbits a slightly different ellipse at its own phase.
      final dx = 0.5 + 0.42 * math.cos(twoPi * (t + phase));
      final dy = 0.42 + 0.34 * math.sin(twoPi * (t * 0.8 + phase * 1.7));
      final center = Offset(dx * size.width, dy * size.height);
      final radius = size.shortestSide * (0.55 + 0.08 * math.sin(twoPi * t + i));

      final paint = Paint()
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.55)
        ..shader = RadialGradient(
          colors: [
            colors[i].withValues(alpha: 0.55),
            colors[i].withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.t != t || old.colors != colors;
}
