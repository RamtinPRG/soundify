import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/auth/data/auth_repository.dart';

import 'session_controller.dart';

Future<void> logoutCurrentUser(BuildContext context, WidgetRef ref) async {
  final repository = ref.read(authRepositoryProvider);
  final session = ref.read(sessionControllerProvider);

  try {
    // Close the local session first; revocation must not delay local logout.
    final tokens = await session.logout();
    try {
      await repository.logout(tokens);
    } catch (_) {
      // The server might be offline or the old access token expired.
    }
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('خروج از حساب انجام نشد')));
  }
}
