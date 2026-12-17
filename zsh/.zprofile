# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/andrew/.docker/bin"
# End of Docker Desktop section.

# macOS's /etc/zprofile runs path_helper in login shells, after ~/.zshenv,
# which moves /usr/bin and /bin ahead of everything .zshenv prepended (so
# `bash`, `python3`, `psql`, ... resolve to the system copies). Re-apply
# .zshenv to put Homebrew and friends back in front; -U drops the duplicates.
typeset -U path PATH fpath FPATH
source "${ZDOTDIR:-$HOME}/.zshenv"
