import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:soundify/core/design_system/spacing.dart';
import 'package:soundify/core/design_system/typography.dart';

import '../../../tracks/presentation/track_formatters.dart';
import '../../data/playback_controller.dart';
import 'playback_transport.dart';

class PlaybackControls extends StatelessWidget {
  const PlaybackControls({
    super.key,
    required this.controller,
    this.large = false,
  });

  final PlaybackController controller;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final hasTrack = controller.currentTrack != null;
        final busy = controller.isBusy;
        final status = playbackStatusMessage(controller);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlaybackSeekBar(
              key: ValueKey((
                controller.currentIndex,
                controller.currentTrackId,
              )),
              controller: controller,
            ),

            const SizedBox(height: 12),

            PlaybackTransport(controller: controller, large: large),

            const SizedBox(height: 8),

            if (status != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    status,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: controller.errorMessage != null
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),

            if (hasTrack)
              TextButton.icon(
                onPressed: busy ? null : () => unawaited(controller.stop()),
                icon: const Icon(Icons.stop_circle_outlined),
                label: const Text('توقف پخش'),
              ),
          ],
        );
      },
    );
  }
}

class PlaybackSeekBar extends StatefulWidget {
  const PlaybackSeekBar({super.key, required this.controller});

  final PlaybackController controller;

  @override
  State<PlaybackSeekBar> createState() => _PlaybackSeekBarState();
}

class _PlaybackSeekBarState extends State<PlaybackSeekBar> {
  double? _previewMs;
  bool _dragging = false;
  bool _seeking = false;
  int _generation = 0;
  (int?, String?)? _track;

  PlaybackController get _controller => widget.controller;
  int get _durationMs => _controller.duration?.inMilliseconds ?? 0;
  (int?, String?) get _identity =>
      (_controller.currentIndex, _controller.currentTrackId);
  bool get _available =>
      _controller.currentTrack != null &&
      _durationMs > 0 &&
      _controller.canResume &&
      !_controller.isBusy;

  @override
  void initState() {
    super.initState();
    _track = _identity;
    _controller.addListener(_onPlaybackChanged);
  }

  @override
  void didUpdateWidget(covariant PlaybackSeekBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.controller, _controller)) {
      oldWidget.controller.removeListener(_onPlaybackChanged);
      _resetPreview();
      _track = _identity;
      _controller.addListener(_onPlaybackChanged);
    }
  }

  void _resetPreview() {
    _generation++;
    _dragging = false;
    _seeking = false;
    _previewMs = null;
  }

  void _onPlaybackChanged() {
    setState(() {
      if (_track != _identity || !_available) {
        _resetPreview();
      }
      _track = _identity;
    });
  }

  double _clamp(double value) =>
      value.clamp(0.0, _durationMs.toDouble()).toDouble();

  void _begin(double value) {
    if (!mounted || !_available || _seeking) return;
    setState(() {
      _dragging = true;
      _previewMs = _clamp(value);
    });
  }

  void _change(double value) {
    if (!mounted || !_dragging || !_available) return;
    setState(() => _previewMs = _clamp(value));
  }

  Future<void> _commit(double value) async {
    // An interrupted gesture must never seek a newly selected track.
    if (!mounted || !_dragging || !_available || _track != _identity) return;
    final target = _clamp(value);
    final generation = ++_generation;
    setState(() {
      _dragging = false;
      _seeking = true;
      _previewMs = target;
    });
    try {
      await _controller.seek(Duration(milliseconds: target.round()));
    } finally {
      if (mounted && generation == _generation) {
        setState(_resetPreview);
      }
    }
  }

  String _time(double milliseconds) =>
      formatTrackDuration(milliseconds ~/ 1000);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final knownDuration = _durationMs > 0;
    final elapsed = _controller.position.inMilliseconds.toDouble();
    final current = knownDuration
        ? _clamp(_previewMs ?? elapsed)
        : elapsed.clamp(0.0, double.infinity).toDouble();
    final canSeek = _available && !_seeking;
    final elapsedText = _time(current);
    final totalText = knownDuration ? _time(_durationMs.toDouble()) : '--:--';
    final remainingText = knownDuration
        ? '-${_time(_durationMs - current)}'
        : '--:--';
    final labelStyle = SoundifyTypography.caption.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: 'موقعیت پخش',
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                activeTrackColor: colors.primary,
                inactiveTrackColor: colors.outlineVariant,
                thumbColor: colors.primary,
              ),
              child: Slider(
                key: const ValueKey('playback-seek-slider'),
                min: 0,
                max: knownDuration ? _durationMs.toDouble() : 1,
                value: knownDuration ? current : 0,
                semanticFormatterCallback: (value) => knownDuration
                    ? '${_time(value)} از $totalText'
                    : 'مدت آهنگ نامشخص',
                onChangeStart: canSeek ? _begin : null,
                onChanged: canSeek ? _change : null,
                onChangeEnd: canSeek
                    ? (value) => unawaited(_commit(value))
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SoundifySpacing.sm),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: SoundifySpacing.xs,
              runSpacing: SoundifySpacing.xxs,
              children: [
                Text(
                  '$elapsedText / $totalText',
                  key: const ValueKey('playback-elapsed-time'),
                  style: labelStyle,
                ),
                Text(
                  remainingText,
                  key: const ValueKey('playback-remaining-time'),
                  style: labelStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onPlaybackChanged);
    super.dispose();
  }
}
