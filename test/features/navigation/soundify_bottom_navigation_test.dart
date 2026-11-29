import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/sizing.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/core/router/widgets/soundify_bottom_navigation.dart';

const _home = ValueKey('soundify-nav-home');
const _search = ValueKey('soundify-nav-search');
const _library = ValueKey('soundify-nav-library');

Widget _host({
  required int selectedIndex,
  required ValueChanged<int> onSelected,
  TextDirection direction = TextDirection.rtl,
  double scale = 1,
  double bottomInset = 0,
  bool reducedMotion = false,
}) => MaterialApp(
  theme: SoundifyTheme.dark,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(scale),
        padding: EdgeInsets.only(bottom: bottomInset),
        viewPadding: EdgeInsets.only(bottom: bottomInset),
        disableAnimations: reducedMotion,
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(
          bottomNavigationBar: SoundifyBottomNavigation(
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected,
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('RTL order and tab callbacks preserve branch indices', (
    tester,
  ) async {
    final selections = <int>[];
    await tester.pumpWidget(
      _host(selectedIndex: 0, onSelected: selections.add),
    );

    expect(
      tester.getCenter(find.byKey(_home)).dx,
      greaterThan(tester.getCenter(find.byKey(_search)).dx),
    );
    expect(
      tester.getCenter(find.byKey(_search)).dx,
      greaterThan(tester.getCenter(find.byKey(_library)).dx),
    );
    for (final key in [_home, _search, _library]) {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }
    expect(selections, [0, 1, 2]);

    await tester.pumpWidget(
      _host(
        selectedIndex: 0,
        onSelected: selections.add,
        direction: TextDirection.ltr,
      ),
    );
    expect(
      tester.getCenter(find.byKey(_home)).dx,
      lessThan(tester.getCenter(find.byKey(_search)).dx),
    );
  });

  testWidgets('Selection and accessible labels follow the external index', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(_host(selectedIndex: 0, onSelected: (_) {}));
      expect(find.bySemanticsLabel('خانه'), findsOneWidget);
      expect(find.bySemanticsLabel('جستجو'), findsOneWidget);
      expect(find.bySemanticsLabel('کتابخانه'), findsOneWidget);
      expect(
        tester.widget<Semantics>(find.byKey(_home)).properties.selected,
        isTrue,
      );
      await tester.pumpWidget(_host(selectedIndex: 2, onSelected: (_) {}));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Semantics>(find.byKey(_home)).properties.selected,
        isFalse,
      );
      expect(
        tester.widget<Semantics>(find.byKey(_library)).properties.selected,
        isTrue,
      );
      expect(find.byIcon(Icons.library_music), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Narrow layout grows for text and preserves the bottom inset', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _host(selectedIndex: 0, onSelected: (_) {}, bottomInset: 24),
    );
    final normalHeight = tester.getSize(find.byKey(_home)).height;
    await tester.pumpWidget(
      _host(selectedIndex: 0, onSelected: (_) {}, scale: 2, bottomInset: 24),
    );
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(SoundifyBottomNavigation));
    for (final key in [_home, _search, _library]) {
      final tab = tester.getRect(find.byKey(key));
      expect(tab.width, greaterThanOrEqualTo(SoundifySizing.touchTarget));
      expect(tab.height, greaterThan(normalHeight));
      expect(tab.height, greaterThanOrEqualTo(SoundifySizing.navigationHeight));
      expect(bar.bottom - tab.bottom, closeTo(24, 0.1));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Selection indicator respects reduced motion', (tester) async {
    await tester.pumpWidget(
      _host(selectedIndex: 1, onSelected: (_) {}, reducedMotion: true),
    );
    final indicators = find.descendant(
      of: find.byType(SoundifyBottomNavigation),
      matching: find.byType(AnimatedContainer),
    );
    expect(indicators, findsNWidgets(3));
    for (final indicator in tester.widgetList<AnimatedContainer>(indicators)) {
      expect(indicator.duration, Duration.zero);
    }
  });
}
