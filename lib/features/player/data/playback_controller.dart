import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../tracks/data/models/track.dart';
import 'track_stream_url.dart';

class PlaybackController extends ChangeNotifier {
  PlaybackController({AudioPlayer? player})
    : _player =
          player ??
          AudioPlayer(
            handleInterruptions: true,
            handleAudioSessionActivation: true,
            androidApplyAudioAttributes: true,
          ) {
    _stateSubscription = _player.playerStateStream.listen((_) => _notify());

    _positionSubscription = _player.positionStream.listen((position) {
      _position = position;
      _notify();
    });

    _durationSubscription = _player.durationStream.listen((duration) {
      _duration = duration;
      _notify();
    });

    _indexSubscription = _player.currentIndexStream.listen((index) {
      _currentIndex = index;
      _position = _player.position;
      _duration = _player.duration;
      _notify();
    });

    _errorSubscription = _player.errorStream.listen((error) {
      _errorMessage = 'خطا در پخش آهنگ';
      _notify();
    });
  }

  final AudioPlayer _player;

  late final StreamSubscription<PlayerState> _stateSubscription;
  late final StreamSubscription<Duration> _positionSubscription;
  late final StreamSubscription<Duration?> _durationSubscription;
  late final StreamSubscription<int?> _indexSubscription;
  late final StreamSubscription<PlayerException> _errorSubscription;

  List<Track> _queue = const [];
  int? _currentIndex;

  Duration _position = Duration.zero;
  Duration? _duration;

  String? _errorMessage;

  bool _busy = false;
  bool _sourceReady = false;
  bool _disposed = false;
  int _generation = 0;

  // Public playback state

  List<Track> get queue => _queue;
  int? get currentIndex => _currentIndex;

  Track? get currentTrack {
    final index = _currentIndex;

    if (index == null || index < 0 || index >= _queue.length) {
      return null;
    }

    return _queue[index];
  }

  String? get currentTrackId => currentTrack?.id;

  Duration get position => _position;
  Duration? get duration => _duration;

  String? get errorMessage => _errorMessage;
  bool get isBusy => _busy;

  bool get isPlaying =>
      _player.playing && _player.processingState != ProcessingState.completed;

  bool get isBuffering =>
      _player.processingState == ProcessingState.loading ||
      _player.processingState == ProcessingState.buffering;

  bool get isCompleted => _player.processingState == ProcessingState.completed;

  bool get hasNext => _sourceReady && _player.hasNext;

  bool get hasPrevious => _sourceReady && _player.hasPrevious;

  bool get canResume => _sourceReady;

  bool _isCurrent(int generation) => !_disposed && _generation == generation;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // We don't await AudioPlayer.play() in the
  // UI because it may remain pending until
  // playback stops or completes.
  void _startPlayback(int generation) {
    unawaited(_playInBackground(generation));
  }

  Future<void> _playInBackground(int generation) async {
    try {
      await _player.play();
    } catch (_) {
      if (!_isCurrent(generation)) return;

      _errorMessage = 'خطا در پخش موسیقی';
      _notify();
    }
  }

  Uri? _artworkUri(String? url) {
    if (url == null || url.trim().isEmpty) {
      return null;
    }

    final uri = Uri.tryParse(url.trim());

    if (uri == null || !uri.hasAuthority || uri.scheme != 'https') {
      return null;
    }

    return uri;
  }

  AudioSource _createAudioSource(Track track) {
    final streamUri = Uri.parse(trackStreamUrl(track.id));

    return AudioSource.uri(
      streamUri,
      tag: MediaItem(
        id: track.id,
        title: track.title ?? 'بدون عنوان',
        artist: track.artist ?? 'هنرمند نامشخص',
        album: track.album,
        duration: track.duration,
        artUri: _artworkUri(track.coverUrl),
      ),
    );
  }

  // Play a single track, preserving the existing
  // queue when resuming the current track.
  Future<void> play(Track track) async {
    if (_disposed || _busy) return;

    if (_sourceReady && currentTrackId == track.id) {
      await resume();
      return;
    }

    await playQueue([track]);
  }

