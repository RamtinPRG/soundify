import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class PlaybackEqualizer extends StatefulWidget {
  const PlaybackEqualizer({super.key, required this.active});

  final bool active;

  static const barCount = 15;
  static const minBarHeight = 6.0;
  static const maxBarHeight = 48.0;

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
      duration: const Duration(seconds: 8),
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
    final shouldAnimate = widget.active && !_reducedMotion && _tickerEnabled;

    if (shouldAnimate) {
      if (!_clock.isAnimating) {
        _clock.repeat();
      }
    } else {
      _clock.stop();
    }
  }

  double _barHeight(int index, double phase) {
    const minHeight = PlaybackEqualizer.minBarHeight;
    const maxHeight = PlaybackEqualizer.maxBarHeight;

    if (!widget.active || !_tickerEnabled) {
      return minHeight;
    }

    final offset = index * 0.72;

    final wave1 = math.sin(phase * (4 + index % 5) + offset);

    final wave2 = math.sin(phase * (7 + index % 3) + offset * 2);

    final amplitude = (wave1 * 0.65 + wave2 * 0.35 + 1) / 2;

    final envelope =
        0.45 +
        0.55 * math.sin(math.pi * index / (PlaybackEqualizer.barCount - 1));

    return minHeight + (maxHeight - minHeight) * amplitude * envelope;
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      gradient: LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [color.withValues(alpha: 0.45), color],
      ),
    );

    return Semantics(
      label: widget.active ? 'نمایشگر پخش موسیقی' : 'نمایشگر غیرفعال',
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: Center(
            child: SizedBox(
              width: 260,
              height: 56,
              child: AnimatedBuilder(
                animation: _clock,
                builder: (context, child) {
                  final phase = _reducedMotion
                      ? 0.0
                      : _clock.value * 2 * math.pi;

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (
                        var index = 0;
                        index < PlaybackEqualizer.barCount;
                        index++
                      )
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Container(
                              key: ValueKey('equalizer-bar-$index'),
                              height: _barHeight(index, phase),
                              decoration: decoration,
                            ),
                          ),
                        ),
                    ],
                  );
                },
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
