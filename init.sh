#!/bin/bash
# Symlink everything in home/ into ~ with GNU stow, so edits in this repo take
# effect immediately. Safe to rerun: it relinks, prunes links to files removed
# from the repo, and moves any real file that's in the way to a backup folder.
set -euo pipefail

repo="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo"

if ! command -v stow >/dev/null; then
    echo "init.sh needs GNU stow: brew install stow (or run brew bundle)" >&2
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

# Print the absolute path a symlink points to, even if nothing exists there.
# A portable stand-in for GNU readlink -m, which macOS doesn't have.
link_target() (
    set -f # don't glob-expand path segments
    dest="$(readlink "$1")"
    [[ "$dest" == /* ]] || dest="$(cd -P "$(dirname "$1")" && pwd)/$dest"
    IFS=/
    out=()
    for part in $dest; do
        case "$part" in
            '' | .) ;;
            ..) ((${#out[@]} == 0)) || unset "out[${#out[@]}-1]" ;;
            *) out+=("$part") ;;
        esac
    done
    echo "/${out[*]-}"
)

# Print (NUL-separated) the folders under home/ that may have stale links in
# ~: every folder in home/ now, plus the folder of every file ever deleted from
# home/ in git history, so links are found even after a whole folder is removed.
# (Files deleted before ever being committed are only found if their folder
# still exists.)
stale_link_dirs() {
    find home -type d -print0
    if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        git log --no-renames --diff-filter=D --name-only --format= -z -- home |
            while IFS= read -r -d '' file; do
                if [[ -n "$file" ]]; then printf '%s\0' "$(dirname "$file")"; fi
            done
    fi
}

# Remove links into this repo whose source file no longer exists. (find -type l
# plus a -e test instead of GNU find's -xtype l, so this also works on macOS.)
while IFS= read -r -d '' dir; do
    target_dir="$HOME${dir#home}"
    [[ -d "$target_dir" ]] || continue
    removed=0
    while IFS= read -r -d '' link; do
        [[ -e "$link" ]] && continue # link still works
        if [[ "$(link_target "$link")" == "$repo/home/"* ]]; then
            rm "$link"
            echo "Removed stale link ~${link#"$HOME"}"
            removed=1
        fi
    done < <(find "$target_dir" -maxdepth 1 -type l -print0)
    # If the folder is gone from home/ and removing links emptied it in ~,
    # remove it, then each parent that is also gone from home/ and now empty.
    if ((removed)); then
        while [[ "$dir" != home && ! -d "$dir" ]] && rmdir "$HOME${dir#home}" 2>/dev/null; do
            echo "Removed empty folder ~${dir#home}"
            dir="$(dirname "$dir")"
        done
    fi
done < <(stale_link_dirs | sort -zu)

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
