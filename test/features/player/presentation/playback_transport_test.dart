import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/features/player/presentation/widgets/playback_controls.dart';
import 'package:soundify/features/player/presentation/widgets/playback_transport.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

import '../../../support/test_playback_controller.dart';

const _tracks = [
  Track(id: 'one', title: 'First', durationSeconds: 240),
  Track(id: 'two', title: 'Second', durationSeconds: 180),
];

class _StatusController extends TestPlaybackController {
  _StatusController() : super(tracks: _tracks);

  bool busy = false;
  bool buffering = false;
  String? error;

  @override
  bool get isBusy => busy;
  @override
  bool get isBuffering => buffering;
  @override
  String? get errorMessage => error;

  void update({bool busy = false, bool buffering = false, String? error}) {
    this.busy = busy;
    this.buffering = buffering;
    this.error = error;
    notifyListeners();
  }
}

Widget _host(
  TestPlaybackController controller, {
  bool compact = false,
  bool large = true,
  bool reducedMotion = true,
  bool fullControls = false,
  double width = 320,
}) => MaterialApp(
  theme: SoundifyTheme.dark,
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, child) => fullControls
                    ? PlaybackControls(controller: controller, large: large)
                    : PlaybackTransport(
                        controller: controller,
                        compact: compact,
                        large: large,
                      ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

final _toggle = find.byKey(const ValueKey('transport-toggle'));
final _previous = find.byKey(const ValueKey('transport-previous'));
final _next = find.byKey(const ValueKey('transport-next'));

void main() {
  testWidgets('Fullscreen transport uses 72 dp primary and LTR order', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: _tracks);
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    await tester.pumpAndSettle();
    expect(tester.getSize(_toggle), const Size.square(72));
    expect(tester.getSize(_previous), const Size.square(48));
    expect(tester.getSize(_next), const Size.square(48));
    expect(
      tester.getCenter(_previous).dx,
      lessThan(tester.getCenter(_toggle).dx),
    );
    expect(tester.getCenter(_toggle).dx, lessThan(tester.getCenter(_next).dx));
    expect(tester.widget<IconButton>(_previous).onPressed, isNull);
    await tester.tap(_toggle);
    await tester.pumpAndSettle();
    expect(controller.isPlaying, isTrue);
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
    await tester.tap(_next);
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 1);
    expect(tester.widget<IconButton>(_next).onPressed, isNull);
    await tester.tap(_previous);
    await tester.pumpAndSettle();
    expect(controller.currentIndex, 0);
    await tester.tap(_toggle);
    await tester.pumpAndSettle();
    expect(controller.isPlaying, isFalse);
  });

  testWidgets('Compact and narrow controls retain accessible touch targets', (
    tester,
  ) async {
    final controller = TestPlaybackController(tracks: _tracks);
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller, compact: true));
    await tester.pumpAndSettle();
    expect(_previous, findsNothing);
    expect(tester.getSize(_toggle), const Size.square(48));
    expect(tester.getSize(_next), const Size.square(48));
    await tester.pumpWidget(_host(controller, large: false, width: 140));
    await tester.pumpAndSettle();
    expect(tester.getSize(_toggle), const Size.square(56));
    expect(tester.getSize(_next), const Size.square(48));
    expect(
      tester.getCenter(_next).dy,
      greaterThan(tester.getCenter(_previous).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Busy and buffering states preserve playback availability', (
    tester,
  ) async {
    final controller = _StatusController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller, reducedMotion: false));
    await tester.pumpAndSettle();
    controller.update(busy: true);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<IconButton>(_toggle).onPressed, isNull);
    expect(tester.widget<IconButton>(_next).onPressed, isNull);
    await tester.pumpWidget(_host(controller));
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byIcon(Icons.hourglass_empty_rounded), findsOneWidget);
    controller.update(buffering: true);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(_toggle).onPressed, isNotNull);
    expect(tester.widget<IconButton>(_next).onPressed, isNotNull);
  });

  testWidgets('Fullscreen uses shared status and preserves stop action', (
    tester,
  ) async {
    final controller = _StatusController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller, fullControls: true));
    await tester.pumpAndSettle();
    controller.update(busy: true);
    await tester.pumpAndSettle();
    expect(find.text('در حال آماده‌سازی موسیقی'), findsOneWidget);
    controller.update(buffering: true);
    await tester.pumpAndSettle();
    expect(find.text('در حال بارگذاری موسیقی'), findsOneWidget);
    controller.update(buffering: true, error: 'خطای پخش');
    await tester.pumpAndSettle();
    expect(find.text('خطای پخش'), findsOneWidget);
    expect(find.text('در حال بارگذاری موسیقی'), findsNothing);
    controller.update();
    await tester.pumpAndSettle();
    await tester.tap(find.text('توقف پخش'));
    await tester.pumpAndSettle();
    expect(controller.currentTrack, isNull);
    expect(tester.widget<IconButton>(_toggle).onPressed, isNull);
    expect(find.text('توقف پخش'), findsNothing);
  });
}
