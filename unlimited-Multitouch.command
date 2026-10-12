#!/bin/bash

# MultiTouch Clean Reset & Reinstall
# Inspired by CleanMyMac's uninstaller architecture:
# 1. Terminates active binaries and login items
# 2. Cleans system binaries, supporting files, caches, and license files (.padl/.spadl)
# 3. Preserves gesture and user configurations while purging license keys from preferences
# 4. Clears Homebrew download cache & removes Caskroom registration
# 5. Performs a clean reinstall via Homebrew and launches the app

set -Eeuo pipefail

APP_NAME="Multitouch"
BREW_CASK="multitouch"
BUNDLE_ID="com.brassmonkery.Multitouch"
APP_PATH="/Applications/Multitouch.app"
PREFS_FILE="$HOME/Library/Preferences/${BUNDLE_ID}.plist"
PREFS_BACKUP="$HOME/Library/Preferences/${BUNDLE_ID}.plist.bak"

echo "=================================================="
echo "          MultiTouch Clean Reset Utility          "
echo "=================================================="
echo

# 0. Check Homebrew availability
if ! command -v brew >/dev/null 2>&1; then
    echo "[-] ERROR: Homebrew is not installed or not in PATH."
    read -r -p "Press Enter to exit..."
    exit 1
fi

# 1. Terminate application & remove login items
echo "[1/5] Quitting MultiTouch & stopping background processes..."
osascript -e 'tell application "Multitouch" to quit' >/dev/null 2>&1 || true
sleep 1
pkill -f "Multitouch.app" >/dev/null 2>&1 || true
killall "Multitouch" >/dev/null 2>&1 || true

# Clean login item (as detected by CleanMyMac)
osascript -e 'tell application "System Events" to delete (every login item whose name is "Multitouch")' >/dev/null 2>&1 || true

# 2. Clean system binary & supporting files (CleanMyMac structure)
echo "[2/5] Cleaning system binaries and supporting files..."

# (A) System Binary
if [[ -d "$APP_PATH" ]]; then
    echo "  -> Removing binary: $APP_PATH"
    rm -rf -- "$APP_PATH"
fi

# (B) Supporting Files & Licensing Files
# MultiTouch uses Paddle for licensing (.padl and .spadl files in Application Support)
SUPPORTING_PATHS=(
    "$HOME/Library/Application Support/Multitouch"
    "$HOME/Library/Application Support/${BUNDLE_ID}"
    "$HOME/Library/Caches/${BUNDLE_ID}"
    "$HOME/Library/HTTPStorages/${BUNDLE_ID}"
    "$HOME/Library/HTTPStorages/${BUNDLE_ID}.binarycookies"
    "$HOME/Library/Cookies/${BUNDLE_ID}.binarycookies"
    "$HOME/Library/Saved Application State/${BUNDLE_ID}.savedState"
    "$HOME/Library/Logs/Multitouch"
    "$HOME/Library/Logs/${BUNDLE_ID}"
    "$HOME/Library/WebKit/${BUNDLE_ID}"
)

for target in "${SUPPORTING_PATHS[@]}"; do
    if [[ -e "$target" || -L "$target" ]]; then
        echo "  -> Removing supporting path: $target"
        rm -rf -- "$target"
    fi
done

# Clean daemon container tokens & temp files
find "$HOME/Library/Daemon Containers" -type d -name "*${APP_NAME}*" -exec rm -rf {} + 2>/dev/null || true
rm -rf /tmp/*${APP_NAME}* /tmp/*brassmonkery* 2>/dev/null || true
rm -rf "${TMPDIR:-/tmp}"/*${APP_NAME}* "${TMPDIR:-/tmp}"/*brassmonkery* 2>/dev/null || true

# (C) Configuration file handling:
# Preserve gesture configurations (gesturesV2, sensitivity, custom shortcuts),
# but strip license entries (Paddle-* and first-launch/trial markers) from preferences.
if [[ -f "$PREFS_FILE" ]]; then
    echo "  -> Preserving configuration while clearing license keys from preferences..."
    cp -p "$PREFS_FILE" "$PREFS_BACKUP"

    # Delete all Paddle licensing keys
    for key in $(defaults read "$BUNDLE_ID" 2>/dev/null | awk -F'=' '/Paddle/ {print $1}' | tr -d ' ";'); do
        if [[ -n "$key" ]]; then
            defaults delete "$BUNDLE_ID" "$key" 2>/dev/null || true
        fi
    done

    # Delete first-launch trial tracking
    defaults delete "$BUNDLE_ID" fld 2>/dev/null || true

    # Flush preference cache daemon
    killall cfprefsd >/dev/null 2>&1 || true
fi

# 3. Purge Homebrew cache & uninstall cask
echo "[3/5] Purging Homebrew cache and uninstalling cask..."
brew cleanup -s "$BREW_CASK" >/dev/null 2>&1 || true
CACHED_DOWNLOAD="$(brew --cache --cask "$BREW_CASK" 2>/dev/null || true)"
if [[ -n "$CACHED_DOWNLOAD" && -e "$CACHED_DOWNLOAD" ]]; then
    echo "  -> Removing cached download: $CACHED_DOWNLOAD"
    rm -f -- "$CACHED_DOWNLOAD"
fi

# Force uninstall from brew if listed
if brew list --cask "$BREW_CASK" >/dev/null 2>&1; then
    brew uninstall --cask --force "$BREW_CASK"
fi

# Ensure Caskroom directory is completely cleared so brew has zero stale state
rm -rf "/opt/homebrew/Caskroom/${BREW_CASK}" 2>/dev/null || true
rm -rf "/usr/local/Caskroom/${BREW_CASK}" 2>/dev/null || true

# 4. Fresh reinstall from Homebrew
echo "[4/5] Reinstalling MultiTouch via Homebrew..."
brew install --cask "$BREW_CASK"

# Verify binary existence
if [[ ! -d "$APP_PATH" ]]; then
    echo "[-] ERROR: Application bundle was not found at $APP_PATH after installation."
    read -r -p "Press Enter to exit..."
    exit 1
fi

# 5. Launch fresh MultiTouch instance
echo "[5/5] Launching MultiTouch..."
open "$APP_PATH"

echo
echo "=================================================="
echo "  MultiTouch reset and reinstallation complete!   "
echo "=================================================="
echo

sleep 2

# Close Terminal window cleanly if opened via Finder
osascript -e 'tell application "Terminal" to close front window' >/dev/null 2>&1 || true

exit 0