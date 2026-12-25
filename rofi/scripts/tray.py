#!/usr/bin/env python3
"""Include applications registered with the desktop tray in Rofi."""

import json
import os
from pathlib import Path
import re
import subprocess

try:
    import dbus
except ImportError:
    dbus = None


WATCHER = "org.kde.StatusNotifierWatcher"
ITEM = "org.kde.StatusNotifierItem"
PROPERTIES = "org.freedesktop.DBus.Properties"
APP_NAMES = {"qq": "QQ", "wechat": "WeChat", "weixin": "WeChat", "fcitx5": "Fcitx5"}


def windows():
    clients = json.loads(subprocess.check_output(["hyprctl", "-j", "clients"]))
    return [
        client for client in clients
        if client.get("mapped") and re.fullmatch(r"0x[0-9a-fA-F]+", client["address"])
    ]


def tray_items():
    if dbus is None:
        return []
    try:
        bus = dbus.SessionBus()
        registered = bus.call_blocking(
            WATCHER, "/StatusNotifierWatcher", PROPERTIES, "Get", "ss",
            (WATCHER, "RegisteredStatusNotifierItems"), timeout=1,
        )
    except dbus.DBusException:
        return []

    items = []
    for entry in registered:
        service, _, path = entry.partition("/")
        try:
            owner = service if service.startswith(":") else bus.get_name_owner(service)
            pid = int(bus.call_blocking(
                "org.freedesktop.DBus", "/org/freedesktop/DBus", "org.freedesktop.DBus",
                "GetConnectionUnixProcessID", "s", (owner,), timeout=1,
            ))
            executable = Path(os.readlink(f"/proc/{pid}/exe")).name
            path = "/" + path if path else "/StatusNotifierItem"
            props = bus.call_blocking(owner, path, PROPERTIES, "GetAll", "s", (ITEM,), timeout=1)
        except (dbus.DBusException, OSError, ValueError):
            # A tray item can disappear while the watcher list is being read.
            continue
        items.append({
            "pid": pid,
            "class": APP_NAMES.get(executable.lower(), executable),
            "title": "Tray",
            "owner": owner,
            "path": path,
            "menu": bool(props.get("ItemIsMenu")),
            "icon": str(props.get("IconName") or executable.lower()),
        })
    return items


def main():
    state = os.environ.get("ROFI_RETV", "0")
    if state == "0":
        visible = {client["pid"] for client in windows() if not client.get("hidden")}
        for item in tray_items():
            if item["pid"] in visible:
                continue
            visible.add(item["pid"])
            identity = item["owner"] + item["path"]
            print(f'{item["class"]} · Tray\0info\x1f{identity}\x1ficon\x1f{item["icon"]}')
    elif state == "1":
        identity = os.environ.get("ROFI_INFO")
        for item in tray_items():
            if item["owner"] + item["path"] == identity:
                method = "ContextMenu" if item["menu"] else "Activate"
                dbus.SessionBus().call_blocking(
                    item["owner"], item["path"], ITEM, method, "ii", (0, 0), timeout=2,
                )
                break


if __name__ == "__main__":
    main()
