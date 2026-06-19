import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Animated page indicator: the active dot stretches into a gradient "pill"
/// and smoothly tracks the page scroll offset.
class OnboardingIndicator extends StatelessWidget {
  const OnboardingIndicator({
    super.key,
    required this.count,
    required this.progress,
  });

  final int count;

  /// Continuous page position (e.g. 0.0 → 1.0 while swiping).
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        // Distance of this dot from the current page position (0 = active).
        final distance = (progress - i).abs().clamp(0.0, 1.0);
        final t = 1 - distance; // 1 when active
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8 + 20 * t,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: t > 0.5 ? AppColors.primaryGradient() : null,
            color: t > 0.5
                ? null
                : Colors.white.withValues(alpha: 0.22),
          ),
        );
      }),
    );
  }
}
