# Soundify

<p align="center">
  <img src="assets/branding/logo.png" alt="Soundify logo" width="120">
</p>

Soundify is an Android music-streaming application developed with Flutter and Dart for a mobile programming course. It connects to the course's music API and provides a Persian, right-to-left, dark-mode interface.

## Download

The Android ARM64 APK is distributed through the [GitHub Releases page](https://github.com/RamtinPRG/soundify/releases). Download `app-release.apk` from the published release and install it on an ARM64 Android device. The device may ask you to allow installation from the selected source.

An internet connection and an account on the course server are required for normal use. Email verification and biometric enrollment depend on the server and the device respectively.

## Features

- Registration and login with input validation, email OTP verification and resend countdown, and two-stage password reset.
- Secure access/refresh-token storage, automatic token refresh, session isolation, biometric unlock, and root/emulator status display.
- Featured and latest tracks, categorized catalog browsing, track details, debounced online search and pagination.
- Favorites and playlist creation, editing, deletion, and track management.
- Online audio streaming, play/pause, seeking, track navigation, automatic queue progression, and a shared mini-player.
- Fullscreen player with artwork, queue display and a playback-aware animated equalizer (a visual indicator, not frequency analysis).
- Background playback, media notifications, lock-screen controls, and audio interruption handling.
- First-launch onboarding, branded splash screen, profile and security settings, Persian localization, and responsive category layouts.

## Prerequisites

- Flutter 3.50 development environment compatible with the dependencies in `pubspec.lock` and Dart SDK constraint `^3.14.0`.
- Android SDK, Android SDK Platform Tools, and a compatible JDK (the project targets Java 17 bytecode).
- A physical Android device or Android emulator. A physical device with enrolled biometrics is recommended for biometric and background-playback testing.
- Git and an internet connection.

Run `flutter doctor -v` to check your local toolchain.

## Run locally

```bash
git clone https://github.com/RamtinPRG/soundify.git
cd soundify
flutter pub get
flutter devices
flutter run -d <device-id>
```

The API base URL is configured in `lib/core/network/api_client.dart`:

- API: https://soundify.easyfound.ir/api/v1
- API documentation: https://soundify.easyfound.ir/docs

No private API key is required to build the client. Use a valid account for authenticated endpoints. The app stores credentials locally using secure storage; do not include credentials in the repository.

## Architecture

The project uses a feature-based structure, Riverpod for state management, repositories for API access, and GoRouter for navigation and authentication redirects.

```text
lib/
├── main.dart              # Audio service and application initialization
├── app.dart               # Theme, localization and root providers
├── core/
│   ├── auth/              # Session, biometric authentication and cleanup
│   ├── network/           # Dio client, interceptor and error conversion
│   ├── router/            # Route guards and navigation shell
│   ├── security/          # Device security checks
│   ├── storage/           # Secure credential storage
│   └── widgets/           # Shared UI widgets
└── features/
    ├── auth/
    ├── favorites/
    ├── home/
    ├── library/
    ├── onboarding/
    ├── player/
    ├── playlists/
    ├── profile/
    ├── search/
    └── tracks/

test/                      # Unit and widget regression tests
android/                   # Android native setup and release configuration
assets/branding/           # Application branding
```

The API client handles request configuration and error conversion. The authentication interceptor uses a separate client for token refresh, shares concurrent refresh operations within a session, and rejects obsolete requests when the session changes. Token operations are serialized. Session cleanup stops playback and invalidates account-dependent providers. The playback controller owns the shared audio player and queue; `just_audio_background` integrates the Android media service.

## Dependencies

Constraints below are from `pubspec.yaml`; resolved versions are recorded in `pubspec.lock`.

| Package | Version constraint | Purpose |
| --- | --- | --- |
| `material_ui` | `^1.1.0` | Material widgets and localization |
| `cupertino_icons` | `^2.0.0` | Cupertino icon assets |
| `dio` | `^5.11.1` | HTTP client and interceptors |
| `flutter_riverpod` | `^3.5.0` | Dependency injection and state management |
| `go_router` | `^18.1.4` | Navigation and route guards |
| `flutter_secure_storage` | `^11.2.0` | Secure credential storage |
| `local_auth` | `^3.0.2` | Biometric authentication |
| `safe_device` | `^1.4.1` | Device security status |
| `just_audio` | `^0.10.6` | Streaming and playback |
| `just_audio_background` | `^0.0.1-beta.17` | Background playback and media notifications |
| `audio_session` | `^0.2.4` | Audio focus and interruption configuration |
| `shared_preferences` | `^2.5.6` | Non-sensitive onboarding preferences |
| `flutter_test` | Flutter SDK | Unit and widget testing |
| `flutter_lints` | `^6.0.0` | Static analysis rules |
| `flutter_launcher_icons` | `^0.14.4` | Launcher icon generation |
| `flutter_native_splash` | `^2.4.8` | Native splash-screen generation |

## Testing

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter test --coverage
```

Tests cover networking, token-refresh failures and concurrency, session cleanup, provider lifecycles, repositories, navigation, onboarding, profile, library, and player widgets. Network regression tests use mocked responses. Device-level checks are still needed for actual streaming, biometrics, notifications, background playback and Android release behavior.

## Build a release APK

Release signing requires a local Android keystore and `android/key.properties`. If you are building your own release, generate your own keystore and populate the following properties with your local values:

```properties
storeFile=/absolute/path/to/your-release.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=YOUR_KEY_ALIAS
keyPassword=YOUR_KEY_PASSWORD
```

The signing files are excluded from Git. Never commit them or distribute the release private key. A separately signed build cannot replace an installation signed by a different key without uninstalling it first (which clears local app data).

```bash
flutter pub get
flutter build apk --release --target-platform android-arm64
```

Output: `build/app/outputs/flutter-apk/app-release.apk`.

The release resource keep file preserves the custom media-notification icon during Android resource shrinking. Leave it in place so notifications continue to work in optimized builds.

## Notes

- Music catalog availability, email OTP delivery and streaming depend on the course backend.
- The release APK targets ARM64; for emulator development, use an appropriate emulator architecture and a debug build.
- Android background playback is subject to audio focus, OS restrictions and device settings. A force-stop terminates playback.
- Soundify is a client application; the course API and its content are not included in this repository.
