#!/usr/bin/env bash
# Fetch pinned upstream font files; bundle the original notices unchanged.
set -euo pipefail
cd "$(dirname "$0")/.."
dest=assets/fonts/vazirmatn
base=https://raw.githubusercontent.com/rastikerdar/vazirmatn/v33.003
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
for weight in Regular Medium SemiBold Bold; do
  name="Vazirmatn-$weight.ttf"
  curl --fail --location --silent --show-error \
    "$base/fonts/ttf/$name" -o "$stage/$name"
  test -s "$stage/$name"
done
for name in OFL.txt AUTHORS.txt; do
  curl --fail --location --silent --show-error \
    "$base/$name" -o "$stage/$name"
  test -s "$stage/$name"
done
mkdir -p "$dest"
cp "$stage/"* "$dest/"
printf 'Installed Vazirmatn v33.003 in %s\n' "$dest"
