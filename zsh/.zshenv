for brew_bin in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [ -x "$brew_bin" ] && eval "$("$brew_bin" shellenv)" && break
done
unset brew_bin
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"
# postgresql@18 is keg-only; bump together with the Brewfile pin
[ -n "$HOMEBREW_PREFIX" ] && export PATH="$HOMEBREW_PREFIX/opt/postgresql@18/bin:$PATH"
# Docker Desktop installs its CLI per-user
[ -d "$HOME/.docker/bin" ] && export PATH="$HOME/.docker/bin:$PATH"
# Shared Zesty tools (csp, missile, zsc) from zestyai/scripts, when cloned
[ -d "$HOME/projects/zesty/scripts/platform/shared" ] && export PATH="$PATH:$HOME/projects/zesty/scripts/platform/shared"
# Google Cloud SDK: pin Homebrew's Python (gcloud rejects the system 3.9)
# and add the SDK's component bin dir
if [ -d "$HOMEBREW_PREFIX/share/google-cloud-sdk" ]; then
  export CLOUDSDK_PYTHON="$HOMEBREW_PREFIX/bin/python3"
  source "$HOMEBREW_PREFIX/share/google-cloud-sdk/path.zsh.inc"
fi
unset TERMINFO
# WSL: open links (gh, claude, xdg-open) in the Windows browser
command -v wslview >/dev/null && export BROWSER=wslview

# Claude Code: until its first message, a Remote Control session is listed as
# <prefix>-<random words>. Use the directory name instead of the hostname. Set
# here, not in .zshrc, so windows tmux opens straight into claude get it too.
_claude_session_prefix() { export CLAUDE_REMOTE_CONTROL_SESSION_NAME_PREFIX="${PWD:t}"; }
autoload -Uz add-zsh-hook && add-zsh-hook chpwd _claude_session_prefix
_claude_session_prefix
