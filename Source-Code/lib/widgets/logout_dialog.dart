import 'package:flutter/material.dart';

import '../state/grammora_controller.dart';

/// Prompts the user to confirm before revoking their active session.
Future<void> showLogoutConfirmationDialog({
  required BuildContext context,
  required GrammoraController controller,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        icon: const Icon(Icons.logout_rounded),
        title: const Text('Log out of Grammora?'),
        content: const Text(
          'Your active session token will be cleared. Your registered account and learning journal stay saved locally on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-logout-btn'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Log Out'),
          ),
        ],
      );
    },
  );

  if (confirmed == true) {
    await controller.signOut();
  }
}
