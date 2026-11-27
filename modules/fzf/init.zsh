# ==============================================================================
# Fuzzy finder (fzf)
# ==============================================================================

if [[ -d "${HOME}/.local/share/fzf/bin" ]] && (( ! ${path[(Ie)${HOME}/.local/share/fzf/bin]} )); then
  path+=("${HOME}/.local/share/fzf/bin")
fi

(( $+commands[fzf] )) || return 0

# Disable fzf Ctrl-R history widget (must be set before sourcing key-bindings)
export FZF_CTRL_R_COMMAND=""

# 1. 按平台优先级加载 shell 集成（补全与快捷键）
if [[ -d "${HOME}/.local/share/fzf/shell" ]]; then
  source "${HOME}/.local/share/fzf/shell/completion.zsh"
  source "${HOME}/.local/share/fzf/shell/key-bindings.zsh"
elif [[ -n ${HOMEBREW_PREFIX:-} && -d "${HOMEBREW_PREFIX}/opt/fzf/shell" ]]; then
  source "${HOMEBREW_PREFIX}/opt/fzf/shell/completion.zsh"
  source "${HOMEBREW_PREFIX}/opt/fzf/shell/key-bindings.zsh"
elif [[ -d /opt/homebrew/opt/fzf/shell ]]; then
  source /opt/homebrew/opt/fzf/shell/completion.zsh
  source /opt/homebrew/opt/fzf/shell/key-bindings.zsh
elif [[ -d /usr/local/opt/fzf/shell ]]; then
  source /usr/local/opt/fzf/shell/completion.zsh
  source /usr/local/opt/fzf/shell/key-bindings.zsh
elif [[ -d /usr/share/fzf ]]; then
  [[ -f /usr/share/fzf/completion.zsh ]] && source /usr/share/fzf/completion.zsh
  [[ -f /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
else
  # 现代 fzf (0.48+) 支持直接通过内置参数输出 Zsh 集成脚本（带缓存）
  _fzf_cache="${XDG_CACHE_HOME:-${HOME}/.cache}/zsh/fzf.zsh"
  if [[ ! -f "$_fzf_cache" || "$_fzf_cache" -ot "$commands[fzf]" ]]; then
    mkdir -p "${_fzf_cache:h}"
    fzf --zsh > "$_fzf_cache" 2>/dev/null
  fi
  [[ -s "$_fzf_cache" ]] && source "$_fzf_cache"
  unset _fzf_cache
fi

# 2. 文件/目录检索后端及 **<TAB> 补全生成（bfs -> fd/fdfind -> rg -> ug）
_fzf_fd_cmd="${(k)commands[fd]:-${(k)commands[fdfind]}}"
_fzf_bat_cmd="${(k)commands[bat]:-${(k)commands[batcat]}}"

if (( $+commands[bfs] )); then
  export FZF_DEFAULT_COMMAND="command bfs -mindepth 1 -exclude -name .git -type d,f -printf '%P\n' 2>/dev/null"
  export FZF_ALT_C_COMMAND="command bfs -mindepth 1 -exclude -name .git -type d -printf '%P\n' 2>/dev/null"
  _fzf_compgen_path() {
    command bfs "$1" -exclude -name .git -type d,f -a -not -path "$1" -print
  }
  _fzf_compgen_dir() {
    command bfs "$1" -exclude -name .git -type d -a -not -path "$1" -print
  }
elif [[ -n "$_fzf_fd_cmd" ]]; then
  export FZF_DEFAULT_COMMAND="command ${_fzf_fd_cmd} -H --strip-cwd-prefix -E .git -td -tf"
  export FZF_ALT_C_COMMAND="command ${_fzf_fd_cmd} -H --strip-cwd-prefix -E .git -td"
  # Note: fd rejects --strip-cwd-prefix when a [path] argument is passed
  functions[_fzf_compgen_path]="command ${_fzf_fd_cmd} -H -E .git -td -tf . \"\${1}\""
  functions[_fzf_compgen_dir]="command ${_fzf_fd_cmd} -H -E .git -td . \"\${1}\""
elif (( $+commands[rg] )); then
  export FZF_DEFAULT_COMMAND="command rg -uu -g '!.git' --files --no-messages"
  _fzf_compgen_path() {
    command rg -uu -g '!.git' --files "$1"
  }
elif (( $+commands[ug] )); then
  export FZF_DEFAULT_COMMAND="command ug -lrs. --exclude-dir=.git --no-tree ''"
  _fzf_compgen_path() {
    command ug -lrs. --exclude-dir=.git --no-tree '' "$1"
  }
fi

# Ctrl-T 复用默认检索命令
(( $+FZF_DEFAULT_COMMAND )) && export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# 3. 界面与预览配置
export FZF_DEFAULT_OPTS='
  --height=60%
  --layout=reverse
  --border=rounded
  --prompt="  "
  --pointer="  "
  --preview-window=right:65%:wrap:border-left
'

if (( $+commands[eza] )); then
  _fzf_ls_cmd='eza --group-directories-first --color=always'
elif (( $+commands[lsd] )); then
  _fzf_ls_cmd='lsd --group-directories-first --color=always'
elif command ls --version &>/dev/null; then
  _fzf_ls_cmd='ls --group-directories-first --color=always'
elif [[ "$OSTYPE" == openbsd* ]]; then
  if (( $+commands[colorls] )); then
    _fzf_ls_cmd='colorls --color=always'
  else
    _fzf_ls_cmd='ls'
  fi
elif command ls --color=always -d . &>/dev/null; then
  _fzf_ls_cmd='ls --color=always'
else
  _fzf_ls_cmd='ls -G'
fi

if [[ -n "$_fzf_bat_cmd" ]]; then
  export FZF_CTRL_T_OPTS="--bind 'ctrl-/:toggle-preview' --preview 'if [[ -d {} ]]; then ${_fzf_ls_cmd} -1F -- {}; else ${_fzf_bat_cmd} --style=numbers --color=always --line-range :500 -- {}; fi'"
else
  export FZF_CTRL_T_OPTS="--bind 'ctrl-/:toggle-preview' --preview 'if [[ -d {} ]]; then ${_fzf_ls_cmd} -1F -- {}; fi'"
fi

export FZF_ALT_C_OPTS="--bind 'ctrl-/:toggle-preview' --preview '${_fzf_ls_cmd} -1F -- {}'"

# Fallback for older fzf versions that ignore FZF_CTRL_R_COMMAND=""
if [[ "$(bindkey '^R' 2>/dev/null)" == *fzf-history-widget* ]]; then
  bindkey -M emacs '^R' history-incremental-search-backward
  bindkey -M viins '^R' history-incremental-search-backward
  bindkey -M vicmd '^R' vi-history-search-backward
fi

unset _fzf_fd_cmd _fzf_bat_cmd _fzf_ls_cmd
