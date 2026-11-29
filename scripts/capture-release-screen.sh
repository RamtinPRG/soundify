#!/usr/bin/env bash
set -euo pipefail
cd -- "$(git rev-parse --show-toplevel)"
if [[ $# != 1 ]]; then
    echo 'Usage: bash scripts/capture-release-screen.sh <screen-name>' >&2
    exit 2
fi
case "$1" in
    onboarding|login|registration|home|search|favorites|playlists|playlist-details|track-details|now-playing|queue|profile|security|preferences|about) ;;
    *) echo 'Unknown screen name. See docs/screenshots/README.md.' >&2; exit 2 ;;
esac
mkdir -p docs/screenshots
out="docs/screenshots/$1.png"
tmp=$(mktemp "docs/screenshots/.capture.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
# ANDROID_SERIAL can select a device when several are attached.
adb exec-out screencap -p > "$tmp"
# Validate the PNG header (avoid storing error text as an image).
[[ $(od -An -tx1 -N8 "$tmp" | tr -d ' \n') == 89504e470d0a1a0a ]] || { echo 'Capture did not return a PNG.' >&2; exit 1; }
mv -- "$tmp" "$out"
printf 'Captured %s. Inspect it for private data before staging.\n' "$out"
