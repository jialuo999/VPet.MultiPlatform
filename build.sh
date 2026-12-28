#!/usr/bin/env bash
# Fetch the pinned Avalonia fork source tree used by the default build.
set -euo pipefail

cd "$(dirname "$0")"

REPO="https://github.com/jialuo999/Avalonia.git"
BRANCH="main"
COMMIT="87e2c6f402dbca6850ef8cd6b1979feef70d4bf6"
DIR=".avalonia"

if [ ! -d "$DIR/.git" ]; then
    git clone --filter=blob:none --recurse-submodules -b "$BRANCH" "$REPO" "$DIR"
fi

git -C "$DIR" fetch --filter=blob:none origin "$BRANCH"
git -C "$DIR" checkout --detach "$COMMIT"
git -C "$DIR" submodule update --init --recursive --depth 1

echo "Avalonia source ready at $DIR ($COMMIT)"
