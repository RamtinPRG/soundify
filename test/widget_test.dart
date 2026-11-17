import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundify/app.dart';

void main() {
  testWidgets('Soundify home screen loads', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: SoundifyApp()));

    await tester.pumpAndSettle();

    expect(find.text('Soundify'), findsOneWidget);
    expect(find.text('به Soundify خوش آمدید!'), findsOneWidget);
  });
}
