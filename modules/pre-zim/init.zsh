# ==============================================================================
# Pre-Zim bootstrap settings (strictly items required BEFORE Zim modules load)
# ==============================================================================

# Preserve existing history file before `environment` defaults to ~/.zhistory
HISTFILE="${HOME}/.zsh_history"

# Editor default keymap: emacs (`-e`) or vi (`-v`) before `input` binds keys
bindkey -e

# XDG cache base directory (used by pre-completion, fzf, zoxide, starship, kubectl)
XDG_CACHE_HOME="${XDG_CACHE_HOME:-${HOME}/.cache}"

# Ensure user-local binary directory is in PATH
typeset -U path
if [[ -d "${HOME}/.local/bin" ]] && (( ! ${path[(Ie)${HOME}/.local/bin]} )); then
  path=("${HOME}/.local/bin" $path)
fi

# Disable automatic widget rebinding on precmd (must be set before zsh-autosuggestions)
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
