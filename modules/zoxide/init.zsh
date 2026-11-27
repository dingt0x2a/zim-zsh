# ==============================================================================
# Zoxide smart directory jumper (cached init)
# ==============================================================================

(( $+commands[zoxide] )) || return 0

_zoxide_cmd="${ZOXIDE_CMD_OVERRIDE:-z}"
_zoxide_cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/zoxide-${_zoxide_cmd}.zsh"

if [[ ! -f "$_zoxide_cache" || "$_zoxide_cache" -ot "$commands[zoxide]" ]]; then
  mkdir -p "${_zoxide_cache:h}"
  zoxide init --cmd "$_zoxide_cmd" zsh > "$_zoxide_cache"
fi

source "$_zoxide_cache"
unset _zoxide_cmd _zoxide_cache
