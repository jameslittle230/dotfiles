# Dotfiles

This repo contains personal dotfiles for macOS and Debian.

This file is for agents. `readme.md` is the human-facing overview: keep both, and when a change affects how a person sets up or uses the repo, update `readme.md` too.

## How it works

Files in `home/` mirror the home directory structure. `./init.sh` uses GNU stow to symlink each file in `home/` into `~` (`--no-folding`, so directories in `~` stay real and app-created files stay out of the repo). Before linking, it moves any real file in the way to `~/.dotfiles-backup/<timestamp>/`, and it removes links to files that were deleted from `home/`.

Stow's own ignore list is replaced by `home/.stow-local-ignore` (otherwise stow would skip `home/.gitignore`). Add a pattern there for any file in `home/` that must not be linked.

## Editing configs

When asked to update any config (vim, fish, git, etc.), edit the corresponding file under `home/` in this repo. Edits to existing files take effect immediately through the symlinks. New, renamed or deleted files need the user to rerun `./init.sh`.

Because `~` links into the repo, programs that save their own settings (e.g. Claude Code writing `~/.claude/settings.json`) change tracked files. Don't commit machine-specific values that show up that way; they belong in the machine-local files below.

## Config file locations

| Tool | File |
|------|------|
| Fish shell | `home/.config/fish/config.fish` |
| Neovim | `home/.config/nvim/init.lua` (options, keymaps, plugin setup), `lua/jil/*.lua` (custom logic it requires), `plugin/commands.lua` (user commands), `lua/platform.lua` (all laptops) |
| Fish prompt | `home/.config/fish/functions/fish_prompt.fish` (async via the vendored `conf.d/__async_prompt.fish`), `fish_right_prompt.fish` |
| Git | `home/.gitconfig`, `home/.gitconfig.user`, `home/.gitignore` |
| AeroSpace (window manager) | `home/.aerospace.toml` |
| Claude Code | `home/.claude/settings.json` |
| Ghostty | `home/.config/ghostty/config.ghostty` |
| iTerm2 | `iterm2/com.googlecode.iterm2.plist` (not in `home/` — synced separately by `init.sh` via `defaults write`) |

## Guides

`docs/` holds human-facing workflow guides (e.g. `docs/code-review.md`) that quote keymaps from the Neovim config. When you change a keymap or command a guide mentions, update the guide too.

## Terminals

The user switches between iTerm2, Ghostty and Prompt 3 (iPad, over SSH), so don't remove configuration specific to one terminal, and keep shell config working in all of them.

## Machine-local overrides

Fish shell sources `~/.config/fish/config.local.fish` if it exists. Machine-specific Fish config (env vars, paths, secrets) belongs there — it is not tracked in this repo.

The Neovim config folder is shared with work development VMs (they get the whole `nvim/` folder), so `init.lua`, `lua/jil/` and `plugin/` must stay generic; put laptop-only Neovim config in `lua/platform.lua`. Keep keymaps in `init.lua` and put larger pieces of custom logic in `lua/jil/` modules. Neovim loads `home/.config/nvim/lua/local.lua` last if it exists. It is gitignored, so machine-specific Neovim config belongs there.

## Adding new tools

If asked to add a new CLI tool, also add it to `Brewfile` (installed with `brew bundle`). Keep the list alphabetical, and put macOS-only formulae, casks and taps inside the `if OS.mac?` block.
