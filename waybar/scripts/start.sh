#!/usr/bin/env bash

# 只记录屏幕和工作区事件，避免将窗口标题写入日志。
events='\[(warn|error|critical)\]| (Output detection done|Output [^ ]+ mapped|Bar configured|Hyprland IPC starting|Initializing (persistent )?workspaces|Creating workspace|Removing workspace|Destroying workspace|hyprland IPC received (workspace|createworkspace|destroyworkspace|moveworkspace|focusedmon)(v2)?>>)'
exec waybar -l debug "$@" > >(grep --line-buffered -E "$events" | systemd-cat -t waybar-workspaces) 2>&1
