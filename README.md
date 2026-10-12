# unlimited-multitouch

A clean reset and uninstaller utility for **[Multitouch](https://multitouch.app/)** on macOS, inspired by CleanMyMac's uninstaller architecture.

It removes application binaries, supporting files, cached downloads, and licensing files (`.padl` / `.spadl`) while cleanly preserving your custom gesture configurations, sensitivity settings, and shortcuts.

---

## Features

- **Process & Login Item Termination**: Quits MultiTouch gracefully and purges its background login item from macOS System Events.
- **Deep Clean (CleanMyMac-Inspired)**:
  - System Binary: `/Applications/Multitouch.app`
  - Supporting Files:
    - `~/Library/Application Support/Multitouch` (Paddle `.padl` / `.spadl` license tokens)
    - `~/Library/Application Support/com.brassmonkery.Multitouch`
    - `~/Library/Caches/com.brassmonkery.Multitouch`
    - `~/Library/HTTPStorages/com.brassmonkery.Multitouch*`
    - `~/Library/Cookies/com.brassmonkery.Multitouch.binarycookies`
    - `~/Library/Logs/Multitouch*`
    - `~/Library/Saved Application State/com.brassmonkery.Multitouch.savedState`
    - `~/Library/WebKit/com.brassmonkery.Multitouch`
    - `~/Library/Daemon Containers/.../XSYZ3E4B7D.com.brassmonkery.Multitouch`
    - Temp files and performance logs in `/tmp` and `$TMPDIR`
- **Configuration Preservation**:
  - Automatically backs up `com.brassmonkery.Multitouch.plist` to `.plist.bak`.
  - Strips licensing/trial tokens (`Paddle-*` and `fld`) while keeping all your custom gestures (`gesturesV2`), sensitivity, and shortcut mappings intact.
  - Flushes macOS preferences daemon (`cfprefsd`).
- **Homebrew Cache & Registry Synchronization**:
  - Purges Homebrew download cache (`brew cleanup -s multitouch`).
  - Uninstalls the cask and removes the Caskroom directory so Homebrew never falsely marks the app as installed.
- **Automated Reinstallation & Launch**:
  - Installs fresh via Homebrew (`brew install --cask multitouch`).
  - Verifies the binary bundle exists and relaunches the app.

---

## Requirements

- **macOS** (Apple Silicon or Intel)
- **Homebrew** installed (`https://brew.sh`)

---

## Usage

You can double-click `unlimited-Multitouch.command` directly from Finder, or run it via Terminal:

```bash
chmod +x unlimited-Multitouch.command
./unlimited-Multitouch.command
```

---

## Version History

- **v1.0.0**: Initial MultiTouch refresh script using Homebrew uninstallation.
- **v1.1.0**: Added configuration and Application Support preservation.
- **v1.2.0**: Full CleanMyMac-inspired architecture with Paddle license removal, gesture preservation, and Homebrew Caskroom synchronization.
