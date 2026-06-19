import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

/// Centralized snackbar management with icon support.
class BaseSnackbar {
  BaseSnackbar._();

  static void showSuccess(BuildContext context, String message, {IconData? icon}) {
    _show(context, message: message, backgroundColor: Colors.green.shade700, icon: icon);
  }

  static void showError(BuildContext context, String message, {IconData? icon}) {
    _show(
      context,
      message: message,
      backgroundColor: Theme.of(context).colorScheme.error,
      icon: icon,
      duration: AppDurations.snackBarLong,
    );
  }

  static void showInfo(BuildContext context, String message, {IconData? icon}) {
    _show(
      context,
      message: message,
      backgroundColor: Theme.of(context).colorScheme.primary,
      icon: icon,
    );
  }

  static void _show(
    BuildContext context, {
    required String message,
    required Color backgroundColor,
    IconData? icon,
    Duration duration = AppDurations.snackBarShort,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: icon != null
              ? Row(
                  children: [
                    Icon(icon, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(child: Text(message)),
                  ],
                )
              : Text(message),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(12),
          duration: duration,
        ),
      );
  }
}
