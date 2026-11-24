import 'package:flutter/foundation.dart';

import 'package:soundify/features/player/data/playback_controller.dart';
import 'package:soundify/features/tracks/data/models/track.dart';

class TestPlaybackController extends ChangeNotifier
    implements PlaybackController {
  TestPlaybackController({List<Track> tracks = const [], bool playing = false})
    : _tracks = tracks,
      _index = tracks.isEmpty ? null : 0,
      _playing = tracks.isNotEmpty && playing;

  final List<Track> _tracks;

  int? _index;
  bool _playing;

  @override
  List<Track> get queue => _index == null ? const [] : _tracks;

  @override
  int? get currentIndex => _index;

  @override
  Track? get currentTrack {
    final index = _index;

    return index == null ? null : _tracks[index];
  }

  @override
  String? get currentTrackId => currentTrack?.id;

  @override
  bool get isPlaying => _playing;

  @override
  bool get isBusy => false;

  @override
  bool get isBuffering => false;

  @override
  bool get isCompleted => false;

  @override
  bool get canResume => currentTrack != null;

  @override
  bool get hasNext => _index != null && _index! < _tracks.length - 1;

  @override
  bool get hasPrevious => _index != null && _index! > 0;

  @override
  String? get errorMessage => null;

  @override
  Duration get position =>
      currentTrack == null ? Duration.zero : const Duration(seconds: 60);

  @override
  Duration? get duration => currentTrack?.duration;

  @override
  Future<void> pause() async {
    _playing = false;
    notifyListeners();
  }

  @override
  Future<void> resume() async {
    if (currentTrack == null) return;

    _playing = true;
    notifyListeners();
  }

  @override
  Future<void> next() async {
    if (!hasNext) return;

    _index = _index! + 1;
    notifyListeners();
  }

  @override
  Future<void> previous() async {
    if (!hasPrevious) return;

    _index = _index! - 1;
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    _index = null;
    _playing = false;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}
