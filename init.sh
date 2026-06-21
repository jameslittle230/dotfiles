#!/bin/bash
set -euo pipefail

# Copy dotfiles to home directory
cp -Rf ./home/. ~

# Set iTerm2
if [[ "$(uname)" == "Darwin" ]]; then
    defaults write com.googlecode.iterm2.plist PrefsCustomFolder -string "$(pwd)/iterm2"
    defaults write com.googlecode.iterm2.plist LoadPrefsFromCustomFolder -bool true
fi

if [[ "${1:-}" != "--no-shell" ]]; then
    exec $(which fish)
fi
