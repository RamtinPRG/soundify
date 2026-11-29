import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/features/tracks/data/models/music_category.dart';
import 'package:soundify/features/tracks/presentation/widgets/music_categories.dart';
import 'package:soundify/features/tracks/presentation/widgets/music_category_card.dart';

Finder card(MusicCategory category) =>
    find.byKey(ValueKey('category-${category.name}'));

Widget host(Widget child, {TextDirection direction = TextDirection.rtl}) =>
    MaterialApp(
      theme: SoundifyTheme.dark,
      home: Scaffold(
        body: Directionality(
          textDirection: direction,
          child: SingleChildScrollView(child: child),
        ),
      ),
    );

void main() {
  testWidgets('Category grid adapts from one to four columns', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    for (final (width, columns) in [
      (280.0, 1),
      (320.0, 2),
      (500.0, 3),
      (800.0, 4),
    ]) {
      await tester.pumpWidget(
        host(
          Center(
            child: SizedBox(width: width, child: const MusicCategories()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final first = tester.getRect(card(MusicCategory.featured));
      for (var i = 0; i < 4; i++) {
        final rect = tester.getRect(card(MusicCategory.values[i]));
        if (i < columns) {
          expect(rect.top, closeTo(first.top, 0.1));
        } else {
          expect(rect.top, greaterThan(first.top));
        }
      }
      final all = tester.getRect(card(MusicCategory.all));
      expect(all.width, closeTo(width, 0.1));
      expect(
        all.top,
        greaterThan(tester.getRect(card(MusicCategory.longest)).top),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Category cards use the approved palette and remain tappable', (
    tester,
  ) async {
    const backgrounds = [
      SoundifyColors.featured,
      SoundifyColors.latest,
      SoundifyColors.shortest,
      SoundifyColors.longest,
      SoundifyColors.allTracks,
    ];
    const accents = [
      SoundifyColors.onFeatured,
      SoundifyColors.onLatest,
      SoundifyColors.onShortest,
      SoundifyColors.onLongest,
      SoundifyColors.onAllTracks,
    ];
    for (var i = 0; i < MusicCategory.values.length; i++) {
      final category = MusicCategory.values[i];
      var taps = 0;
      await tester.pumpWidget(
        host(
          Center(
            child: SizedBox(
              width: 160,
              child: MusicCategoryCard(category: category, onTap: () => taps++),
            ),
          ),
        ),
      );
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(MusicCategoryCard),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, backgrounds[i]);
      expect(
        find.descendant(
          of: find.byType(MusicCategoryCard),
          matching: find.byWidgetPredicate(
            (widget) => widget is Icon && widget.color == accents[i],
          ),
        ),
        findsNWidgets(2),
      );
      expect(find.text(category.shortTitle), findsOneWidget);
      await tester.tap(card(category));
      await tester.pumpAndSettle();
      expect(taps, 1);
    }
  });

  testWidgets('Grid ordering and chevrons follow the reading direction', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        host(
          const Center(child: SizedBox(width: 320, child: MusicCategories())),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      final first = tester.getCenter(card(MusicCategory.featured));
      final second = tester.getCenter(card(MusicCategory.latest));
      expect(first.dy, closeTo(second.dy, 0.1));
      final rtl = direction == TextDirection.rtl;
      expect(rtl ? first.dx > second.dx : first.dx < second.dx, isTrue);
      expect(
        find.byIcon(
          rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        ),
        findsNWidgets(5),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('All five cards open their existing catalog routes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(900, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(
            body: SingleChildScrollView(child: MusicCategories()),
          ),
        ),
        GoRoute(
          path: '/catalog/:category',
          builder: (context, state) => Scaffold(
            body: Text('Catalog: ${state.pathParameters['category']}'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: router, theme: SoundifyTheme.dark),
    );
    await tester.pumpAndSettle();
    for (final category in MusicCategory.values) {
      await tester.tap(card(category));
      await tester.pumpAndSettle();
      expect(find.text('Catalog: ${category.name}'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
    }
  });
}
