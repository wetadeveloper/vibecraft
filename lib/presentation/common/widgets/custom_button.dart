import 'package:flutter/material.dart';

/// Reusable button with gradient, outlined, loading, and icon support.
/// Combines the best features from all boilerplates.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final bool isFullWidth;
  final bool useGradient;
  final IconData? icon;
  final double? width;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final EdgeInsets padding;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.isFullWidth = true,
    this.useGradient = false,
    this.icon,
    this.width,
    this.backgroundColor,
    this.foregroundColor,
    this.padding = const EdgeInsets.symmetric(vertical: 16),
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget button;

    if (useGradient && !isOutlined) {
      button = _buildGradientButton(scheme);
    } else if (isOutlined) {
      button = OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 56),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
        ),
        child: _buildChild(scheme, isOutlined: true),
      );
    } else {
      button = ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? scheme.primary,
          foregroundColor: foregroundColor ?? scheme.onPrimary,
          minimumSize: const Size(0, 56),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
        ),
        child: _buildChild(scheme),
      );
    }

    if (width != null) return SizedBox(width: width, child: button);
    if (isFullWidth) return SizedBox(width: double.infinity, child: button);
    return button;
  }

  Widget _buildGradientButton(ColorScheme scheme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          minimumSize: const Size(0, 56),
          padding: padding,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
        ),
        child: _buildChild(scheme, forceWhite: true),
      ),
    );
  }

  Widget _buildChild(ColorScheme scheme, {bool isOutlined = false, bool forceWhite = false}) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: isOutlined
              ? scheme.primary
              : (forceWhite ? Colors.white : (foregroundColor ?? Colors.white)),
        ),
      );
    }

    final textWidget = Text(
      text,
      style: TextStyle(
        color: forceWhite ? Colors.white : null,
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
    );

    if (icon == null) return textWidget;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: forceWhite ? Colors.white : null, size: 20),
        const SizedBox(width: 8),
        textWidget,
      ],
    );
  }
}
