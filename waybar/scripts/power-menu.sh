#!/usr/bin/env bash

action=${1:-}
if [[ -z $action ]]; then
  action=$(printf '%s\n' Lock Shutdown Reboot Suspend Hibernate Logout |
    rofi -dmenu -i -no-custom -p "Power") || exit 0
fi

case "$action" in
  Lock) exec hyprlock ;;
  Shutdown) command=(systemctl poweroff) ;;
  Reboot) command=(systemctl reboot) ;;
  Suspend) command=(systemctl suspend) ;;
  Hibernate) command=(systemctl hibernate) ;;
  Logout) command=(loginctl terminate-session "${XDG_SESSION_ID:?Missing session ID}") ;;
  *) exit 1 ;;
esac

choice=$(printf '%s\n' Cancel "Confirm $action" | rofi -dmenu -no-custom -p "Power") || exit 0
if [[ $choice == "Confirm $action" ]]; then
  exec "${command[@]}"
fi
