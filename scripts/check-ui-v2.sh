#!/usr/bin/env bash
set -euo pipefail
cd -- "$(git rev-parse --show-toplevel)"
flutter analyze
flutter test
# Formatting check is non-mutating. Format first if needed.
dart format --output=none --set-exit-if-changed lib test
git diff --check
git diff --cached --check
