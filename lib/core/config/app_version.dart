/// Release metadata shown in About. Keep the default synchronized with
/// pubspec.yaml at release time, or override it using --dart-define.
abstract final class SoundifyVersion {
  static const release = String.fromEnvironment(
    'SOUNDIFY_VERSION',
    defaultValue: '2.0.0+2',
  );
}
