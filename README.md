# dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/) and [Homebrew](https://brew.sh/).

## What's included

- **zsh** - Shell config with oh-my-zsh, powerlevel10k, autosuggestions, syntax highlighting
- **git** - Aliases, work/personal email switching, remote host switching, global gitignore
- **ssh** - `github.com-personal` / `github.com-zestyai` host aliases (keys are not tracked)
- **tmux** - Prefix remapped to `C-f`, vim-style pane navigation, gruvbox theme
- **kitty** - Terminal emulator config with MesloLGS NF font
- **ranger** - File manager with custom rifle and scope configs
- **scripts** - tmux session management (`session`, `sessions`), VPN helpers, `claude-multi`, `claude-settings-sync`, `setup-github`, `zesty-clone`, `zesty-worktree`
- **claude** - Global Claude Code instructions and shared base settings, attention hook, status line
- **codex** - Global Codex instructions (the same file as Claude Code's), attention hook registration

## Structure

Each top-level directory is a Stow package. The paths inside mirror where they land relative to `$HOME`.

```
Brewfile               # Homebrew packages
Brewfile.minimal       # Packages for ./install.sh --minimal
install.sh             # Bootstrap script
macos.sh               # macOS preferences (also run by install.sh)
zesty.example          # Template for untracked ~/.zesty (secrets, work-only env)
zsh/
  .zshrc               # -> ~/.zshrc
  .zshenv              # -> ~/.zshenv
  .zprofile            # -> ~/.zprofile (re-applies .zshenv PATH after macOS path_helper)
  .p10k.zsh            # -> ~/.p10k.zsh
git/
  .config/git/config   # -> ~/.config/git/config
  .config/git/ignore   # -> ~/.config/git/ignore
  .config/git/work     # -> ~/.config/git/work (work email for ~/projects/zesty/)
ssh/
  .ssh/config          # -> ~/.ssh/config
tmux/
  .tmux.conf           # -> ~/.tmux.conf
  .config/tmux/        # -> ~/.config/tmux/ (themes)
kitty/
  .config/kitty/       # -> ~/.config/kitty/ (config + themes)
ranger/
  .config/ranger/      # -> ~/.config/ranger/ (rc, rifle, scope)
scripts/
  .local/bin/          # -> ~/.local/bin/ (claude-multi, claude-settings-sync, session, sessions, setup-github, start-vpn, stop-vpn, zesty-clone, zesty-worktree)
claude/
  .claude/CLAUDE.md            # -> ~/.claude/CLAUDE.md
  .claude/settings.base.json   # -> ~/.claude/settings.base.json (merged into settings.json, see below)
  .claude/hooks/attention.sh   # -> ~/.claude/hooks/ (flags the tmux session when an agent is waiting; shared with Codex)
  .claude/hooks/session-title.sh  # -> ~/.claude/hooks/ (gives Remote Control the same session name as the terminal)
  .claude/statusline.sh        # -> ~/.claude/statusline.sh (model, directory, branch, context used)
codex/
  .codex/AGENTS.md             # -> ~/.codex/AGENTS.md (a symlink to claude/.claude/CLAUDE.md)
  .codex/hooks.json            # -> ~/.codex/hooks.json (runs the attention hook for Codex)
```

## Setup

```sh
./install.sh
```

This will:

1. Install [Homebrew](https://brew.sh/) if missing
2. Install [Oh My Zsh](https://ohmyz.sh/) if missing
3. Install all packages from the `Brewfile`
4. Symlink all configs to `$HOME` via Stow
5. Clone the [Neovim config](https://github.com/sutherlanda/neovim-config) to `~/projects/neovim-config` if missing and link its `config/` directory to `~/.config/nvim` (an existing `~/.config/nvim` is left alone)
6. Merge the shared Claude Code settings into `~/.claude/settings.json` (`claude-settings-sync`)
7. Apply macOS preferences from `macos.sh` (keyboard repeat, Finder, screenshots, Dock recents)

Copy `zesty.example` to `~/.zesty` for machine-local secrets (it is sourced by `.zshrc` and never committed).

Then run `setup-github` to create SSH keys, sign in to both GitHub accounts with `gh`, upload the keys, and switch this repo's remote to SSH. Clone work repos with `zesty-clone <repo>`. Start a ticket in its own checkout with `zesty-worktree <repo> <branch>`: it fetches, cuts the branch from the remote default branch into a sibling worktree, and opens a tmux session there.

### Minimal (servers)

For a shell-only machine such as a home server:

```sh
./install.sh --minimal
```

This installs Homebrew and Oh My Zsh, installs only the packages in `Brewfile.minimal`, and stows only `zsh`, `git`, `tmux` and `scripts`. It skips brew autoupdate, the Node/Go/Claude Code installs, Codex, the Neovim config, `claude-settings-sync` and `macos.sh`. The `ssh` package is left out so an existing `~/.ssh/config` (e.g. one with an OrbStack `Include`) isn't replaced.

## Making changes

Every config in `$HOME` is a symlink into this checkout, so whatever branch `~/dotfiles` has checked out is live. Switching branches here can briefly remove files a branch doesn't have (including `~/.ssh/config`, which git needs to reach GitHub). Keep `~/dotfiles` on `main` and do branch work in a worktree:

```sh
git -C ~/dotfiles worktree add ../dotfiles-wip -b some-change
# edit, commit and push from ~/dotfiles-wip, merge the PR, then:
git -C ~/dotfiles pull
git -C ~/dotfiles worktree remove ../dotfiles-wip
git -C ~/dotfiles branch -d some-change
```

## Claude Code and Codex

Both agents are set up side by side. In tmux, `prefix-C` / `prefix-A` open Claude Code in a new window / side split, and `prefix-O` / `prefix-G` do the same for [Codex](https://github.com/openai/codex).

Codex reads its global instructions from `~/.codex/AGENTS.md`, which links to the same file as `~/.claude/CLAUDE.md`, so preferences are written once. `~/.codex/hooks.json` runs the same attention hook as Claude Code, so a waiting Codex flags its tmux session too; Codex only runs hooks you have trusted, so run `/hooks` in Codex once per machine to approve it. `~/.codex/config.toml` is not tracked: it is per-machine, like Claude Code's `settings.json`. Claude Code's permission rules, status line, plugins and memory have no Codex counterpart here.

## Claude Code settings

`~/.claude/settings.json` is **not** a symlink: Claude Code writes to it itself (`/model`, `/config`, plugins, auto mode), so a tracked copy conflicted on every machine. Instead, shared settings live in `claude/.claude/settings.base.json` and each machine keeps its own `settings.json`.

After pulling a change to the base file, run:

```sh
claude-settings-sync            # or --dry-run to print the result without writing
```

Objects merge deeply, this machine's value wins for everything else, and permission lists (`allow`, `deny`, `ask`, `additionalDirectories`) are combined. Removing an entry from the base doesn't remove it locally; edit `~/.claude/settings.json` for that. To share a setting across machines, add it to the base file rather than relying on Claude Code's own write.
