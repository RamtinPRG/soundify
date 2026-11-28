import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/widgets/soundify_logo.dart';

void main() {
  testWidgets('Displays Soundify branding', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SoundifyLogo(showTagline: true))),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Soundify'), findsOneWidget);

    expect(find.text('موسیقی، همیشه همراه تو'), findsOneWidget);

    final image = tester.widget<Image>(find.byType(Image));

    expect((image.image as AssetImage).assetName, 'assets/branding/logo.png');

    expect(tester.takeException(), isNull);
  });

  testWidgets('Supports displaying only the logo', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SoundifyLogo(showName: false))),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Soundify'), findsNothing);
  });
}
