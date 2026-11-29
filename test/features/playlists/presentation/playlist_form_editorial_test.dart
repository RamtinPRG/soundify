import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/playlists/data/models/playlist.dart';
import 'package:soundify/features/playlists/presentation/widgets/playlist_form_dialog.dart';

void main() {
  testWidgets('Editing preserves fields and resolves mixed script direction', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PlaylistFormDialog(
            playlist: Playlist(
              id: 7,
              name: 'Study',
              description: 'تمرکز',
              isPublic: true,
            ),
          ),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    expect(
      tester.widget<TextFormField>(fields.first).controller!.text,
      'Study',
    );
    expect(tester.widget<TextFormField>(fields.last).controller!.text, 'تمرکز');
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    final editable = find.byType(EditableText);
    expect(
      tester.widget<EditableText>(editable.first).textDirection,
      TextDirection.ltr,
    );
    expect(
      tester.widget<EditableText>(editable.last).textDirection,
      TextDirection.rtl,
    );
  });
}
