# Dotfiles

My personal dotfiles for macOS and Debian: fish, Neovim, git, AeroSpace,
Ghostty, iTerm2 and Claude Code.

> This readme is for humans. Agent-facing instructions (where each config
> lives, editing rules, conventions) are in [CLAUDE.md](CLAUDE.md).

## Setting up a new machine

1. Install [Homebrew](https://brew.sh).
2. Clone this repo and `cd` into it.
3. `./software.sh` to install CLI tools and apps.
4. `./init.sh` to copy everything in `home/` into `~` and start fish.
   Pass `--no-shell` to skip starting fish.

## Day to day

- Edit files under `home/`, then rerun `./init.sh` from the repo root.
  `init.sh` copies files over the ones in `~`; it doesn't delete files that
  were removed from the repo.
- While making a lot of changes, run `./dev.sh` instead. It reruns `init.sh`
  whenever a tracked file changes (requires `entr`).

## Machine-specific config

These files are loaded if they exist and are not tracked:

- `~/.config/fish/config.local.fish`: env vars, paths and secrets for one machine
- `~/.config/nvim/lua/local.lua`: Neovim settings for one machine
