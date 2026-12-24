#!/usr/bin/env bash

selected_option=$(printf '%s\n' '  Lock' '  Shutdown' '  Reboot' '  Suspend' '  Hibernate' '󰞘  Logout' |
  rofi -dmenu -i -p "电源") || exit 0

# Perform actions based on the selected option
case "$selected_option" in
*Lock)
  exec hyprlock
  ;;
*Shutdown)
  systemctl poweroff
  ;;
*Reboot)
  systemctl reboot
  ;;
*Suspend)
  systemctl suspend
  ;;
*Hibernate)
  systemctl hibernate
  ;;
*Logout)
  loginctl kill-session "$XDG_SESSION_ID"
  ;;
esac
