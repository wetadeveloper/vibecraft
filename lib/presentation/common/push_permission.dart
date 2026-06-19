import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/injection_container.dart';
import '../../core/extensions/context_extensions.dart';
import '../../domain/services/push_service.dart';

/// Permission flow for FCM, shown *once*, right before the first generation
/// (MASTER_PLAN K3). A rationale dialog explains the value first; only if the
/// user accepts do we trigger the OS prompt and register the token.
///
/// Safe to call on every generation: it self-gates on a SharedPreferences flag
/// and on [PushService.isAvailable], so it no-ops on the demo backend and on
/// every call after the first.
Future<void> maybePromptForPush(BuildContext context) async {
  final push = sl<PushService>();
  if (!push.isAvailable) return;

  final prefs = sl<SharedPreferences>();
  if (prefs.getBool(StorageConstants.pushPromptShown) ?? false) return;
  await prefs.setBool(StorageConstants.pushPromptShown, true);

  if (!context.mounted) return;
  final l10n = context.l10n;
  final wantsIt = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.pushRationaleTitle),
      content: Text(l10n.pushRationaleBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.pushRationaleDismiss),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.pushRationaleAllow),
        ),
      ],
    ),
  );
  if (wantsIt != true) return;

  final granted = await push.requestPermission();
  if (granted) await push.registerToken();
}
