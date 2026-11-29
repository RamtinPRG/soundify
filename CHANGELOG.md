# Changelog

## v2.0.0

### Interface and navigation

- Introduced the Midnight Editorial dark theme, Vazirmatn typography, shared color, layout, shape and animation tokens, and reusable UI components.
- Redesigned bottom navigation, app bars and adaptive navigation rail, with improved RTL behavior and screen transitions.
- Reorganized Home discovery, featured tracks, category browsing and music cards.
- Redesigned track details with adaptive artwork and track-specific playback actions.

### Playback

- Redesigned the mini-player, fullscreen player, seek bar, transport controls and playback queue.
- Added artwork-derived backgrounds, shared-artwork transitions, a decorative playback equalizer, swipe navigation and haptic feedback.
- Kept global playback controls separate from the song being viewed. Resume and retry of the current song preserve its existing queue.

### Search and library

- Added debounced search input, in-memory recent searches, suggestions, artist filtering, sorting and improved result and recovery states.
- Redesigned favorites and playlists, deterministic playlist artwork, playlist details, forms and management menus.
- Added favorite-state microinteractions and direct removal from the favorites collection.

### Authentication and settings

- Updated startup branding, onboarding, login, registration, OTP, password recovery and biometric unlock.
- Normalized Persian and Arabic verification-code numerals; improved accessible validation and submission feedback.
- Redesigned profile and security settings; added a persistent reduced-motion option and an About dialog with release version.
- Kept the existing authentication, token storage and biometric requirements.

### Quality and performance

- Added finite skeleton reveals, shared state illustrations, standardized library feedback, motion-aware dialogs, artwork reveals and reduced-motion loading cues.
- Added adaptive track metadata, selected contrast checks, thumbnail decode-size buckets and regression coverage.
- Fixed invalidation of artist-filtered search results when the authenticated session changes.
- Added reproducible quality checks and device QA documentation.

### Android distribution

- Version name: `2.0.0`; version code: `2`.
- Signed ARM64 release workflow checks application ID and certificate compatibility with v1.0.0, and produces a SHA-256 checksum.
- No backend migration or additional API endpoints are required by this UI redesign.

## v1.0.0

Initial Android release with authentication, online music catalog and search, favorites, playlists, streaming, shared mini-player, background playback, profile and security features.
