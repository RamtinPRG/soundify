import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:soundify/core/design_system/colors.dart';

/// Use the same HTTPS URL and image-provider key as TrackArtwork.
String? artworkPaletteUrl(String? value) {
  final url = value?.trim();
  final uri = url == null ? null : Uri.tryParse(url);
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
      ? url
      : null;
}

/// Quantize straight RGBA pixels into RGB buckets. Favor colorful regions
/// slightly over neutral ones, but still account for their relative area.
Color? representativeArtworkColor(List<int> rgba) {
  final buckets = <int, _ColorBucket>{};
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    final r = rgba[i];
    final g = rgba[i + 1];
    final b = rgba[i + 2];
    final key = ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4);
    (buckets[key] ??= _ColorBucket()).add(r, g, b);
  }
  _ColorBucket? best;
  for (final bucket in buckets.values) {
    if (best == null || bucket.score > best.score) best = bucket;
  }
  return best?.color;
}

class _ColorBucket {
  int count = 0;
  int red = 0;
  int green = 0;
  int blue = 0;
  double score = 0;

  void add(int r, int g, int b) {
    count++;
    red += r;
    green += g;
    blue += b;
    final channels = [r, g, b]..sort();
    score += 1 + (channels.last - channels.first) / 255;
  }

  Color get color => Color.fromARGB(
    255,
    (red / count).round(),
    (green / count).round(),
    (blue / count).round(),
  );
}

/// Keep the fixed Midnight foreground colors readable. Only the background
/// is tinted; playback controls retain their original semantic colors.
Color artworkBackgroundTint(Color? seed) {
  if (seed == null) return SoundifyColors.surfaceRaised;
  const foregrounds = [
    SoundifyColors.textPrimary,
    SoundifyColors.textSecondary,
    SoundifyColors.primary,
    SoundifyColors.error,
  ];
  for (var step = 8; step >= 0; step--) {
    final tint = Color.lerp(
      SoundifyColors.canvas,
      seed.withValues(alpha: 1),
      step * 0.04,
    )!;
    final luminance = tint.computeLuminance();
    if (foregrounds.every(
      (foreground) =>
          (foreground.computeLuminance() + 0.05) / (luminance + 0.05) >= 5.0,
    )) {
      return tint;
    }
  }
  return SoundifyColors.canvas;
}

/// Session-local, bounded cache of colors, not decoded image handles. Failed
/// extraction is not cached; a later visit can retry. Concurrent requests for
/// the same URL share a single future.
class ArtworkPaletteCache {
  ArtworkPaletteCache({
    this.capacity = 32,
    Future<Color?> Function(String url)? loader,
  }) : assert(capacity > 0),
       _loader = loader ?? _loadArtworkColor;

  static final shared = ArtworkPaletteCache();

  final int capacity;
  final Future<Color?> Function(String url) _loader;
  final _colors = <String, Color>{};
  final _pending = <String, Future<Color?>>{};

  Color? cachedColor(String? coverUrl) => _colors[artworkPaletteUrl(coverUrl)];

  Future<Color?> colorFor(String? coverUrl) {
    final url = artworkPaletteUrl(coverUrl);
    if (url == null) return Future<Color?>.value();
    final cached = _colors.remove(url);
    if (cached != null) {
      _colors[url] = cached;
      return Future<Color?>.value(cached);
    }
    final pending = _pending[url];
    if (pending != null) return pending;
    final future = Future<Color?>.sync(() => _loader(url))
        .then<Color?>((color) {
          if (color != null) {
            _colors[url] = color;
            while (_colors.length > capacity) {
              _colors.remove(_colors.keys.first);
            }
          }
          return color;
        }, onError: (Object error, StackTrace stackTrace) => null)
        .whenComplete(() {
          _pending.remove(url);
        });
    _pending[url] = future;
    return future;
  }
}

Future<ImageInfo?> _firstFrame(String url) async {
  final stream = NetworkImage(url).resolve(ImageConfiguration.empty);
  final result = Completer<ImageInfo?>();
  final listener = ImageStreamListener(
    (info, synchronousCall) {
      if (result.isCompleted) {
        info.dispose();
      } else {
        result.complete(info);
      }
    },
    onError: (error, stackTrace) {
      if (!result.isCompleted) result.complete(null);
    },
  );
  final timer = Timer(const Duration(seconds: 10), () {
    if (!result.isCompleted) result.complete(null);
  });
  try {
    stream.addListener(listener);
    return await result.future;
  } finally {
    timer.cancel();
    stream.removeListener(listener);
  }
}

Future<Color?> _loadArtworkColor(String url) async {
  final info = await _firstFrame(url);
  if (info == null) return null;
  try {
    const side = 32;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImageRect(
      info.image,
      ui.Rect.fromLTWH(
        0,
        0,
        info.image.width.toDouble(),
        info.image.height.toDouble(),
      ),
      const ui.Rect.fromLTWH(0, 0, 32, 32),
      ui.Paint()..filterQuality = ui.FilterQuality.low,
    );
    final picture = recorder.endRecording();
    try {
      final sample = await picture.toImage(side, side);
      try {
        final pixels = await sample.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        return pixels == null
            ? null
            : representativeArtworkColor(
                pixels.buffer.asUint8List(
                  pixels.offsetInBytes,
                  pixels.lengthInBytes,
                ),
              );
      } finally {
        sample.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    info.dispose();
  }
}
