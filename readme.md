# Dotfiles

My personal dotfiles for macOS and Debian: fish, Neovim, git, AeroSpace,
Ghostty, iTerm2 and Claude Code.

> This readme is for humans. Agent-facing instructions (where each config
> lives, editing rules, conventions) are in [CLAUDE.md](CLAUDE.md).

## Setting up a new machine

1. Install [Homebrew](https://brew.sh).
2. Clone this repo and `cd` into it.
3. `brew bundle` to install CLI tools and apps from the `Brewfile`.
   `brew bundle check --verbose` lists anything missing.
4. `./init.sh` to symlink everything in `home/` into `~` (using GNU stow)
   and start fish. Pass `--no-shell` to skip starting fish. Any existing
   files it replaces are moved to `~/.dotfiles-backup/<timestamp>/`.

## Day to day

- Files in `~` are symlinks into this repo, so edits under `home/` apply
  immediately.
- After adding, renaming or deleting a file in `home/`, rerun `./init.sh`. It's
  safe to run any time: it relinks everything and cleans up links to deleted
  files.
- Apps that save their own settings write straight into the repo, so check
  `git status` now and then.

## Machine-specific config

These files are loaded if they exist and are not tracked:

- `~/.config/fish/config.local.fish`: env vars, paths and secrets for one machine
- `~/.config/nvim/lua/local.lua`: Neovim settings for one machine

## Guides

- [Code review in the terminal](docs/code-review.md): reviewing branches and
  PRs with diffview, gh, delta and lazygit
