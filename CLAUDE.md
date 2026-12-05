# Dotfiles

This repo contains personal dotfiles for macOS and Debian.

This file is for agents. `readme.md` is the human-facing overview: keep both, and when a change affects how a person sets up or uses the repo, update `readme.md` too.

## How it works

Files in `home/` mirror the home directory structure. Running `./init.sh` from the repo root copies everything in `home/` to the actual home directory (`~/`). It never deletes files from `~`, so removing a file from `home/` leaves the old copy in place.

## Editing configs

When asked to update any config (vim, fish, git, etc.), edit the corresponding file under `home/` in this repo. Changes do **not** take effect until the user manually runs `./init.sh`.

During active editing sessions, `dev.sh` can be run instead — it watches git-tracked files and reruns `init.sh` automatically on changes.

## Config file locations

| Tool | File |
|------|------|
| Fish shell | `home/.config/fish/config.fish` |
| Neovim | `home/.config/nvim/init.lua` (shared), `home/.config/nvim/lua/platform.lua` (all laptops) |
| Fish prompt | `home/.config/fish/functions/fish_prompt.fish` (async via the vendored `conf.d/__async_prompt.fish`), `fish_right_prompt.fish` |
| Git | `home/.gitconfig`, `home/.gitconfig.user`, `home/.gitignore` |
| AeroSpace (window manager) | `home/.aerospace.toml` |
| Claude Code | `home/.claude/settings.json` |
| Ghostty | `home/.config/ghostty/config.ghostty` |
| iTerm2 | `iterm2/com.googlecode.iterm2.plist` (not in `home/` — synced separately by `init.sh` via `defaults write`) |

## Terminals

The user switches between iTerm2, Ghostty and Prompt 3 (iPad, over SSH), so don't remove configuration specific to one terminal, and keep shell config working in all of them.

## Machine-local overrides

Fish shell sources `~/.config/fish/config.local.fish` if it exists. Machine-specific Fish config (env vars, paths, secrets) belongs there — it is not tracked in this repo.

Neovim's `init.lua` is shared with another dotfiles repo, so it must stay generic; put laptop-only Neovim config in `lua/platform.lua`. Neovim loads `home/.config/nvim/lua/local.lua` last if it exists. It is gitignored, so machine-specific Neovim config belongs there.

## Adding new tools

If asked to add a new CLI tool, also add it to `software.sh`, which installs packages via Homebrew.
