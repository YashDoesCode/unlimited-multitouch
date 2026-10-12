#!/bin/bash

# MultiTouch: Clean Uninstall and Reinstall
# Removes the Homebrew installation and selected user-level residuals.
# Reinstalls using Homebrew and closes Terminal on success.

set -Eeuo pipefail

APP_NAME="Multitouch"
BREW_PACKAGE="multitouch"
APP_PATH="/Applications/Multitouch.app"

echo "========================================"
echo "      MultiTouch Reset Utility"
echo "========================================"
echo

# Ensure Homebrew is installed.
if ! command -v brew >/dev/null 2>&1; then
    echo "ERROR: Homebrew is not installed or is missing from PATH."
    echo "Install Homebrew from https://brew.sh and try again."
    read -r -p "Press Enter to exit..."
    exit 1
fi

# Verify the Homebrew package exists before removing anything.
if ! brew list --cask "$BREW_PACKAGE" >/dev/null 2>&1; then
    echo "WARNING: The '$BREW_PACKAGE' cask is not installed."
    echo "Checking whether the application exists independently..."
    if [[ ! -d "$APP_PATH" ]]; then
        echo "No application found at $APP_PATH."
        read -r -p "Press Enter to exit..."
        exit 1
    fi
fi

echo "[1/3] Uninstalling MultiTouch..."

# Use Homebrew to uninstall the application.
if brew list --cask "$BREW_PACKAGE" >/dev/null 2>&1; then
    brew uninstall --cask "$BREW_PACKAGE"
fi

# Remove the application bundle if it remains.
if [[ -d "$APP_PATH" ]]; then
    rm -rf -- "$APP_PATH"
fi

echo
echo "[2/3] Removing application-specific residual files..."

# Remove only the exact paths identified in the screenshot.
# These are under the current user's home directory.

RESIDUAL_PATHS=(
    "$HOME/Library/Application Support/Multitouch"
    "$HOME/Library/Caches/com.brassmonkey.Multitouch"
    "$HOME/Library/HTTPStorages/com.brassmonkey.Multitouch"
    "$HOME/Library/HTTPStorages/com.brassmonkey.Multitouch.binarycookies"
    "$HOME/Library/Preferences/com.brassmonkey.Multitouch.plist"
)

for path in "${RESIDUAL_PATHS[@]}"; do
    if [[ -e "$path" || -L "$path" ]]; then
        echo "Removing: $path"
        rm -rf -- "$path"
    fi
done

echo
echo "[3/3] Reinstalling MultiTouch through Homebrew..."

brew install --cask "$BREW_PACKAGE"

# Verify the Homebrew installation completed successfully.
if ! brew list --cask "$BREW_PACKAGE" >/dev/null 2>&1; then
    echo "ERROR: Installation verification failed."
    echo "Terminal will remain open so you can inspect the error."
    read -r -p "Press Enter to exit..."
    exit 1
fi

echo
echo "========================================"
echo "MultiTouch reset completed successfully."
echo "========================================"

# Close Terminal after successful installation.
# The delay allows the success message to be displayed.
sleep 2
osascript -e 'tell application "Terminal" to close front window' \
    >/dev/null 2>&1 || true

exit 0