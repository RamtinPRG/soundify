import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_controller.dart';
import '../storage/token_storage.dart';
import 'api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final session = ref.read(sessionControllerProvider);

  final client = ApiClient(
    tokenStorage: ref.read(tokenStorageProvider),
    onSessionExpired: session.sessionExpired,
  );

  ref.onDispose(client.close);

  return client;
});
