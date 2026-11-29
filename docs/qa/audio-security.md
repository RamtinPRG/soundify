# Audio and security release checklist (local checks required)

Use disposable accounts A and B, test tracks and a supported physical Android
phone. Never record tokens, passwords, email verification codes or personal account
information in QA evidence. Existing automated session cleanup tests now cover the
artist-filtered search cache with a subscriber kept alive across account changes.

| Check | Expected outcome | Result |
| --- | --- | --- |
| Play, pause, seek, skip, queue boundary | Correct track and position; no duplicate actions | Pending |
| Notification controls, screen lock and headset | Correct state, intended background playback | Pending |
| Network interruption and retry | Recover or show readable error; no stale track | Pending |
| Audio interruptions (call / other media) | Audio focus respected | Pending |
| Logout during playback | Queue cleared and playback stopped | Pending |
| Token expiration during playback | Session expires and audio stops | Pending |
| Login as account B after A | No stale favorites, playlist, profile or search data | Pending |
| Biometric enable / cancel / fallback | Existing authentication policy enforced | Pending |
| Locked session / deep links | Cannot view authenticated content before unlock | Pending |
| Root / emulator status unavailable | Unknown, not a guarantee of security | Pending |
| Reduced motion and settings after logout | Device-local preference retained, account data cleared | Pending |

Run `flutter test test/core/auth test/core/network test/core/security test/features/player`
and the full suite. Mock playback tests do not exercise native audio services,
actual secure storage, Android biometrics or audio focus. Do not mark those checks
passed until exercised on device. This checklist is not a penetration test.
