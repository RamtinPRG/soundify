# Soundify v2.0 screenshot capture

Capture actual screens of the signed v2.0.0 Android build, not design mockups or v1 screenshots. Use a consistent portrait device, display scaling and dark theme. Landscape/tablet captures are optional. Record the device and logical resolution in this file if useful.

Use a permitted demo account and catalog content. Do not capture verification codes, passwords, tokens, personal account details, notifications or other private data. Review images before adding them to the public repository. Use demo playlists and metadata instead of sharing private listening history.

## Capture

With USB debugging enabled and a single authorized test device connected, navigate to each screen and wait until it is stable. When more than one device is connected, set `ANDROID_SERIAL` to the test device's serial locally. Run from the repository:

```bash
bash scripts/capture-release-screen.sh home
```

Repeat for these screen names, navigating before each command:

| Name | Screen |
| --- | --- |
| `onboarding` | First-launch introduction (optional) |
| `login` | Empty login form |
| `registration` | Empty registration form (optional) |
| `home` | Discovery home |
| `search` | Search with results |
| `favorites` | Favorites collection |
| `playlists` | Playlist collection |
| `playlist-details` | A demo playlist |
| `track-details` | Redesigned song details |
| `now-playing` | Fullscreen player |
| `queue` | Playback queue (optional) |
| `profile` | Demo profile (optional; no personal data) |
| `security` | Security settings (optional) |
| `preferences` | Application preferences (optional) |
| `about` | About showing 2.0.0+2 (optional) |

The script saves PNGs directly in this directory without modifying their pixels. It does not navigate the app or create screenshots on its own. Check every captured file visually. Add only images you intend to publish, together with this guide.
