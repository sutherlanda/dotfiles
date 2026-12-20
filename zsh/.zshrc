# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
[[ -d "${XDG_CACHE_HOME:-$HOME/.cache}/gitstatus" ]] || mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/gitstatus"

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

BREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
export FZF_BASE="$BREW_PREFIX/opt/fzf"

# Environment
export NVIM_TUI_ENABLE_TRUE_COLOR=1
export XDG_CONFIG_HOME="$HOME/.config"
export PGDATA="$HOME/pgdata"
export EDITOR=nvim
export VISUAL=nvim
# no "What's next" ads after docker exec and docker run
export DOCKER_CLI_HINTS=false
DISABLE_AUTO_TITLE="true"

# History
setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_DUPS
setopt INC_APPEND_HISTORY

# Completion (Oh My Zsh runs compinit itself, below)
unsetopt menu_complete
setopt completealiases

# Oh My Zsh plugins and init
plugins=(git fzf)
source "$ZSH/oh-my-zsh.sh"

# Zsh plugins (Homebrew)
source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
source "$BREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"

# SSH keys: load passphrases from the macOS Keychain into the agent so commit
# signing (ssh-keygen -Y sign) doesn't prompt after a reboot. Loading takes
# ~0.4s, so only do it when the agent is empty (once per login)
if [[ "$OSTYPE" == darwin* ]] && ! ssh-add -l >/dev/null 2>&1; then
  ssh-add --apple-load-keychain -q 2>/dev/null
fi

# Complete `session` with running tmux sessions and project names
_session() {
  if (( CURRENT == 2 )); then
    compadd -- ${(f)"$(session --list 2>/dev/null)"}
  else
    _files -/
  fi
}
compdef _session session

# zoxide: `z <part of a path>` jumps to a directory you've visited, `zi` picks with fzf
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# Direnv
command -v direnv >/dev/null && eval "$(direnv hook zsh)"

# Node (fnm; switches version on cd from .nvmrc / .node-version)
command -v fnm >/dev/null && eval "$(fnm env --use-on-cd --version-file-strategy=recursive --shell zsh)"

# Google Cloud SDK completion (gcloud, bq, gsutil)
[ -f "$BREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc" ] && source "$BREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc"

# Machine-local secrets and work settings (untracked; see zesty.example)
if [ -f "$HOME/.zesty" ]; then
    source "$HOME/.zesty"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
