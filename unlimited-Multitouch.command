#!/bin/bash

set -Eeuo pipefail

APP_NAME="Multitouch"
BREW_CASK="multitouch"
APP_PATH="/Applications/Multitouch.app"

echo "================================"
echo "     MultiTouch Reset"
echo "================================"

# Verify Homebrew
if ! command -v brew >/dev/null 2>&1; then
    echo "ERROR: Homebrew is unavailable."
    read -r -p "Press Enter to exit..."
    exit 1
fi

# Verify the cask exists before making changes.
if ! brew info --cask "$BREW_CASK" >/dev/null 2>&1; then
    echo "ERROR: Could not verify the MultiTouch Homebrew cask."
    read -r -p "Press Enter to exit..."
    exit 1
fi

echo "[1/4] Closing MultiTouch..."

osascript -e 'tell application "Multitouch" to quit' \
    >/dev/null 2>&1 || true

sleep 2

echo "[2/4] Uninstalling MultiTouch..."

if brew list --cask "$BREW_CASK" >/dev/null 2>&1; then
    brew uninstall --cask "$BREW_CASK"
fi

# Remove ordinary cache data only.
# Preserve Application Support, Preferences, and HTTPStorages
# because their contents may include configuration or licensing data.

CACHE_PATH="$HOME/Library/Caches/com.brassmonkey.Multitouch"

if [[ -d "$CACHE_PATH" ]]; then
    rm -rf -- "$CACHE_PATH"
fi

echo "[3/4] Reinstalling MultiTouch..."

brew install --cask "$BREW_CASK"

# Verify that the application bundle exists.
if [[ ! -d "$APP_PATH" ]]; then
    echo "ERROR: The application bundle was not found."
    read -r -p "Press Enter to exit..."
    exit 1
fi

echo "[4/4] Launching MultiTouch..."

open "$APP_PATH"

sleep 3

echo "MultiTouch has been reinstalled and launched."

# Close Terminal after the launch command succeeds.
osascript -e 'tell application "Terminal" to close front window' \
    >/dev/null 2>&1 || true

exit 0