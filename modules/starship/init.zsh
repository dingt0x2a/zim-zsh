# ==============================================================================
# Starship prompt (cached init)
# ==============================================================================

(( $+commands[starship] )) || return 0

_starship_cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/starship.zsh"

if [[ ! -f "$_starship_cache" || "$_starship_cache" -ot "$commands[starship]" ]]; then
  mkdir -p "${_starship_cache:h}"
  starship init zsh > "$_starship_cache"
fi

if [[ -n "$SSH_CLIENT" ]]; then
  export MY_REMOTE_IP="${SSH_CLIENT%% *}"
fi

export STARSHIP_CONFIG="${0:A:h}/starship.toml"
source "$_starship_cache"
unset _starship_cache
