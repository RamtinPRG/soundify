# Soundify

<p align="center">
  <img src="assets/branding/logo.png" alt="Soundify logo" width="120">
</p>

Soundify is an Android music-streaming application developed with Flutter and Dart for a mobile programming course. It connects to the course's music API and provides a Persian, right-to-left, dark-mode interface. Version 2.0 introduces the Midnight Editorial design system, with shared visual components and responsive layouts.

## Download

The signed Android ARM64 APK is distributed through the [GitHub Releases page](https://github.com/RamtinPRG/soundify/releases). Download `app-release.apk` from the v2.0.0 release once published. Check its checksum against `SHA256SUMS.txt`. Existing v1.0.0 installations can be upgraded in place when the application ID and signing certificate match. See [CHANGELOG.md](CHANGELOG.md) for release changes.

An internet connection and an account on the course server are required for normal use. Email verification and biometric enrollment depend on the server and the device respectively.

## Features

- Registration and login with input validation, email OTP verification and resend countdown, and two-stage password reset.
- Secure access/refresh-token storage, automatic token refresh, session isolation, biometric unlock, and root/emulator status display.
- Featured and latest tracks, categorized catalog browsing, track details, debounced online search with recent searches, local suggestions, artist filters, sorting and pagination.
- Favorites with direct removal from the library; playlist artwork, creation, editing, deletion and track management.
- Online audio streaming, play/pause, seeking, track navigation, automatic queue progression, and a shared mini-player.
- Fullscreen player with artwork-derived background colors, shared-artwork transitions, seek controls, queue display and a playback-aware animated equalizer (a visual indicator, not frequency analysis). Track details has its own contextual playback action.
- Background playback, media notifications, lock-screen controls, and audio interruption handling.
- First-launch onboarding, branded splash screen, redesigned authentication forms, profile and security settings, persistent reduced-motion preferences, and an About dialog.
- Responsive navigation, RTL-aware metadata, localized counts, accessible loading feedback, finite skeleton animations and shared empty/error states.

## Screenshots

See the [v2.0 screenshot directory and capture guide](docs/screenshots/README.md). Images in that directory are captured from the running application, not mockups.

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
│   ├── config/            # Release metadata
│   ├── design_system/     # Colors, typography, layout and motion tokens
│   ├── preferences/       # Persistent device-local UI preferences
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
assets/fonts/              # Vazirmatn typography and accompanying license
docs/qa/                   # Device and release-readiness checklists
docs/screenshots/          # Actual screenshot capture workflow
scripts/                   # Quality gate and release tooling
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
| `shared_preferences` | `^2.5.6` | Non-sensitive onboarding and UI preferences |
| `flutter_test` | Flutter SDK | Unit and widget testing |
| `flutter_lints` | `^6.0.0` | Static analysis rules |
| `flutter_launcher_icons` | `^0.14.4` | Launcher icon generation |
| `flutter_native_splash` | `^2.4.8` | Native splash-screen generation |

## Testing

```bash
flutter pub get
bash scripts/check-ui-v2.sh
# Optional coverage report:
flutter test --coverage
```

The quality gate checks static analysis, the full automated test suite, formatting and Git whitespace. See [visual](docs/qa/visual.md), [accessibility](docs/qa/accessibility.md), [viewports](docs/qa/viewports.md), [performance](docs/qa/performance.md) and [audio/security](docs/qa/audio-security.md) for manual checks.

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

For a compatible update of the official v1.0.0 release, use the original release keystore. Do not generate a replacement signing key for an in-place update. The app retains its original application ID, `com.example.soundify`. Version metadata is synchronized at `2.0.0+2` in `pubspec.yaml` and `SoundifyVersion`.

Place `aapt` and `apksigner` from the installed Android SDK Build Tools on your `PATH`. With the previously published v1 APK available locally and the working tree clean, run:

```bash
bash scripts/build-release-v2.sh /path/to/v1/app-release.apk
```

The script runs the quality gate, builds an ARM64 release APK, verifies the APK signature, compares the signer with v1, checks the package/version/ABI, and writes the APK, SHA-256 checksum and source commit under `build/release-v2/`.

For a local independently signed build (not an upgrade of the official APK):

```bash
flutter pub get
flutter build apk --release --target-platform android-arm64 \
    --build-name=2.0.0 --build-number=2 \
    --dart-define=SOUNDIFY_VERSION=2.0.0+2
```

Output: `build/app/outputs/flutter-apk/app-release.apk`.

The release resource keep file preserves the custom media-notification icon during Android resource shrinking. Leave it in place so notifications continue to work in optimized builds.

## Notes

- Music catalog availability, email OTP delivery and streaming depend on the course backend.
- The release APK targets ARM64; for emulator development, use an appropriate emulator architecture and a debug build.
- Android background playback is subject to audio focus, OS restrictions and device settings. A force-stop terminates playback.
- Soundify is a client application; the course API and its content are not included in this repository.
