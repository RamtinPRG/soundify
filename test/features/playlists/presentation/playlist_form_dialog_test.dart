import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/playlists/presentation/widgets/playlist_form_dialog.dart';

void main() {
  testWidgets('Validates and submits playlist creation', (tester) async {
    PlaylistFormData? submitted;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => FilledButton(
              onPressed: () async {
                submitted = await showDialog<PlaylistFormData>(
                  context: context,
                  builder: (context) => const PlaylistFormDialog(),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Name is required.
    await tester.tap(find.text('ایجاد'));
    await tester.pumpAndSettle();

    expect(find.text('نام پلی‌لیست الزامی است'), findsOneWidget);

    // Enter a valid name.
    await tester.enterText(find.byType(TextFormField).first, '  Study Music  ');

    await tester.tap(find.text('ایجاد'));
    await tester.pumpAndSettle();

    expect(submitted, isNotNull);
    expect(submitted!.name, 'Study Music');
    expect(submitted!.description, '');
    expect(submitted!.isPublic, false);
  });
}
