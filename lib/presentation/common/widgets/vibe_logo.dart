import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';

/// The vibecraft monogram — a "v" born from a waveform (art direction "C" in
/// the design system). Vector-drawn from the same path used in the HTML mocks
/// (`viewBox 0 0 34 34`), so it scales crisply at any size.
class VibeLogoMark extends StatelessWidget {
  const VibeLogoMark({super.key, this.size = 56, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(color ?? context.vibe.primary),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 34.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final p = Path()
      ..moveTo(4 * s, 11 * s)
      ..lineTo(11 * s, 24 * s)
      ..quadraticBezierTo(12 * s, 26 * s, 13.5 * s, 24 * s)
      ..lineTo(17 * s, 8 * s)
      ..quadraticBezierTo(18 * s, 4 * s, 19.5 * s, 8 * s)
      ..lineTo(23 * s, 24 * s)
      ..quadraticBezierTo(24.5 * s, 26 * s, 26 * s, 23 * s)
      ..lineTo(30 * s, 11 * s);

    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.color != color;
}

/// Logo lockup: ringed monogram + wordmark, used on splash and onboarding.
class VibeWordmark extends StatelessWidget {
  const VibeWordmark({super.key, this.fontSize = 26, this.markSize = 20});

  final double fontSize;
  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markSize * 1.7,
          height: markSize * 1.7,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: context.vibe.border, width: 2),
          ),
          child: VibeLogoMark(size: markSize),
        ),
        SizedBox(width: markSize * 0.45),
        Text(
          'vibecraft',
          style: context.textTheme.headlineSmall?.copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
        ),
      ],
    );
  }
}
