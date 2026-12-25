#!/usr/bin/env bash
set -euo pipefail

device='at-translated-set-2-keyboard'
runtime_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
instance="${HYPRLAND_INSTANCE_SIGNATURE:?请在 Hyprland 会话中运行}"
state_file="$runtime_dir/laptop-keyboard-$instance.state"
state='on'
if [[ -f "$state_file" ]]; then
  read -r state < "$state_file"
fi

case "${1:-toggle}" in
  status)
    if [[ "$state" == 'off' ]]; then
      printf '%s\n' '{"text":"󰌐","tooltip":"内置键盘：已禁用，点击恢复","class":"disabled"}'
    else
      printf '%s\n' '{"text":"󰌌","tooltip":"内置键盘：已启用，点击禁用","class":"enabled"}'
    fi
    exit 0
    ;;
  toggle)
    if [[ "$state" == 'off' ]]; then action='on'; else action='off'; fi
    ;;
  on|off) action="$1" ;;
  *) echo '用法：laptop-keyboard.sh [toggle|on|off|status]' >&2; exit 2 ;;
esac

if [[ "$action" == 'off' ]]; then value=false; message='内置键盘已禁用'; else value=true; message='内置键盘已启用'; fi
response=$(hyprctl eval "hl.device({ name = \"$device\", enabled = $value })")
if [[ "$response" != 'ok' ]]; then
  echo "切换失败：$response" >&2
  exit 1
fi
printf '%s\n' "$action" > "$state_file"
if command -v notify-send >/dev/null; then
  notify-send -a 'Laptop Keyboard' -i input-keyboard -u low -t 2200 -r 91191 "$message" || true
fi
