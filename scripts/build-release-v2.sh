#!/usr/bin/env bash
set -euo pipefail

# Run against the exact v1 APK to verify that this release can update it.
if [[ $# != 1 || ! -f "$1" ]]; then
    echo 'Usage: bash scripts/build-release-v2.sh /path/to/v1/app-release.apk' >&2
    exit 2
fi
previous_apk=$(realpath -- "$1")
cd -- "$(git rev-parse --show-toplevel)"

for tool in flutter dart aapt apksigner sha256sum; do
    command -v "$tool" >/dev/null || { echo "Missing tool: $tool" >&2; exit 1; }
done
[[ -f android/key.properties ]] || { echo 'Missing local release signing configuration.' >&2; exit 1; }
if [[ -n $(git ls-files -- android/key.properties '*.jks' '*.keystore') ]]; then
    echo 'Signing configuration or keystore is tracked by Git. Stop and inspect.' >&2
    exit 1
fi
[[ -z $(git status --porcelain) ]] || { echo 'Commit or resolve working tree changes first.' >&2; exit 1; }
grep -Fxq 'version: 2.0.0+2' pubspec.yaml

certificates() {
    # Capture signer fingerprints only; never read the keystore or its password.
    local output fingerprints
    output=$(apksigner verify --print-certs "$1") || return 1
    fingerprints=$(printf '%s\n' "$output" | sed -n 's/^Signer #[0-9][0-9]* certificate SHA-256 digest: //p' | sort)
    [[ -n "$fingerprints" ]] || return 1
    printf '%s\n' "$fingerprints"
}

old_badging=$(aapt dump badging "$previous_apk")
old_package=$(printf '%s\n' "$old_badging" | sed -n "s/^package: name='\([^']*\)'.*/\1/p")
old_code=$(printf '%s\n' "$old_badging" | sed -n "s/^package: .*versionCode='\([^']*\)'.*/\1/p")
[[ "$old_package" == com.example.soundify && "$old_code" =~ ^[0-9]+$ && "$old_code" -lt 2 ]] || {
    echo 'Reference APK has an unexpected package or version code. Inspect it before proceeding.' >&2
    exit 1
}
old_cert=$(certificates "$previous_apk")

flutter pub get
bash scripts/check-ui-v2.sh
flutter build apk --release --target-platform android-arm64 \
    --build-name=2.0.0 --build-number=2 \
    --dart-define=SOUNDIFY_VERSION=2.0.0+2
apk=build/app/outputs/flutter-apk/app-release.apk
[[ -s "$apk" ]]
new_badging=$(aapt dump badging "$apk")
printf '%s\n' "$new_badging" | grep -E '^package: |^native-code: '
printf '%s\n' "$new_badging" | grep -Eq "^package: name='com\.example\.soundify' versionCode='2' versionName='2\.0\.0'([[:space:]]|$)"
printf '%s\n' "$new_badging" | grep -Eq "^native-code:[[:space:]]+'arm64-v8a'[[:space:]]*$"
new_cert=$(certificates "$apk")
[[ "$old_cert" == "$new_cert" ]] || { echo 'Release signer differs from v1; do not distribute.' >&2; exit 1; }
[[ -z $(git status --porcelain) ]] || { echo 'Build changed tracked files or created untracked files; inspect before releasing.' >&2; exit 1; }

mkdir -p build/release-v2
cp -- "$apk" build/release-v2/app-release.apk
(
    cd build/release-v2
    sha256sum app-release.apk > SHA256SUMS.txt
    sha256sum -c SHA256SUMS.txt
    git rev-parse HEAD > source-commit.txt
)
echo 'Verified APK, signer match, checksum, and source commit: build/release-v2/'
