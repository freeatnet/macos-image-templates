#!/bin/bash

# Reset Dock to only Finder, Google Chrome, and iTerm (no dockutil).
# Uses com.apple.dock persistent-apps / persistent-others via defaults(1).

set -euo pipefail

dock_item() {
  local path="$1"
  printf '<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>%s</string><key>_CFURLStringType</key><integer>0</integer></dict></dict></dict>' "$path"
}

defaults write com.apple.dock persistent-apps -array \
  "$(dock_item /System/Applications/Finder.app)" \
  "$(dock_item /Applications/Google Chrome.app)" \
  "$(dock_item /Applications/iTerm.app)"

defaults write com.apple.dock persistent-others -array
defaults delete com.apple.dock recent-apps 2>/dev/null || true

killall Dock 2>/dev/null || true
