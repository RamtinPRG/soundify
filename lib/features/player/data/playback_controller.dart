import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../tracks/data/models/track.dart';
import 'track_stream_url.dart';

class PlaybackController extends ChangeNotifier {
  PlaybackController({AudioPlayer? player})
    : _player = player ?? AudioPlayer() {
    _subscription = _player.playerStateStream.listen(
      (_) => _notify(),
      onError: (Object error, StackTrace stackTrace) {
        _errorMessage = 'خطا در پخش موسیقی';
        _notify();
      },
    );
  }

  final AudioPlayer _player;
  late final StreamSubscription<PlayerState> _subscription;

  String? _currentTrackId;
  String? _errorMessage;

  bool _busy = false;
  bool _sourceReady = false;
  bool _disposed = false;
  int _generation = 0;

  String? get currentTrackId => _currentTrackId;
  String? get errorMessage => _errorMessage;
  bool get isBusy => _busy;

  bool get isPlaying =>
      _player.playing && _player.processingState != ProcessingState.completed;

  bool get isBuffering =>
      _player.processingState == ProcessingState.loading ||
      _player.processingState == ProcessingState.buffering;

  bool get isCompleted => _player.processingState == ProcessingState.completed;

  bool _isCurrent(int generation) => !_disposed && _generation == generation;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> play(Track track) async {
    if (_disposed || _busy) return;

    final generation = ++_generation;

    _busy = true;
    _errorMessage = null;
    _notify();

    try {
      if (_currentTrackId != track.id || !_sourceReady) {
        _currentTrackId = track.id;
        _sourceReady = false;

        await _player.stop();

        if (!_isCurrent(generation)) return;

        await _player.setUrl(trackStreamUrl(track.id));

        if (!_isCurrent(generation)) return;

        _sourceReady = true;
      } else if (isCompleted) {
        // Replay from the beginning.
        await _player.seek(Duration.zero);
      }

      if (!_isCurrent(generation)) return;

      // play() can remain pending until playback ends.
      // Do not await it here.
      unawaited(
        _player.play().catchError((Object error, StackTrace stackTrace) {
          if (!_isCurrent(generation)) return;

          _errorMessage = 'خطا در پخش موسیقی';
          _notify();
        }),
      );
    } catch (_) {
      if (!_isCurrent(generation)) return;

      _sourceReady = false;
      _errorMessage = 'بارگذاری آهنگ انجام نشد';
    } finally {
      if (_isCurrent(generation)) {
        _busy = false;
        _notify();
      }
    }
  }

  Future<void> pause() async {
    if (_disposed || _busy) return;

    _busy = true;
    _notify();

    try {
      await _player.pause();
    } catch (_) {
      _errorMessage = 'توقف موقت پخش انجام نشد';
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> stop() async {
    if (_disposed) return;

    // Cancel pending playback operations.
    ++_generation;

    _currentTrackId = null;
    _sourceReady = false;
    _errorMessage = null;
    _busy = false;
    _notify();

    try {
      await _player.stop();
    } catch (_) {
      // The player is being stopped; leave the UI reset.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    ++_generation;

    unawaited(_subscription.cancel());
    unawaited(_player.dispose());

    super.dispose();
  }
}

final playbackControllerProvider = Provider<PlaybackController>((ref) {
  final controller = PlaybackController();

  ref.onDispose(controller.dispose);

  return controller;
});
