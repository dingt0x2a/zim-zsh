# ==============================================================================
# Post-completion overrides (must run AFTER `zmodule completion`)
# ==============================================================================

# Override Zimfw `menu select` to enter menu selection when >= 2 candidates match
zstyle ':completion:*' menu select=2
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'

if [[ "${OSTYPE}" == darwin* ]]; then
  zstyle ':completion:*:default' list-colors 'di=1;34:ln=1;35:so=1;32:pi=33:ex=1;31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'
  zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,time,command'
elif [[ "${OSTYPE}" == linux-gnu* ]]; then
  [[ -n ${LS_COLORS:-} ]] && zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
  zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'
fi
