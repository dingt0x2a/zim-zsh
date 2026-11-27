# ==============================================================================
# Post-Zim final overrides & environment (runs AFTER all Zimfw modules)
# ==============================================================================

# Allow `>` to overwrite existing files (overrides `NO_CLOBBER` from `environment`)
setopt CLOBBER

# History refinements (on top of `environment`, which sets HISTSIZE=20000 / SAVEHIST=10000)
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_EXPIRE_DUPS_FIRST

# Shell behaviour refinements
setopt NO_BEEP
setopt NUMERIC_GLOB_SORT
setopt IGNORE_EOF

# Remove path separator from WORDCHARS so Ctrl-W / Alt-Backspace stops at `/`
WORDCHARS=${WORDCHARS//[\/]}

# GPG agent TTY
[[ -n ${TTY:-} ]] && export GPG_TTY="${TTY}"

# Man pager via bat / batcat
if (( $+commands[bat] )); then
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT="-c"
elif (( $+commands[batcat] )); then
  export MANPAGER="sh -c 'col -bx | batcat -l man -p'"
  export MANROFFOPT="-c"
fi
