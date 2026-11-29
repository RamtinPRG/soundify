import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/config/app_version.dart';
import 'package:soundify/features/profile/presentation/widgets/soundify_about_dialog.dart';

void main() {
  testWidgets('About displays release metadata without license action', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SoundifyAboutDialog())),
    );
    await tester.pumpAndSettle();
    expect(find.text(SoundifyVersion.release), findsOneWidget);
    expect(find.text('مجوزهای نرم‌افزارهای متن‌باز'), findsNothing);
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.text('بستن'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
