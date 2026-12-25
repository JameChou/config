#!/usr/bin/env python3
"""Rofi combi mode for window actions and dictionary searches."""

import html
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
from urllib.parse import quote, urlencode


WORKFLOWS = {
    "close": ("关闭窗口 · close", "关闭 窗口"),
    "kill": ("强制结束进程 · kill", "结束 进程"),
    "dict": ("查词 · dict", "词典 字典 dictionary"),
}


def menu(prompt, rows=(), query="", message=""):
    command = ["rofi", "-dmenu", "-i", "-p", prompt, "-filter", query]
    if rows:
        command.extend(["-no-custom", "-format", "i"])
    if message:
        command.extend(["-mesg", html.escape(message)])
    result = subprocess.run(command, input="\n".join(rows), text=True, capture_output=True)
    return result.stdout.strip() if result.returncode == 0 else ""


def lookup(query):
    word = query or menu("查词", message="输入单词、短语或汉字")
    if not word:
        return
    if re.fullmatch(r"[\u3400-\u9fff]+", word):
        url = "https://www.zdic.net/hans/" + quote(word, safe="")
    else:
        url = "https://dict.youdao.com/result?" + urlencode({"word": word, "lang": "en"})
    subprocess.run(["xdg-open", url], check=True)


def windows():
    clients = json.loads(subprocess.check_output(["hyprctl", "-j", "clients"]))
    return [
        client for client in clients
        if client.get("mapped") and re.fullmatch(r"0x[0-9a-fA-F]+", client["address"])
    ]


def window_action(action, query):
    targets = []
    rows = []
    seen = set()
    for client in windows():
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
        rows.append(f"{app} · PID {pid} · {title}")
        targets.append(client)
    if not rows:
        return
    selected = menu(WORKFLOWS[action][0], rows, query)
    if not selected:
        return
    target = targets[int(selected)]
    address = target["address"]
    pid = target["pid"]
    if action == "close":
        command = f'hl.dsp.window.close({{ window = "address:{address}" }})'
        subprocess.run(["hyprctl", "dispatch", command], check=True)
        return

    # Keep the selected process identity stable while the confirmation is open.
    fd = os.pidfd_open(pid)
    try:
        if not any(c["address"] == address and c["pid"] == pid for c in windows()):
            return
        message = f"结束 {target['class']}（PID {pid}）会关闭该进程的所有窗口，未保存的内容可能丢失。"
        if menu("强制结束", ["取消", "确认结束"], message=message) == "1":
            signal.pidfd_send_signal(fd, signal.SIGKILL)
    finally:
        os.close(fd)


def script_mode():
    state = os.environ.get("ROFI_RETV", "0")
    if state == "0":
        for action, (label, keywords) in WORKFLOWS.items():
            print(f"{label}\0info\x1f{action}\x1fmeta\x1f{keywords}")
        return
    if state not in ("1", "2"):
        return
    raw = os.environ.get("ROFI_INPUT", "").strip().removeprefix("!workflow ")
    if state == "2" and not raw:
        raw = sys.argv[1].strip()
    action, _, query = raw.partition(" ")
    if raw.startswith("查词"):
        action, query = "dict", raw[2:]
    elif action.lower() not in WORKFLOWS:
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
            subprocess.run(["notify-send", "Rofi 工作流", str(error)], check=False)
    else:
        script_mode()
