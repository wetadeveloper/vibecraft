import 'package:flutter/material.dart';

/// Shown on error with optional retry and network error distinction.
class ErrorStateWidget extends StatelessWidget {
  final String message;
  final String? retryText;
  final VoidCallback? onRetry;
  final bool isNetworkError;

  const ErrorStateWidget({
    super.key,
    required this.message,
    this.retryText,
    this.onRetry,
    this.isNetworkError = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iconColor = isNetworkError ? scheme.tertiary : scheme.error;
    final iconData = isNetworkError ? Icons.wifi_off_rounded : Icons.error_outline_rounded;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, size: 48, color: iconColor),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: scheme.onSurface.withValues(alpha: 0.8),
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(retryText ?? 'Retry'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: iconColor,
                  side: BorderSide(color: iconColor),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
