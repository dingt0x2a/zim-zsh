# ==============================================================================
# Homebrew environment (cached shellenv, idempotent fpath/path)
# ==============================================================================

if (( ${+HOMEBREW_PREFIX} )); then
  # brew shellenv script is not idempotent. See https://github.com/Homebrew/brew/pull/15527
  typeset -gU fpath=(${HOMEBREW_PREFIX}/share/zsh/site-functions ${fpath})
  typeset -gU path=(${HOMEBREW_PREFIX}/bin ${HOMEBREW_PREFIX}/sbin ${path})
else
  _brew_cmd=""
  for _brew_prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
    if [[ -e ${_brew_prefix}/bin/brew ]]; then
      _brew_cmd="${_brew_prefix}/bin/brew"
      break
    fi
  done
  unset _brew_prefix

  if [[ -n "$_brew_cmd" ]]; then
    _brew_cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/brew-shellenv.zsh"

    if [[ ! -f "$_brew_cache" || "$_brew_cache" -ot "$_brew_cmd" ]]; then
      mkdir -p "${_brew_cache:h}"
      "$_brew_cmd" shellenv zsh > "$_brew_cache"
    fi

    [[ -s "$_brew_cache" ]] && source "$_brew_cache"
    typeset -gU fpath path
    unset _brew_cache
  fi

  unset _brew_cmd
fi
