#!/usr/bin/env bash
set -eu
cd "$(dirname "$(realpath "$0")")"
exec python3 - "$@" <<'PY'
import argparse
import fcntl
import os
from pathlib import Path
import runpy
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser(description="迁移 Hyprland 桌面配置并初始化本机主题、锁屏和壁纸状态")
parser.add_argument("--dry-run", action="store_true", help="只检查路径和依赖")
parser.add_argument("--replace", action="store_true", help="先备份已有独立配置，再替换为仓库链接")
parser.add_argument("--theme", choices=["default", "gruvbox-dark"], help="指定主题，默认保留本机选择")
parser.add_argument("--firefox", action="store_true", help="同时运行 migrate-firefox.sh，需先退出 Firefox")
args = parser.parse_args()
home = Path.home()
root = Path.cwd()
config = Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config")
data = Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share")
theme = runpy.run_path("scripts/desktop-theme")
wall = runpy.run_path("scripts/wallpaper")
current = theme["CURRENT"]
links = {config / name: root / name for name in ("hypr", "waybar", "kitty", "tmux", "rofi", "dunst", "yazi")}
links.update({home / ".local/bin" / name: root / "scripts" / name for name in ("desktop-theme", "wallpaper")})
links[home / ".zshrc"] = root / "zshrc"
links.update({path: current / name for path, name in theme["LINKS"].items()})
links[root / "hypr/lock-background"] = wall["LOCK_BACKGROUND"]
if root != home / "Documents/config":
    parser.error("请将仓库放在 ~/Documents/config，现有快捷键和 tmux 使用这个路径")
if config != home / ".config":
    parser.error("现有快捷键使用 ~/.config，请先核对 XDG_CONFIG_HOME")
if current.is_symlink():
    selected = current.readlink().name
    if selected not in theme["LABELS"]:
        parser.error(f"未知主题链接：{current}")
elif current.exists():
    parser.error(f"主题状态路径被普通文件占用：{current}")
else:
    selected = "default"
selected = args.theme or selected
print("主题", selected)
print("状态目录", current.parent)
print("壁纸目录", wall["WALLPAPER_DIR"])
for name in theme["LABELS"]:
    folder = root / "themes" / name
    for file in (*theme["LINKS"].values(), "hyprland.lua", "fcitx5-theme", "nvim-colorscheme", "prompt.omp.json"):
        if not (folder / file).is_file():
            parser.error(f"缺少主题文件：{folder / file}")
    fcitx = (folder / "fcitx5-theme").read_text().strip()
    if not any((base / "fcitx5/themes" / fcitx / "theme.conf").is_file() for base in (root, data, Path("/usr/share"))):
        print("缺少 Fcitx5 主题", fcitx)
for cmd in ("hyprland", "hyprlock", "waybar", "node", "kitty", "tmux", "rofi", "dunstctl", "awww", "awww-daemon", "magick", "ffmpeg", "sensors", "fcitx5-remote", "oh-my-posh", "yazi", "nvim"):
    if not shutil.which(cmd) and not (home / ".local/bin" / cmd).is_file():
        print("缺少程序", cmd)
if not (config / "nvim/lua/shinn/configs/theme.lua").is_file():
    print("Neovim 主题联动需要同步独立的 ~/.config/nvim 仓库。")
if not (home / ".oh-my-zsh/oh-my-zsh.sh").is_file():
    print("缺少 Oh My Zsh，使用仓库 zshrc 前请先安装。")
plugin_root = Path(os.environ.get("TMUX_PLUGIN_MANAGER_PATH") or config / "tmux/plugins")
for plugin in ("tpm/tpm", "tokyo-night-tmux/tokyo-night.tmux", "tmux-gruvbox/gruvbox-tpm.tmux"):
    if not (plugin_root / plugin).is_file():
        print("缺少 tmux 插件", plugin_root / plugin)
        print("安装 TPM 后运行：", plugin_root / "tpm/bin/install_plugins")

pending, conflicts = {}, []
for path, target in links.items():
    if path.is_symlink() and path.readlink() == target:
        continue
    if path.is_symlink() and path.resolve() == target.resolve() and path not in theme["LINKS"]:
        continue
    pending[path] = target
    if path.exists() or path.is_symlink():
        conflicts.append(path)
        print("需备份", path)
    else:
        print("新增", path)
if current.is_symlink() and current.resolve() != (root / "themes" / current.readlink().name).resolve():
    conflicts.append(current)
    print("需重建旧主题链接", current)
if args.firefox:
    subprocess.run(["./migrate-firefox.sh", "--dry-run"], check=True)
if args.dry_run:
    print("检查完成。", "有冲突时使用 --replace 先备份再迁移。" if conflicts else "")
    raise SystemExit
if conflicts and not args.replace:
    parser.error("已有独立配置，请先检查上述路径，确认后使用 --replace")
if conflicts:
    backup = Path(tempfile.mkdtemp(prefix="desktop-backup-", dir=home))
    print("备份目录", backup, flush=True)
    for index, path in enumerate(conflicts):
        saved = backup / f"{index}-{path.name}"
        print(path, "→", saved)
        shutil.move(path, saved)
for path, target in pending.items():
    path.parent.mkdir(parents=True, exist_ok=True)
    path.symlink_to(target)
theme["STATE"].mkdir(mode=0o700, parents=True, exist_ok=True)
with (theme["STATE"] / ".lock").open("a") as lock:
    fcntl.flock(lock, fcntl.LOCK_EX)
    theme["select_theme"](selected)
    errors = theme["configure_dunst"]() + theme["configure_fcitx5"]()
subprocess.run(["scripts/install-rofi"], check=True)
state = wall["STATE"]
state.mkdir(mode=0o700, parents=True, exist_ok=True)
with (state / ".lock").open("a") as lock:
    fcntl.flock(lock, fcntl.LOCK_EX)
    image = wall["current_wallpaper"]()
    if not image:
        images = wall["wallpapers"]()
        image = images[0] if images else None
    if image:
        with tempfile.TemporaryDirectory(dir=state) as tmp:
            cover = Path(tmp) / "cover"
            wall["prepare_lock_background"](image, cover)
            cover.replace(wall["LOCK_BACKGROUND"])
            if wall["current_wallpaper"]() is None:
                link = Path(tmp) / "current"
                link.symlink_to(image.resolve())
                link.replace(wall["CURRENT"])
        print("锁屏背景", wall["LOCK_BACKGROUND"])
    else:
        print("壁纸库为空，锁屏使用主题底色。")
if args.firefox:
    subprocess.run(["./migrate-firefox.sh"], check=True)
if os.environ.get("HYPRLAND_INSTANCE_SIGNATURE"):
    errors += theme["refresh_desktop"]()
for error in errors:
    print(error)
print("主题已初始化。按 Super+Shift+T 切换，Super+Shift+W 选择壁纸。")
raise SystemExit(bool(errors))
PY
