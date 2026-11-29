import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/presentation/widgets/playlist_management_actions.dart';

void main() {
  testWidgets('Reduced motion playlist confirmation retains cancellation', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(
            body: PlaylistManagementActions(
              playlist: Playlist(id: 7, name: 'Study'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('گزینه‌های پلی‌لیست'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    final dialog = tester.element(find.byType(AlertDialog));
    final route = ModalRoute.of(dialog)!;
    expect(route.transitionDuration, Duration.zero);
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
