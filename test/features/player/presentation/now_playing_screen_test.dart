import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/player/presentation/now_playing_screen.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

class FakePlaybackController extends ChangeNotifier
    implements PlaybackController {
  @override
  final List<Track> queue = const [
    Track(
      id: 'T-1',
      title: 'First Song',
      artist: 'Artist A',
      durationSeconds: 180,
    ),
    Track(
      id: 'T-2',
      title: 'Second Song',
      artist: 'Artist B',
      durationSeconds: 240,
    ),
  ];

  int _index = 0;

  @override
  int? get currentIndex => _index;

  @override
  Track? get currentTrack => queue[_index];

  @override
  String? get currentTrackId => currentTrack?.id;

  @override
  Duration get position => Duration.zero;

  @override
  Duration? get duration => currentTrack?.duration;

  @override
  bool get isPlaying => true;

  @override
  bool get isBusy => false;

  @override
  bool get isBuffering => false;

  @override
  bool get isCompleted => false;

  @override
  bool get canResume => true;

  @override
  bool get hasNext => _index < queue.length - 1;

  @override
  bool get hasPrevious => _index > 0;

  @override
  String? get errorMessage => null;

  @override
  Future<void> jumpTo(int index) async {
    _index = index;
    notifyListeners();
  }

  @override
  Future<void> next() async {
    if (hasNext) {
      await jumpTo(_index + 1);
    }
  }

  @override
  Future<void> previous() async {
    if (hasPrevious) {
      await jumpTo(_index - 1);
    }
  }

  // Unused playback operations are not implemented
  // by this particular test fake.
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

void main() {
  testWidgets('Now Playing updates when the active track changes', (
    tester,
  ) async {
    final controller = FakePlaybackController();

    addTearDown(controller.dispose);

    await tester.binding.setSurfaceSize(const Size(430, 1000));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [playbackControllerProvider.overrideWithValue(controller)],
        child: MaterialApp(
          home: NowPlayingScreen(),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            );
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    final title = find.byKey(const ValueKey('now-playing-title'));

    expect(tester.widget<Text>(title).data, 'First Song');

    // Move to the next song.
    await tester.tap(find.byTooltip('آهنگ بعدی'));

    await tester.pumpAndSettle();

    expect(tester.widget<Text>(title).data, 'Second Song');

    expect(controller.currentIndex, 1);

    // Move back to the previous song.
    await tester.tap(find.byTooltip('آهنگ قبلی'));

    await tester.pumpAndSettle();

    expect(tester.widget<Text>(title).data, 'First Song');

    expect(controller.currentIndex, 0);
  });
}
