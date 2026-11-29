import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/responsive_layout.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/router/widgets/soundify_adaptive_shell.dart';
import 'package:soundify/core/router/widgets/soundify_bottom_navigation.dart';
import 'package:soundify/core/widgets/soundify_content_width.dart';

void main() {
  test('Breakpoints and artwork sizes respect local constraints', () {
    expect(SoundifyLayout.useNavigationRail(839), isFalse);
    expect(SoundifyLayout.useNavigationRail(840), isTrue);
    expect(SoundifyLayout.artworkSize(availableWidth: 230, maximum: 320), 230);
    expect(SoundifyLayout.artworkSize(availableWidth: 900, maximum: 320), 320);
    expect(
      SoundifyLayout.artworkSize(
        availableWidth: 600,
        maximum: 400,
        viewportHeight: 300,
      ),
      180,
    );
  });

  testWidgets('Switches navigation presentation without remounting body', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Directionality(
            textDirection: TextDirection.rtl,
            child: SoundifyAdaptiveShell(
              selectedIndex: selected,
              onDestinationSelected: (index) =>
                  setState(() => selected = index),
              body: const Center(child: _Counter()),
              miniPlayer: const SizedBox(height: 64, child: Text('Player')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SoundifyBottomNavigation), findsOneWidget);
    await tester.tap(find.text('Count: 0'));
    await tester.pumpAndSettle();
    expect(find.text('Count: 1'), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(1000, 700));
    await tester.pumpAndSettle();
    expect(find.byType(SoundifyBottomNavigation), findsNothing);
    expect(find.byType(SoundifyNavigationRail), findsOneWidget);
    expect(find.text('Count: 1'), findsOneWidget);
    expect(find.text('Player'), findsOneWidget);
    expect(
      tester.getCenter(find.byType(SoundifyNavigationRail)).dx,
      greaterThan(tester.getCenter(find.byType(_Counter)).dx),
    );
    await tester.tap(find.byKey(const ValueKey('soundify-nav-library')));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(390, 700));
    await tester.pumpAndSettle();
    expect(find.byType(SoundifyBottomNavigation), findsOneWidget);
    expect(find.text('Count: 1'), findsOneWidget);
    expect(
      tester
          .widget<SoundifyBottomNavigation>(
            find.byType(SoundifyBottomNavigation),
          )
          .selectedIndex,
      2,
    );
  });

  testWidgets('Rail can scroll in short windows with enlarged text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1000, 180));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: SoundifyAdaptiveShell(
          selectedIndex: 0,
          onDestinationSelected: (index) => selected = index,
          body: const SizedBox.expand(),
          miniPlayer: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final library = find.byKey(const ValueKey('soundify-nav-library'));
    await tester.ensureVisible(library);
    await tester.pumpAndSettle();
    await tester.tap(library);
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Content width is capped and centered', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1600, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const contentKey = ValueKey('content');
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SoundifyContentWidth(
            maxWidth: SoundifySizing.browsingContentMaxWidth,
            child: SizedBox.expand(key: contentKey),
          ),
        ),
      ),
    );
    final content = find.byKey(contentKey);
    expect(tester.getSize(content).width, 1120);
    expect(tester.getCenter(content).dx, 800);
  });
}

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => count++),
    child: Text('Count: $count'),
  );
}
