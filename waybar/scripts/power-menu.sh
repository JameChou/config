#!/usr/bin/env bash

action=${1:-}
if [[ -z $action ]]; then
  action=$(printf '%s\n' 锁屏 关机 重启 待机 休眠 注销 |
    rofi -dmenu -i -no-custom -p "电源") || exit 0
fi

case "$action" in
  锁屏) exec hyprlock ;;
  关机) command=(systemctl poweroff) ;;
  重启) command=(systemctl reboot) ;;
  待机) command=(systemctl suspend) ;;
  休眠) command=(systemctl hibernate) ;;
  注销) command=(loginctl terminate-session "${XDG_SESSION_ID:?缺少会话 ID}") ;;
  *) exit 1 ;;
esac

choice=$(printf '%s\n' 取消 "确认$action" | rofi -dmenu -no-custom -p "电源") || exit 0
if [[ $choice == "确认$action" ]]; then
  exec "${command[@]}"
fi
