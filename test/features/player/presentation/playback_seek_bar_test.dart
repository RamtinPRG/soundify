import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/soundify_theme.dart';
import 'package:soundify/features/player/presentation/widgets/playback_controls.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

import '../../../support/test_playback_controller.dart';

class _SeekController extends TestPlaybackController {
  _SeekController()
    : super(
        tracks: const [
          Track(id: 'one', durationSeconds: 240),
          Track(id: 'two', durationSeconds: 180),
        ],
      );

  Duration actualPosition = const Duration(seconds: 60);
  bool durationKnown = true;
  bool busy = false;
  bool ready = true;
  final requests = <Duration>[];
  Completer<void>? pending;

  @override
  Duration get position => actualPosition;
  @override
  Duration? get duration => durationKnown ? super.duration : null;
  @override
  bool get isBusy => busy;
  @override
  bool get canResume => ready && super.canResume;

  void update({Duration? position, bool? known, bool? isBusy, bool? canSeek}) {
    actualPosition = position ?? actualPosition;
    durationKnown = known ?? durationKnown;
    busy = isBusy ?? busy;
    ready = canSeek ?? ready;
    notifyListeners();
  }

  @override
  Future<void> seek(Duration position) async {
    requests.add(position);
    final wait = pending;
    if (wait != null) await wait.future;
  }
}

Widget _host(_SeekController controller, {double scale = 1}) => MaterialApp(
  theme: SoundifyTheme.dark,
  home: Scaffold(
    body: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Center(child: PlaybackSeekBar(controller: controller)),
        ),
      ),
    ),
  ),
);

final _slider = find.byKey(const ValueKey('playback-seek-slider'));
Slider _read(WidgetTester tester) => tester.widget<Slider>(_slider);

void main() {
  testWidgets('Timeline labels and semantic values follow actual duration', (
    tester,
  ) async {
    final controller = _SeekController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    expect(_read(tester).value, 60000);
    expect(_read(tester).max, 240000);
    expect(find.text('1:00 / 4:00'), findsOneWidget);
    expect(find.text('-3:00'), findsOneWidget);
    expect(Directionality.of(tester.element(_slider)), TextDirection.ltr);
    expect(_read(tester).semanticFormatterCallback!(90000), '1:30 از 4:00');
    controller.update(position: const Duration(seconds: 300));
    await tester.pump();
    expect(_read(tester).value, 240000);
    expect(find.text('-0:00'), findsOneWidget);
  });

  testWidgets('Drag preview survives playback ticks and commits one seek', (
    tester,
  ) async {
    final controller = _SeekController()..pending = Completer<void>();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    _read(tester).onChangeStart!(60000);
    _read(tester).onChanged!(120000);
    await tester.pump();
    controller.update(position: const Duration(seconds: 65));
    await tester.pump();
    expect(_read(tester).value, 120000);
    expect(find.text('2:00 / 4:00'), findsOneWidget);
    expect(controller.requests, isEmpty);
    _read(tester).onChangeEnd!(120000);
    await tester.pump();
    expect(controller.requests, [const Duration(seconds: 120)]);
    expect(_read(tester).value, 120000);
    expect(_read(tester).onChanged, isNull);
    controller.update(position: const Duration(seconds: 120));
    controller.pending!.complete();
    await tester.pumpAndSettle();
    expect(_read(tester).value, 120000);
    expect(_read(tester).onChanged, isNotNull);
  });

  testWidgets('Changing track or becoming busy invalidates old gestures', (
    tester,
  ) async {
    final controller = _SeekController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    _read(tester).onChangeStart!(60000);
    _read(tester).onChanged!(150000);
    final oldEnd = _read(tester).onChangeEnd!;
    await controller.next();
    await tester.pump();
    oldEnd(150000);
    await tester.pump();
    expect(controller.requests, isEmpty);
    expect(_read(tester).max, 180000);
    expect(_read(tester).value, 60000);
    _read(tester).onChangeStart!(60000);
    _read(tester).onChanged!(90000);
    final interruptedEnd = _read(tester).onChangeEnd!;
    controller.update(isBusy: true);
    await tester.pump();
    expect(_read(tester).onChanged, isNull);
    controller.update(isBusy: false);
    await tester.pump();
    interruptedEnd(90000);
    await tester.pump();
    expect(controller.requests, isEmpty);
  });

  testWidgets('Unknown duration and unavailable source disable seeking', (
    tester,
  ) async {
    final controller = _SeekController()..durationKnown = false;
    addTearDown(controller.dispose);
    await tester.pumpWidget(_host(controller));
    expect(_read(tester).onChanged, isNull);
    expect(_read(tester).value, 0);
    expect(find.text('1:00 / --:--'), findsOneWidget);
    expect(find.text('--:--'), findsOneWidget);
    controller.update(known: true, canSeek: false);
    await tester.pump();
    expect(_read(tester).onChanged, isNull);
    controller.update(canSeek: true, position: const Duration(seconds: -1));
    await tester.pump();
    expect(_read(tester).value, 0);
    expect(_read(tester).onChanged, isNotNull);
  });

  testWidgets('Real slider tap works with enlarged text in a narrow window', (
    tester,
  ) async {
    final controller = _SeekController();
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(240, 600);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_host(controller, scale: 2));
    await tester.tap(_slider);
    await tester.pumpAndSettle();
    expect(controller.requests, hasLength(1));
    expect(controller.requests.single.inSeconds, closeTo(120, 2));
    expect(tester.takeException(), isNull);
  });
}
