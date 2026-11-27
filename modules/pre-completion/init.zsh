# ==============================================================================
# Pre-completion setup (must run BEFORE `zmodule completion` calls compinit)
# ==============================================================================

# Deduplicate fpath and register extra completion directories
typeset -U fpath

for _zim_fpath_dir in \
  "${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/completions" \
  "${HOME}/.zfunc" \
  ${HOMEBREW_PREFIX:+"${HOMEBREW_PREFIX}/share/zsh/site-functions"} \
  ${HOMEBREW_PREFIX:+"${HOMEBREW_PREFIX}/share/zsh-completions"} \
  /opt/homebrew/share/zsh/site-functions \
  /opt/homebrew/share/zsh-completions \
  /home/linuxbrew/.linuxbrew/share/zsh/site-functions \
  /usr/local/share/zsh/site-functions \
  "${HOME}/.nix-profile/share/zsh/site-functions"
do
  [[ -n "${_zim_fpath_dir}" && -d "${_zim_fpath_dir}" ]] && fpath=("${_zim_fpath_dir}" $fpath)
done
unset _zim_fpath_dir

# Ensure cache directory exists and keep zcompdump / zcompcache inside XDG_CACHE_HOME
mkdir -p "${XDG_CACHE_HOME:-${HOME}/.cache}/zsh"
zstyle ':zim:completion' dumpfile "${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/zcompdump-${ZSH_VERSION}"
zstyle ':completion::complete:*' cache-path "${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/zcompcache"

# Initialize OS-level directory color env before `completion` reads LS_COLORS
if [[ "${OSTYPE}" == darwin* ]]; then
  export CLICOLOR=1
  export LSCOLORS="ExGxBxDxCxEgEdxbxgxcxd"
elif [[ "${OSTYPE}" == linux-gnu* ]]; then
  if (( $+commands[dircolors] )); then
    eval "$(dircolors -b)"
  fi
fi
