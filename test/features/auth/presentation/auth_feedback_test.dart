import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/auth/presentation/widgets/auth_feedback.dart';

void main() {
  testWidgets('Busy feedback disables submission and respects reduced motion', (
    tester,
  ) async {
    var calls = 0;
    Widget host(bool busy) => MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: Scaffold(
        body: AuthSubmitButton(
          label: 'ورود',
          busy: busy,
          onPressed: () => calls++,
        ),
      ),
    );
    await tester.pumpWidget(host(true));
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
    expect(find.text('در حال انجام…'), findsOneWidget);
    await tester.pumpWidget(host(false));
    await tester.tap(find.byType(FilledButton));
    expect(calls, 1);
  });

  testWidgets(
    'Error notice retains its readable message at a large text scale',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2)),
            child: child!,
          ),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 240,
                child: AuthErrorNotice(message: 'اطلاعات واردشده نامعتبر است'),
              ),
            ),
          ),
        ),
      );
      expect(find.text('اطلاعات واردشده نامعتبر است'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
