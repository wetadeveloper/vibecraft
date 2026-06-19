import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// vibecraft's signature motif: a living "vibe spectrum" — a row of rounded
/// bars whose heights breathe with layered sine waves, painted with the brand
/// spectrum gradient and mirrored into a soft reflection. Reads instantly as
/// "audio / music being generated".
class SpectrumWaveform extends StatefulWidget {
  const SpectrumWaveform({
    super.key,
    this.barCount = 28,
    this.intensity = 1.0,
    this.colors = AppColors.spectrum,
  });

  final int barCount;

  /// 0..1 — how energetic the motion is (varies per onboarding page).
  final double intensity;
  final List<Color> colors;

  @override
  State<SpectrumWaveform> createState() => _SpectrumWaveformState();
}

class _SpectrumWaveformState extends State<SpectrumWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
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
        builder: (context, _) {
          return CustomPaint(
            size: Size.infinite,
            painter: _SpectrumPainter(
              t: _controller.value,
              barCount: widget.barCount,
              intensity: widget.intensity.clamp(0.0, 1.0),
              colors: widget.colors,
            ),
          );
        },
      ),
    );
  }
}

class _SpectrumPainter extends CustomPainter {
  _SpectrumPainter({
    required this.t,
    required this.barCount,
    required this.intensity,
    required this.colors,
  });

  final double t;
  final int barCount;
  final double intensity;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final twoPi = 2 * math.pi;
    final slot = size.width / barCount;
    final barWidth = slot * 0.46;
    final radius = Radius.circular(barWidth);
    final midY = size.height * 0.62;
    final maxBar = size.height * 0.5;

    final gradient = LinearGradient(
      begin: Alignment.centerLeft,
      end: Alignment.centerRight,
      colors: colors,
    ).createShader(Offset.zero & size);

    final barPaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill;

    for (var i = 0; i < barCount; i++) {
      // Two layered sine waves + a per-bar phase → organic, non-repetitive.
      final phase = i / barCount;
      final wave =
          0.5 +
          0.5 *
              math.sin(twoPi * (t + phase * 1.3)) *
              math.cos(twoPi * (t * 0.5 + phase));
      // Bell-shaped envelope so the centre bars are tallest.
      final envelope = 0.35 + 0.65 * math.sin(math.pi * phase);
      final height =
          maxBar * (0.18 + 0.82 * wave * envelope) * (0.55 + 0.45 * intensity);

      final cx = slot * i + slot / 2;
      final top = midY - height;

      // Main bar.
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - barWidth / 2, top, barWidth, height),
        radius,
      );
      canvas.drawRRect(rect, barPaint);

      // Soft reflection below the baseline.
      final reflectHeight = height * 0.4;
      final reflectPaint = Paint()
        ..shader = gradient
        ..color = Colors.white.withValues(alpha: 0.12);
      final reflect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - barWidth / 2, midY + 6, barWidth, reflectHeight),
        radius,
      );
      canvas.saveLayer(reflect.outerRect, Paint());
      canvas.drawRRect(reflect, reflectPaint);
      canvas.drawRect(
        reflect.outerRect,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x33FFFFFF), Color(0x00FFFFFF)],
          ).createShader(reflect.outerRect),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SpectrumPainter old) =>
      old.t != t || old.intensity != intensity;
}