  // Load an entire queue and start at initialIndex.
  Future<void> playQueue(List<Track> tracks, {int initialIndex = 0}) async {
    if (_disposed || _busy) return;

    if (tracks.isEmpty) {
      throw ArgumentError('Playback queue cannot be empty.');
    }

    RangeError.checkValueInInterval(
      initialIndex,
      0,
      tracks.length - 1,
      'initialIndex',
    );

    // Validate all IDs before changing the player.
    final sources = tracks.map(_createAudioSource).toList(growable: false);

    final generation = ++_generation;

    _busy = true;
    _sourceReady = false;
    _errorMessage = null;

    _queue = List<Track>.unmodifiable(tracks);
    _currentIndex = initialIndex;
    _position = Duration.zero;
    _duration = null;

    _notify();

    try {
      await _player.stop();

      if (!_isCurrent(generation)) return;

      await _player.setAudioSources(
        sources,
        initialIndex: initialIndex,
        initialPosition: Duration.zero,
        preload: true,
      );

      if (!_isCurrent(generation)) return;

      _sourceReady = true;
      _currentIndex = _player.currentIndex ?? initialIndex;
      _duration = _player.duration;

      _startPlayback(generation);
    } catch (_) {
      if (!_isCurrent(generation)) return;

      _sourceReady = false;
      _errorMessage = 'بارگذاری صف پخش انجام نشد';
    } finally {
      if (_isCurrent(generation)) {
        _busy = false;
        _notify();
      }
    }
  }

  Future<void> resume() async {
    if (_disposed || _busy || !_sourceReady) return;

    final generation = _generation;

    try {
      if (isCompleted) {
        await _player.seek(Duration.zero, index: _player.currentIndex ?? 0);
      }

      if (!_isCurrent(generation)) return;

      _errorMessage = null;
      _startPlayback(generation);
      _notify();
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _errorMessage = 'ادامه پخش انجام نشد';
      _notify();
    }
  }

  Future<void> pause() async {
    if (_disposed || _busy || !_sourceReady) return;

    _busy = true;
    _notify();

    try {
      await _player.pause();
    } catch (_) {
      _errorMessage = 'توقف موقت انجام نشد';
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> seek(Duration position) async {
    if (_disposed || _busy || !_sourceReady) return;

    try {
      await _player.seek(position);
    } catch (_) {
      _errorMessage = 'جابه‌جایی در آهنگ انجام نشد';
      _notify();
    }
  }

  Future<void> next() async {
    if (_disposed || _busy || !hasNext) return;

    _busy = true;
    _notify();

    try {
      await _player.seekToNext();
      _position = _player.position;
      _duration = _player.duration;
    } catch (_) {
      _errorMessage = 'رفتن به آهنگ بعدی انجام نشد';
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> previous() async {
    if (_disposed || _busy || !hasPrevious) return;

    _busy = true;
    _notify();

    try {
      await _player.seekToPrevious();
      _position = _player.position;
      _duration = _player.duration;
    } catch (_) {
      _errorMessage = 'رفتن به آهنگ قبلی انجام نشد';
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> jumpTo(int index) async {
    if (_disposed || _busy) return;

    if (index < 0 || index >= _queue.length) {
      return;
    }

    // Reload the queue if its previous loading failed.
    if (!_sourceReady) {
      await playQueue(_queue, initialIndex: index);
      return;
    }

    final generation = _generation;

    _busy = true;
    _errorMessage = null;
    _notify();

    try {
      await _player.seek(Duration.zero, index: index);

      if (!_isCurrent(generation)) return;

      _currentIndex = _player.currentIndex ?? index;
      _position = _player.position;
      _duration = _player.duration;

      if (!_player.playing) {
        _startPlayback(generation);
      }
    } catch (_) {
      if (!_isCurrent(generation)) return;

      _errorMessage = 'پخش آهنگ انتخاب‌شده انجام نشد';
    } finally {
      if (_isCurrent(generation)) {
        _busy = false;
        _notify();
      }
    }
  }

  Future<void> stop() async {
    if (_disposed) return;

    final generation = ++_generation;

    _busy = true;
    _sourceReady = false;
    _queue = const [];
    _currentIndex = null;
    _position = Duration.zero;
    _duration = null;
    _errorMessage = null;

    _notify();

    try {
      await _player.stop();
    } catch (_) {
      // Keep the UI cleared even if stop fails.
    } finally {
      if (_isCurrent(generation)) {
        _busy = false;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    ++_generation;

    unawaited(_stateSubscription.cancel());
    unawaited(_positionSubscription.cancel());
    unawaited(_durationSubscription.cancel());
    unawaited(_indexSubscription.cancel());
    unawaited(_errorSubscription.cancel());

    unawaited(_player.dispose());

    super.dispose();
  }
}

final playbackControllerProvider = Provider<PlaybackController>((ref) {
  final controller = PlaybackController();

  ref.onDispose(controller.dispose);

  return controller;
});
