import 'dart:async';

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/playback_controller.dart';

/// A light, platform-provided cue for an accepted player action.
void playerSelectionFeedback() {
  unawaited(HapticFeedback.selectionClick());
}

/// Keep the transport buttons and artwork gestures subject to the same guards.
Future<void> skipPlayerTrack(
  PlaybackController controller, {
  required bool forward,
}) async {
  if (controller.isBusy || controller.currentTrack == null) return;
  if (forward ? !controller.hasNext : !controller.hasPrevious) return;
  playerSelectionFeedback();
  if (forward) {
    await controller.next();
  } else {
    await controller.previous();
  }
}

/// Recognizes only one drag axis. Other gestures (taps and perpendicular
/// scrolling) remain available to the child and surrounding scroll view.
/// The token invalidates a drag if its playback context changes mid-gesture.
class PlayerSwipeRegion extends StatefulWidget {
  const PlayerSwipeRegion({
    super.key,
    required this.axis,
    required this.onSwipe,
    required this.child,
    this.interactionToken,
  });

  static const double minimumTravel = 48;

  final Axis axis;
  final ValueChanged<double> onSwipe;
  final Widget child;
  final Object? interactionToken;

  @override
  State<PlayerSwipeRegion> createState() => _PlayerSwipeRegionState();
}

class _PlayerSwipeRegionState extends State<PlayerSwipeRegion> {
  double _travel = 0;
  bool _tracking = false;

  @override
  void didUpdateWidget(covariant PlayerSwipeRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.interactionToken != widget.interactionToken ||
        oldWidget.axis != widget.axis) {
      _cancel();
    }
  }

  void _start(DragStartDetails details) {
    _travel = 0;
    _tracking = true;
  }

  void _update(DragUpdateDetails details) {
    if (_tracking) _travel += details.primaryDelta ?? 0;
  }

  void _cancel() {
    _tracking = false;
    _travel = 0;
  }

  void _end(DragEndDetails details) {
    final travel = _travel;
    final accepted =
        _tracking && travel.abs() >= PlayerSwipeRegion.minimumTravel;
    _cancel();
    if (accepted) widget.onSwipe(travel);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.axis == Axis.horizontal;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      dragStartBehavior: DragStartBehavior.down,
      // Existing buttons expose the equivalent accessible actions.
      excludeFromSemantics: true,
      onHorizontalDragStart: horizontal ? _start : null,
      onHorizontalDragUpdate: horizontal ? _update : null,
      onHorizontalDragEnd: horizontal ? _end : null,
      onHorizontalDragCancel: horizontal ? _cancel : null,
      onVerticalDragStart: horizontal ? null : _start,
      onVerticalDragUpdate: horizontal ? null : _update,
      onVerticalDragEnd: horizontal ? null : _end,
      onVerticalDragCancel: horizontal ? null : _cancel,
      child: widget.child,
    );
  }
}
