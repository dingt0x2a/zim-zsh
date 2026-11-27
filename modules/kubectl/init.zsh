# ==============================================================================
# kubectl cached completion
# ==============================================================================

(( $+commands[kubectl] )) || return 0

_kubectl_comp_dir="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/completions"
(( ${fpath[(Ie)$_kubectl_comp_dir]} )) || fpath=("$_kubectl_comp_dir" $fpath)

if [[ ! -f "$_kubectl_comp_dir/_kubectl" || "$_kubectl_comp_dir/_kubectl" -ot "$commands[kubectl]" ]]; then
  mkdir -p "$_kubectl_comp_dir"
  kubectl completion zsh > "$_kubectl_comp_dir/_kubectl"

  if (( $+functions[compdef] )); then
    unfunction _kubectl 2>/dev/null
    autoload -Uz _kubectl
    compdef _kubectl kubectl
  fi
fi

unset _kubectl_comp_dir

alias k='kubectl'