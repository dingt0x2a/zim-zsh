# ==============================================================================
# Aliases & modern CLI replacements
# ==============================================================================

# --- Modern CLI Replacements ---
if (( $+commands[eza] )); then
  alias ls='eza -h --group-directories-first --icons=auto'
  alias ll='ls -l'
  alias l='ll'
  alias la='eza -lah --icons --git --group-directories-first'
  alias lt='eza --tree --level=2 --long --icons --git --group-directories-first'
  alias lta='eza --tree --level=2 --long --icons --git --group-directories-first -a'
  alias tree='eza --group-directories-first --icons=auto --tree'
  (( $+functions[compdef] )) && compdef eza=ls
fi

if (( $+commands[bat] )); then
  alias cat='bat -pp'
elif (( $+commands[batcat] )); then
  alias cat='batcat -pp'
  alias bat='batcat -pp'
fi

if (( $+commands[rg] )); then
  alias grep='rg --color=auto'
fi

alias diff='diff --color=auto'
alias df='df -h'

# --- Tools & Shortcuts ---
alias cm='chezmoi'
alias nlt='lsof -n -P -i TCP -s TCP:LISTEN'
alias tf='terraform'
alias tg='terragrunt'

# --- Git ---
alias g='git'
alias gcm='git commit -m'
alias gcam='git commit -a -m'
alias gcad='git commit -a --amend'
alias glog='PAGER="less -F -X" git log'
alias gadog='PAGER="less -F -X" git log --all --decorate --oneline --graph'

# --- File Manager (lf) ---
if (( $+commands[lf] )); then
  lf() {
    local tmp cwd
    tmp="$(mktemp -t "lf-cwd.XXXXXX")"

    command lf \
      -command 'set hidden' \
      -command "map w &printf '%s' \"\$PWD\" > '$tmp'; lf -remote \"send \$id quit\"" \
      "$@"

    if [[ -f "$tmp" ]]; then
      cwd="$(command cat -- "$tmp")"
      rm -f -- "$tmp"
      if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
        builtin cd -- "$cwd"
      fi
    fi
  }

  lfa() {
    lf -command "set hidden" "$@"
  }
fi

# --- History ---
omz_history() {
  local clear list stamp REPLY
  zparseopts -E -D c=clear l=list f=stamp E=stamp i=stamp t:=stamp
  if [[ -n "$clear" ]]; then
    print -nu2 "This action will irreversibly delete your command history. Are you sure? [y/N] "
    builtin read -E
    [[ "$REPLY" = [yY] ]] || return 0
    print -nu2 >| "$HISTFILE"
    fc -p "$HISTFILE"
    print -u2 "History file deleted."
  elif (( $# == 0 )); then
    builtin fc "${stamp[@]}" -l 1
  else
    builtin fc "${stamp[@]}" -l "$@"
  fi
}
alias history='omz_history'
