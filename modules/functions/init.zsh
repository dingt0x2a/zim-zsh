# ==============================================================================
# General utility shell functions
# ==============================================================================

proxy_on() {
  local PROXY_IP=${PROXY_IP:-"127.0.0.1"}
  local PROXY_PORT=${PROXY_PORT:-"7890"}
  export https_proxy="http://${PROXY_IP}:${PROXY_PORT}"
  export http_proxy="http://${PROXY_IP}:${PROXY_PORT}"
  export all_proxy="socks5://${PROXY_IP}:${PROXY_PORT}"
  export no_proxy="127.0.0.1,localhost"
  echo -e "\033[32m[√] 已开启代理:${PROXY_IP}:${PROXY_PORT}\033[0m"
}

pon() { proxy_on; }

proxy_off() {
  unset http_proxy
  unset https_proxy
  unset all_proxy
  unset no_proxy
  echo -e "\033[31m[×] 已关闭代理\033[0m"
}

poff() { proxy_off; }

jump() {
  local target_dir="${1:-.}"

  if [[ ! -d "$target_dir" ]]; then
    echo "jump: 目录不存在: $target_dir" >&2
    return 1
  fi

  if ! (( $+commands[fzf] )); then
    echo "错误: 未找到 fzf，请先安装 (例如: brew install fzf 或 apt install fzf)" >&2
    return 1
  fi

  local fd_cmd=""
  if (( $+commands[fd] )); then
    fd_cmd="fd"
  elif (( $+commands[fdfind] )); then
    fd_cmd="fdfind"
  else
    echo "错误: 未找到 fd，请先安装 (例如: brew install fd 或 apt install fd-find)" >&2
    return 1
  fi

  local excludes=(
    -E node_modules
    -E venv
    -E env
    -E vendor
    -E __pycache__
    -E dist
    -E build
    -E target
    -E tmp
    -E temp
    -E '*cache*'
    -E Library
    -E Applications
  )

  local selected
  selected=$(
    "$fd_cmd" --type d --max-depth 3 "${excludes[@]}" . "$target_dir" 2>/dev/null | fzf \
      --height=70% \
      --layout=reverse \
      --border=rounded \
      --border-label=" 🚀 Jump Directory [ $target_dir ] " \
      --prompt="📁 " \
      --pointer="➜" \
      --marker="✓" \
      --header="回车进入 / Esc 取消 / 支持模糊搜索" \
      --header-first \
      --preview='tree -C -L 2 {} 2>/dev/null || ls -la --color=always {} 2>/dev/null || ls -la {}' \
      --preview-window=right,45%,border-left,wrap \
      --color='border:cyan,label:cyan:bold,header:dim,pointer:cyan,prompt:cyan,info:blue'
  )

  if [[ -n "$selected" ]]; then
    cd "$selected" || return 1
  fi
}
