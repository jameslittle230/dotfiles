#!/bin/bash
# Symlink everything in home/ into ~ with GNU stow, so edits in this repo take
# effect immediately. Safe to rerun: it relinks, prunes links to files removed
# from the repo, and moves any real file that's in the way to a backup folder.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo"

if ! command -v stow >/dev/null; then
    echo "init.sh needs GNU stow: brew install stow (or run ./software.sh)" >&2
    exit 1
fi

# Move real files (and symlinks pointing anywhere else) out of stow's way.
# These are usually plain copies left by the old cp-based init.sh.
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
backed_up=0
while IFS= read -r -d '' src; do
    rel="${src#home/}"
    [[ "$rel" =~ (^|/)(\.stow-local-ignore|\.DS_Store)$ ]] && continue
    target="$HOME/$rel"
    if [[ -L "$target" && "$(readlink -f "$target")" == "$repo/$src" ]]; then
        continue # already linked to this repo
    fi
    if [[ -e "$target" || -L "$target" ]]; then
        mkdir -p "$(dirname "$backup/$rel")"
        mv "$target" "$backup/$rel"
        echo "Backed up ~/$rel"
        backed_up=$((backed_up + 1))
    fi
done < <(find home -type f -print0)
if ((backed_up > 0)); then
    echo "Old files are in $backup (compare with: diff -r $backup $repo/home)"
fi

# Remove links into this repo whose source file no longer exists.
while IFS= read -r -d '' dir; do
    target_dir="$HOME/${dir#home}"
    [[ -d "$target_dir" ]] || continue
    while IFS= read -r -d '' link; do
        if [[ "$(readlink -m "$link")" == "$repo/home/"* ]]; then
            rm "$link"
            echo "Removed stale link ${link/#$HOME/\~}"
        fi
    done < <(find "$target_dir" -maxdepth 1 -xtype l -print0)
done < <(find home -type d -print0)

# --no-folding links individual files, never whole directories, so files that
# apps create next to their config (fish_variables, lock files, ...) stay out
# of the repo.
stow --restow --no-folding --dir "$repo" --target "$HOME" home
echo "Linked home/ into ~"

# Set iTerm2
if [[ "$(uname)" == "Darwin" ]]; then
    defaults write com.googlecode.iterm2.plist PrefsCustomFolder -string "$repo/iterm2"
    defaults write com.googlecode.iterm2.plist LoadPrefsFromCustomFolder -bool true
fi

if [[ "${1:-}" != "--no-shell" ]]; then
    exec "$(command -v fish)"
fi
