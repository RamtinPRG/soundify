import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:soundify/features/favorites/data/favorites_repository.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

class _FavoriteRepository implements FavoritesRepository {
  final pending = Completer<void>();
  int calls = 0;

  @override
  Future<void> addFavorite(String trackId) {
    calls++;
    return pending.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Known favorite remains actionable when API omits its flag', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: FavoriteButton(track: Track(id: 'one'), knownFavorite: true),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNotNull,
    );
  });
  testWidgets('Unknown status stays disabled and reduced motion is immediate', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: FavoriteButton(track: Track(id: 'one')),
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(
      tester.widget<AnimatedSwitcher>(find.byType(AnimatedSwitcher)).duration,
      Duration.zero,
    );
  });
  testWidgets(
    'Favorite update waits for confirmation and prevents duplicate calls',
    (tester) async {
      final repository = _FavoriteRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            favoritesRepositoryProvider.overrideWithValue(repository),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: FavoriteButton(track: Track(id: 'one', isFavorite: false)),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(IconButton));
      await tester.pump(const Duration(milliseconds: 250));
      expect(repository.calls, 1);
      expect(
        tester.widget<IconButton>(find.byType(IconButton)).onPressed,
        isNull,
      );
      repository.pending.complete();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite), findsOneWidget);
      expect(find.text('آهنگ به علاقه‌مندی‌ها اضافه شد'), findsOneWidget);
    },
  );
}
