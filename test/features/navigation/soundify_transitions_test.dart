import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/core/router/soundify_page_transitions.dart';
import 'package:soundify/core/router/widgets/soundify_branch_container.dart';

Widget branchHost(int index, {bool reducedMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reducedMotion),
    child: Scaffold(
      body: SoundifyBranchContainer(
        currentIndex: index,
        children: const [
          TextField(key: ValueKey('search-input')),
          Center(child: Text('Library branch')),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets('Branch switches preserve input state and hide inactive tabs', (
    tester,
  ) async {
    await tester.pumpWidget(branchHost(0));
    await tester.enterText(find.byType(TextField), 'Coldplay');
    await tester.pumpWidget(branchHost(1));
    await tester.pumpAndSettle();

    expect(find.text('Library branch'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(TextField, skipOffstage: false), findsOneWidget);

    await tester.pumpWidget(branchHost(0));
    await tester.pumpAndSettle();
    expect(find.text('Coldplay'), findsOneWidget);
    expect(find.text('Library branch'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Tab motion settles after rapid switching and respects reduced motion',
    (tester) async {
      await tester.pumpWidget(branchHost(0));
      await tester.pumpWidget(branchHost(1));
      final fade = find.descendant(
        of: find.byType(SoundifyBranchContainer),
        matching: find.byType(FadeTransition),
      );
      expect(
        tester.widget<FadeTransition>(fade).opacity.value,
        closeTo(0.8, 0.001),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(branchHost(0));
      await tester.pumpAndSettle();
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1);

      await tester.pumpWidget(branchHost(1, reducedMotion: true));
      expect(tester.widget<FadeTransition>(fade).opacity.value, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Detail slide mirrors in RTL and is bypassed for reduced motion',
    (tester) async {
      const childKey = ValueKey('detail-child');
      Widget host(TextDirection direction, {bool reduced = false}) =>
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Directionality(
                textDirection: direction,
                child: const Scaffold(
                  body: SoundifyDetailTransition(
                    animation: AlwaysStoppedAnimation<double>(0.5),
                    child: Center(
                      child: SizedBox(key: childKey, width: 40, height: 40),
                    ),
                  ),
                ),
              ),
            ),
          );

      await tester.pumpWidget(host(TextDirection.ltr));
      final ltr = tester.getCenter(find.byKey(childKey)).dx;
      await tester.pumpWidget(host(TextDirection.rtl));
      final rtl = tester.getCenter(find.byKey(childKey)).dx;
      await tester.pumpWidget(host(TextDirection.rtl, reduced: true));
      final normal = tester.getCenter(find.byKey(childKey)).dx;
      expect(ltr, greaterThan(normal));
      expect(rtl, lessThan(normal));
      final slide = tester.widget<SlideTransition>(
        find.descendant(
          of: find.byType(SoundifyDetailTransition),
          matching: find.byType(SlideTransition),
        ),
      );
      expect(slide.position.value, Offset.zero);
    },
  );

  testWidgets('Detail page push and pop preserve route navigation', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('Home page')),
        ),
        GoRoute(
          path: '/detail',
          pageBuilder: (context, state) => soundifyDetailPage(
            context,
            state,
            const Scaffold(body: Text('Detail page')),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Home page'), findsOneWidget);

    router.push<void>('/detail');
    await tester.pump();
    await tester.pump(SoundifyMotion.emphasized);
    await tester.pumpAndSettle();
    expect(find.text('Detail page'), findsOneWidget);
    expect(router.canPop(), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('Home page'), findsOneWidget);
    expect(find.text('Detail page'), findsNothing);
  });
}
