#!/usr/bin/env bash
set -eu
cd "$(dirname "$(realpath "$0")")"
exec python3 - "$@" <<'PY'
import argparse
import configparser
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser(description="部署 Firefox 和 Tridactyl 配置，保留浏览数据和其他偏好。")
parser.add_argument("--profile", help="Firefox profile 名称或绝对路径，默认使用当前安装的主 profile")
parser.add_argument("--dry-run", action="store_true", help="只检查，不写入文件")
args = parser.parse_args()
home = Path.home()
root = Path.cwd()
config = Path(os.getenv("XDG_CONFIG_HOME") or home / ".config")
firefox = root / "mozilla/firefox"
tri = root / "tridactyl"


def find_profile():
    if args.profile and Path(args.profile).expanduser().is_absolute():
        return Path(args.profile).expanduser().resolve()
    profiles, defaults = {}, set()
    for base in (config / "mozilla/firefox", home / ".mozilla/firefox"):
        ini = configparser.ConfigParser(interpolation=None)
        ini.read(base / "profiles.ini", encoding="utf-8")
        for section in ini.sections():
            entry = ini[section]
            if section.startswith("Install") and entry.get("Default"):
                defaults.add((base / entry["Default"]).resolve())
            elif section.startswith("Profile") and entry.get("Path"):
                path = (base / entry["Path"]).resolve()
                if path.is_dir() and (not args.profile or entry.get("Name") == args.profile):
                    profiles[path] = entry.get("Name")
    candidates = set(profiles)
    if not args.profile:
        candidates = candidates & defaults or {p for p in profiles if profiles[p] == "default-release"} or candidates
    if len(candidates) != 1:
        for p, name in profiles.items():
            print(name, p)
        parser.error("请先运行一次 Firefox，或用 --profile 指定 about:profiles 中的根目录")
    return candidates.pop()


profile = find_profile()
if not profile.is_dir() or not (profile / "prefs.js").is_file():
    parser.error(f"未找到已初始化的 Firefox profile：{profile}")
print("Firefox profile:", profile)
if not args.dry_run and subprocess.run(["pgrep", "-u", str(os.getuid()), "-x", "firefox|firefox-bin"],
                                        stdout=subprocess.DEVNULL).returncode == 0:
    parser.error("请先完全退出 Firefox，再运行脚本")

changes = []


def plan(dest, source=None, content=None):
    if dest.is_dir():
        parser.error(f"目标是目录：{dest}")
    if source is not None:
        if not source.is_file():
            parser.error(f"缺少仓库文件：{source}")
        # The profile's chrome directory may already point into this repo.
        # Replacing its children would replace the source with a self-link.
        if dest.resolve() == source.resolve():
            return
    elif dest.is_file() and dest.read_text() == content:
        return
    changes.append((dest, source, content))


for name in ("userChrome.css", "userContent.css"):
    plan(profile / "chrome" / name, firefox / "chrome" / name)
for name in ("tridactylrc", "commandline.js"):
    plan(config / "tridactyl" / name, tri / name)

prefs = profile / "user.js"
if prefs.is_file() and prefs.resolve() != firefox / "user.js":
    # Keep local preferences and replace only the managed block on subsequent runs.
    start, end = "// BEGIN config Firefox", "// END config Firefox"
    old = prefs.read_text()
    if old.count(start) != old.count(end) or old.count(start) > 1:
        parser.error("user.js 的配置区块不完整，请先检查")
    if start in old:
        before, _, rest = old.partition(start)
        _, _, after = rest.partition(end)
        old = before + after
    content = old.rstrip() + "\n\n" + start + "\n" + (firefox / "user.js").read_text().rstrip() + "\n" + end + "\n"
    plan(prefs, content=content)
else:
    plan(prefs, firefox / "user.js")

keys = profile / "customKeys.json"
shortcuts = json.loads(keys.read_text()) if keys.is_file() else {}
shortcuts.update(json.loads((firefox / "customKeys.json").read_text()))
plan(keys, content=json.dumps(shortcuts, ensure_ascii=False, indent=2) + "\n")

backup = None
for dest, source, content in changes:
    print("更新", dest)
    if args.dry_run:
        continue
    if dest.exists() or dest.is_symlink():
        if backup is None:
            backup = Path(tempfile.mkdtemp(prefix="firefox-backup-", dir=home))
            print("备份目录:", backup)
        saved = backup / ("profile" if dest.is_relative_to(profile) else "tridactyl") / dest.name
        saved.parent.mkdir(exist_ok=True)
        shutil.copy2(dest, saved, follow_symlinks=False)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        pending = Path(tmp) / dest.name
        if source:
            pending.symlink_to(source)
        else:
            pending.write_text(content)
        pending.replace(dest)

if not changes:
    print("配置已是最新。")
manifest = home / ".mozilla/native-messaging-hosts/tridactyl.json"
if not manifest.is_file() or not os.access(json.loads(manifest.read_text()).get("path", ""), os.X_OK):
    print("请在 Tridactyl 中执行 :nativeinstall，按提示安装原生组件。")
for binary in ("/usr/bin/kitty", "/usr/bin/nvim"):
    if not os.access(binary, os.X_OK):
        print("缺少编辑器依赖:", binary)
if not any((profile / "extensions").glob("tridactyl*.xpi")):
    print("请确认此 profile 已安装 Tridactyl 扩展。")
if (config / "hypr").resolve() == root / "hypr":
    if not args.dry_run and os.getenv("HYPRLAND_INSTANCE_SIGNATURE"):
        subprocess.run(["hyprctl", "reload"], check=True)
    print("Hyprland 已关联仓库，Super+B 切换 Firefox 毛玻璃。")
else:
    print("Hyprland 使用独立配置，请检查 hypr/config/window.lua 和 keymap.lua 中的 Firefox 规则。")
print("启动 Firefox 后在 Tridactyl 中执行 :source，再用 :native 检查原生组件。")
PY
