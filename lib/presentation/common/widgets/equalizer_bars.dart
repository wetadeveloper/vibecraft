import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Tiny animated equalizer — a row of bars that bounce while audio plays, so
/// "now playing" reads instantly and the UI feels alive. Freezes low + flat
/// when [playing] is false.
class EqualizerBars extends StatefulWidget {
  const EqualizerBars({
    super.key,
    required this.color,
    this.barCount = 4,
    this.height = 16,
    this.playing = true,
  });

  final Color color;
  final int barCount;
  final double height;
  final bool playing;

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing) _c.repeat();
  }

  @override
  void didUpdateWidget(EqualizerBars old) {
    super.didUpdateWidget(old);
    if (widget.playing && !_c.isAnimating) {
      _c.repeat();
    } else if (!widget.playing && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barW = (widget.height * 0.16).clamp(2.0, 4.0);
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (i) {
              final phase = i / widget.barCount;
              final wave = widget.playing
                  ? 0.5 + 0.5 * math.sin((_c.value + phase) * 2 * math.pi)
                  : 0.2;
              final h = widget.height * (0.28 + 0.72 * wave);
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: barW * 0.4),
                child: Container(
                  width: barW,
                  height: h,
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(barW),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
