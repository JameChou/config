#!/usr/bin/env python3
"""Rofi combi mode for window actions and dictionary searches."""

import html
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
from urllib.parse import quote, urlencode

WORKFLOWS = {
    "close": ("Close window · close", "close window", "window-close"),
    "kill": ("Force quit · kill", "quit process", "process-stop"),
    "dict": ("Dictionary · dict", "lookup definition", "accessories-dictionary"),
}


def menu(prompt, rows=(), query="", message="", input_icon=""):
    """Return the selection, an empty string on cancel, or None to go back."""
    command = [
        "rofi", "-dmenu", "-show-icons", "-i", "-p", prompt, "-filter", query,
        "-kb-custom-1", "Alt+Left,Super+Left",
    ]
    if rows:
        command.extend(["-no-custom", "-format", "i"])
    if input_icon:
        command.extend(["-theme-str", f'icon-search {{ filename: "{input_icon}"; }}'])
    if message:
        command.extend(["-mesg", html.escape(message)])
    entries = "\n".join(f"{label}\0icon\x1f{icon}" for label, icon in rows)
    result = subprocess.run(command, input=entries, text=True, capture_output=True)
    # Rofi returns 10 for the first custom binding, even if a row is highlighted.
    if result.returncode == 10:
        return None
    return result.stdout.strip() if result.returncode == 0 else ""


def reopen_launcher():
    original = os.environ.get("ROFI_INPUT", "")
    subprocess.run(["rofi", "-show", "combi", "-filter", original], check=True)


def lookup(query):
    word = query or menu(
        "Dictionary", message="Enter a word, phrase or Chinese character",
        input_icon=WORKFLOWS["dict"][2],
    )
    if word is None:
        return reopen_launcher()
    if not word:
        return
    if re.fullmatch(r"[\u3400-\u9fff]+", word):
        url = "https://www.zdic.net/hans/" + quote(word, safe="")
    else:
        url = "https://dict.youdao.com/result?" + urlencode({"word": word, "lang": "en"})
    subprocess.run(["xdg-open", url], check=True)


def window_action(action, query):
    from tray import tray_items, windows

    targets = []
    rows = []
    seen = set()
    clients = windows()
    if action == "kill":
        clients.extend(tray_items())
    for client in clients:
        pid = client["pid"]
        if action == "kill":
            if pid <= 1 or pid in seen:
                continue
            try:
                if Path(f"/proc/{pid}").stat().st_uid != os.getuid():
                    continue
            except FileNotFoundError:
                continue
            seen.add(pid)
        title = " ".join(client["title"].split())
        app = " ".join(client["class"].split())
        # Prefer the tray icon, then the window class, then a generic app icon.
        names = (client.get("icon", ""), app, app.lower(), "application-default-icon")
        icons = ",".join(dict.fromkeys(name for name in names if re.fullmatch(r"[\w.-]+", name)))
        rows.append((f"{app} · PID {pid} · {title}", icons))
        targets.append(client)
    if not rows:
        return
    while True:
        selected = menu(WORKFLOWS[action][0], rows, query)
        if selected is None:
            return reopen_launcher()
        if not selected:
            return
        target = targets[int(selected)]
        if action == "close":
            address = target["address"]
            command = f'hl.dsp.window.close({{ window = "address:{address}" }})'
            subprocess.run(["hyprctl", "dispatch", command], check=True)
            return
        if not confirm_force_quit(target):
            return


def confirm_force_quit(target):
    """Return True only when the user wants to revisit the process list."""
    from tray import tray_items, windows

    pid = target["pid"]
    # Keep the selected process identity stable while the confirmation is open.
    fd = os.pidfd_open(pid)
    try:
        current = tray_items() if "owner" in target else windows()
        if not any(
            c["pid"] == pid and c.get("address") == target.get("address")
            and c.get("owner") == target.get("owner") for c in current
        ):
            return False
        message = f"Force quit {target['class']} (PID {pid})? All its windows will close. Unsaved work may be lost."
        choices = [("Cancel", "dialog-cancel"), ("Confirm force quit", "process-stop")]
        choice = menu("Force quit", choices, message=message)
        if choice == "1":
            signal.pidfd_send_signal(fd, signal.SIGKILL)
        return choice is None
    finally:
        os.close(fd)


def script_mode():
    state = os.environ.get("ROFI_RETV", "0")
    if state == "0":
        for action, (label, keywords, icon) in WORKFLOWS.items():
            print(f"{label}\0info\x1f{action}\x1fmeta\x1f{keywords}\x1ficon\x1f{icon}")
        return
    if state not in ("1", "2"):
        return
    raw = os.environ.get("ROFI_INPUT", "").strip().removeprefix("!workflow ")
    if state == "2" and not raw:
        raw = sys.argv[1].strip()
    action, _, query = raw.partition(" ")
    if action.lower() not in WORKFLOWS:
        action, query = os.environ.get("ROFI_INFO", ""), ""
    else:
        action = action.lower()
    if action in WORKFLOWS:
        subprocess.Popen(
            [sys.executable, str(Path(__file__).resolve()), "--run", action, query.strip()],
            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
            start_new_session=True,
        )


if __name__ == "__main__":
    if sys.argv[1:2] == ["--run"]:
        _, _, action, query = sys.argv
        try:
            if action == "dict":
                lookup(query)
            elif action in ("close", "kill"):
                window_action(action, query)
        except (OSError, subprocess.CalledProcessError) as error:
            subprocess.run(["notify-send", "Rofi workflow", str(error)], check=False)
    else:
        script_mode()
