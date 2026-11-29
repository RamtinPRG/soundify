import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';
import 'package:soundify/core/design_system/motion.dart';
import 'package:soundify/features/player/presentation/artwork_palette.dart';
import 'package:soundify/features/player/presentation/widgets/artwork_backdrop.dart';

const first = 'https://example.com/first.png';
const second = 'https://example.com/second.png';
const third = 'https://example.com/third.png';

Widget host(ArtworkPaletteCache cache, String? url, {bool reduced = true}) =>
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
        child: child!,
      ),
      home: Scaffold(
        body: ArtworkBackdrop(coverUrl: url, cache: cache),
      ),
    );

AnimatedContainer backdrop(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(
      find.byKey(const ValueKey('now-playing-backdrop')),
    );

Color topColor(WidgetTester tester) =>
    ((backdrop(tester).decoration! as BoxDecoration).gradient!
            as LinearGradient)
        .colors
        .first;

void main() {
  test('Representative color favors the dominant opaque RGB bucket', () {
    expect(
      representativeArtworkColor([
        240,
        24,
        20,
        255,
        242,
        25,
        23,
        255,
        10,
        120,
        230,
        255,
        10,
        120,
        230,
        0,
        10,
        120,
        230,
        10,
      ]),
      const Color.fromARGB(255, 241, 25, 22),
    );
    expect(representativeArtworkColor([255, 255, 255, 0]), isNull);
    expect(representativeArtworkColor([]), isNull);
  });

  test('All background tints protect Midnight foreground contrast', () {
    for (final seed in <Color?>[
      null,
      Colors.white,
      Colors.black,
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.yellow,
      const Color(0xFFCCCCCC),
      const Color(0x0000FFFF),
    ]) {
      final tint = artworkBackgroundTint(seed);
      expect(tint.a, 1);
      for (final foreground in [
        SoundifyColors.textPrimary,
        SoundifyColors.textSecondary,
        SoundifyColors.primary,
        SoundifyColors.error,
      ]) {
        final contrast =
            (foreground.computeLuminance() + 0.05) /
            (tint.computeLuminance() + 0.05);
        expect(contrast, greaterThanOrEqualTo(5.0));
      }
    }
    expect(artworkBackgroundTint(null), SoundifyColors.surfaceRaised);
    expect(
      artworkBackgroundTint(Colors.red),
      isNot(artworkBackgroundTint(Colors.blue)),
    );
  });

  test(
    'Cache rejects invalid URLs and deduplicates pending requests',
    () async {
      var calls = 0;
      final completer = Completer<Color?>();
      final cache = ArtworkPaletteCache(
        loader: (url) {
          calls++;
          expect(url, first);
          return completer.future;
        },
      );
      expect(await cache.colorFor(null), isNull);
      expect(await cache.colorFor('http://example.com/a.png'), isNull);
      expect(await cache.colorFor('https:///a.png'), isNull);
      final request = cache.colorFor('  $first  ');
      final duplicate = cache.colorFor(first);
      expect(identical(request, duplicate), isTrue);
      expect(calls, 1);
      completer.complete(Colors.red);
      expect(await request, Colors.red);
      expect(await cache.colorFor(first), Colors.red);
      expect(calls, 1);
    },
  );

  test(
    'Cache evicts the least recently used result and retries errors',
    () async {
      final calls = <String, int>{};
      final cache = ArtworkPaletteCache(
        capacity: 2,
        loader: (url) async {
          calls.update(url, (value) => value + 1, ifAbsent: () => 1);
          if (url == third && calls[url] == 1) throw StateError('failed');
          return Colors.blue;
        },
      );
      await cache.colorFor(first);
      await cache.colorFor(second);
      await cache.colorFor(first);
      expect(await cache.colorFor(third), isNull);
      expect(await cache.colorFor(third), Colors.blue);
      expect(cache.cachedColor(first), Colors.blue);
      expect(cache.cachedColor(second), isNull);
      expect(await cache.colorFor(second), Colors.blue);
      expect(calls, {first: 1, second: 2, third: 2});
    },
  );

  testWidgets('New artwork ignores late results from the previous track', (
    tester,
  ) async {
    final a = Completer<Color?>();
    final b = Completer<Color?>();
    final cache = ArtworkPaletteCache(
      loader: (url) => url == first ? a.future : b.future,
    );
    await tester.pumpWidget(host(cache, first));
    expect(topColor(tester), SoundifyColors.surfaceRaised);
    await tester.pumpWidget(host(cache, second));
    b.complete(Colors.blue);
    await tester.pumpAndSettle();
    expect(topColor(tester), artworkBackgroundTint(Colors.blue));
    a.complete(Colors.red);
    await tester.pumpAndSettle();
    expect(topColor(tester), artworkBackgroundTint(Colors.blue));
    await tester.pumpWidget(host(cache, null));
    await tester.pumpAndSettle();
    expect(topColor(tester), SoundifyColors.surfaceRaised);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Backdrop respects motion settings and cached colors', (
    tester,
  ) async {
    var loads = 0;
    final cache = ArtworkPaletteCache(
      loader: (_) async {
        loads++;
        return Colors.red;
      },
    );
    await tester.pumpWidget(host(cache, first, reduced: false));
    await tester.pumpAndSettle();
    expect(topColor(tester), artworkBackgroundTint(Colors.red));
    expect(backdrop(tester).duration, SoundifyMotion.atmospheric);
    await tester.pumpWidget(host(cache, first));
    await tester.pumpAndSettle();
    expect(backdrop(tester).duration, Duration.zero);
    await tester.pumpWidget(host(cache, null));
    await tester.pumpAndSettle();
    await tester.pumpWidget(host(cache, first));
    await tester.pumpAndSettle();
    expect(topColor(tester), artworkBackgroundTint(Colors.red));
    expect(loads, 1);
    expect(tester.takeException(), isNull);
  });
}
