import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A decorative playback indicator, not a measurement of the audio spectrum.
class PlaybackEqualizer extends StatefulWidget {
  const PlaybackEqualizer({super.key, required this.active});

  final bool active;

  static const barCount = 15;
  static const minBarHeight = 6.0;
  static const maxBarHeight = 48.0;
  static const loopDuration = Duration(seconds: 6);

  @override
  State<PlaybackEqualizer> createState() => _PlaybackEqualizerState();
}

class _PlaybackEqualizerState extends State<PlaybackEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  bool _reducedMotion = false;
  bool _tickerEnabled = true;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(
      vsync: this,
      duration: PlaybackEqualizer.loopDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    _tickerEnabled = TickerMode.valuesOf(context).enabled;
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant PlaybackEqualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    if (widget.active && !_reducedMotion && _tickerEnabled) {
      if (!_clock.isAnimating) _clock.repeat();
    } else {
      _clock.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active && _tickerEnabled;
    return Semantics(
      label: widget.active ? 'نمایشگر پخش موسیقی' : 'نمایشگر غیرفعال',
      child: ExcludeSemantics(
        child: Center(
          child: RepaintBoundary(
            child: SizedBox(
              width: 260,
              height: 56,
              child: CustomPaint(
                key: const ValueKey('equalizer-canvas'),
                painter: PlaybackEqualizerPainter(
                  clock: _clock,
                  active: active,
                  reducedMotion: _reducedMotion,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }
}

/// Paints a centered waveform without rebuilding or laying out 15 widgets
/// on every animation tick. Integer harmonics make the six-second loop seamless.
class PlaybackEqualizerPainter extends CustomPainter {
  PlaybackEqualizerPainter({
    required this.clock,
    required this.active,
    required this.reducedMotion,
    required this.color,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final bool active;
  final bool reducedMotion;
  final Color color;

  double barHeight(int index) {
    const minimum = PlaybackEqualizer.minBarHeight;
    const maximum = PlaybackEqualizer.maxBarHeight;
    if (!active) return minimum;

    final phase = reducedMotion ? 0.0 : clock.value * 2 * math.pi;
    final offset = index * 0.72;
    final slow = math.sin(phase * (3 + index % 4) + offset);
    final fast = math.sin(phase * (6 + index % 3) - offset * 1.3);
    final amplitude = (1 + 0.72 * slow + 0.28 * fast) / 2;
    final envelope =
        0.42 +
        0.58 * math.sin(math.pi * index / (PlaybackEqualizer.barCount - 1));
    return (minimum + (maximum - minimum) * amplitude * envelope)
        .clamp(minimum, maximum)
        .toDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final slot = size.width / PlaybackEqualizer.barCount;
    final width = math.min(8.0, slot * 0.58);
    final bounds = Offset.zero & size;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: active ? 0.92 : 0.35),
          color.withValues(alpha: active ? 0.48 : 0.35),
          color.withValues(alpha: active ? 0.92 : 0.35),
        ],
      ).createShader(bounds);

    for (var index = 0; index < PlaybackEqualizer.barCount; index++) {
      final height = math.min(barHeight(index), size.height);
      final rect = Rect.fromCenter(
        center: Offset(slot * (index + 0.5), size.height / 2),
        width: width,
        height: height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.min(width, height) / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant PlaybackEqualizerPainter oldDelegate) =>
      oldDelegate.clock != clock ||
      oldDelegate.active != active ||
      oldDelegate.reducedMotion != reducedMotion ||
      oldDelegate.color != color;
}
