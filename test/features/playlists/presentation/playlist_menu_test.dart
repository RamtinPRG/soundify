import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/presentation/widgets/playlist_management_actions.dart';

void main() {
  testWidgets('Playlist menu requires confirmation before deleting', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: PlaylistManagementActions(
              playlist: Playlist(id: 7, name: 'Study'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('گزینه‌های پلی‌لیست'));
    await tester.pumpAndSettle();
    expect(find.text('ویرایش'), findsOneWidget);
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(find.text('حذف پلی‌لیست'), findsOneWidget);
    await tester.tap(find.text('انصراف'));
    await tester.pumpAndSettle();
    expect(find.text('حذف پلی‌لیست'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
