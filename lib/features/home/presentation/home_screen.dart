import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/api_provider.dart';
import '../../auth/data/auth_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _testProtectedRequest(
    BuildContext context,
    ApiClient api,
  ) async {
    String message;

    try {
      final response = await api.get('/favorites/');

      message = 'API response: ${response.statusCode}';
    } on ApiException catch (error) {
      message = 'API error: ${error.message}';
    } catch (_) {
      message = 'Unexpected error';
    }

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soundify'),
        actions: [
          IconButton(
            tooltip: 'تنظیمات امنیتی',
            icon: const Icon(Icons.security),
            onPressed: () => context.push('/security'),
          ),

          IconButton(
            tooltip: 'خروج از حساب',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final repository = ref.read(authRepositoryProvider);
              final session = ref.read(sessionControllerProvider);

              try {
                await repository.logout();
              } catch (_) {
                // Still clear local credentials if the server
                // is temporarily unreachable.
              } finally {
                await session.logout();
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'به Soundify خوش آمدید!',
              style: TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                _testProtectedRequest(context, ref.read(apiClientProvider));
              },
              child: const Text('تست درخواست احراز هویت'),
            ),
          ],
        ),
      ),
    );
  }
}
