## 关于我的配置文件

```
├── dunst      -> 消息通知
├── fontconfig -> Font配置
├── foot       -> foot terminal 配置
├── hypr       -> hyprland 配置
├── mpv        -> mpv 播放器配置
├── notes      -> 学习或者一些记录笔记
│   ├── neovim -> 笔记- 关于neovim的
│   │   └── images
│   └── system -> 笔记- 关于系统的
│   └── images
├── ranger     -> ranger的配置
├── rofi       -> rofi的配置
├── scripts    -> dwm以及一些常用的脚本
│   ├── dwmbar-functions
│   └── scripts
├── sway       -> sway- wm配置
├── swayimg    -> swayimg- 图片配置
├── tmux       -> tmux配置
├── waybar     -> waybar- 顶部status配置
└── zathura    -> pdf以及epub游览器配置
```

## 迁移到另一台电脑

将仓库放在 `~/Documents/config`，先运行检查，再初始化本机状态。

```bash
./migrate-desktop.sh --dry-run
./migrate-desktop.sh
```

默认保留已有主题，新机器使用 `default`。用 `--theme gruvbox-dark` 指定主题。若已有独立配置，检查冲突列表后可加 `--replace`，脚本会先把冲突文件或目录移动到家目录下的 `desktop-backup-*`。这也包括已有的 `.zshrc` 和 tmux 配置目录。要同时迁移 Firefox，先完全退出浏览器，再加 `--firefox`。

脚本依赖 Bash 和 Python 3。壁纸文件需自行放入 `~/Pictures/wallpapers`，Neovim 配置需单独同步。Hyprlock 通过 `~/.config/hypr/lock-background` 链接读取当前机器的壁纸状态。

## 手动切换主题

按 `Super + Shift + T`（本机映射为左 Alt）或点击 Waybar 左侧的主题按钮，可以在当前默认外观和 Gruvbox Dark 之间切换。默认主题为桌面的 Catppuccin Mocha、Neovim 的 Kanagawa、Zsh 的 Catppuccin、tmux 的 Tokyo Night 和 Yazi 的 Catppuccin Mocha。Hyprlock 在下次锁屏时取用所选配色。

```bash
desktop-theme status
desktop-theme list
desktop-theme set gruvbox-dark
desktop-theme set default
```

切换时 tmux 状态栏即时刷新，Zsh 在下一次显示提示符时更新。部署前已经打开的 Zsh 可以运行 `source ~/Documents/config/oh-my-posh/desktop-theme.zsh` 载入主题支持。tmux 的两套主题都由 TPM 管理。

`tmux/plugins/` 不随 Git 同步。新机器需要先安装 TPM，再运行 `~/.config/tmux/plugins/tpm/bin/install_plugins` 安装配置中列出的插件（包括 `egel/tmux-gruvbox`）。迁移脚本会检查插件是否缺失，主题切换时也会报告缺失的主题插件。

Firefox 使用 `./migrate-firefox.sh` 部署；已有 `chrome/` 目录链接到本仓库时会保留其中的源文件。Ctrl+I 在普通模式和输入模式调用 Kitty 中的 Neovim，编辑后用 `:wq` 返回网页。需要安装 Tridactyl 扩展和原生组件；启动后运行 `:source` 加载配置，再用 `:native` 检查连接。浏览器内部页面不支持这些网页快捷键。

Fcitx5 候选窗口随主题切换，默认使用已安装的 `catppuccin-mocha-blue`，Gruvbox 使用仓库里的金色高亮主题。Yazi 通过 `yazi/theme.toml` 软链接读取当前主题；已经打开的 Yazi 按 `, t` 重新加载主题，新打开的窗口会自动使用当前主题。两套主题下 Kitty 的不透明度为 `0.85`。Gruvbox 的 Kitty 背景是 `#1d2021`，在其中打开 Neovim 时，编辑区使用实色 `#282828`。

新机器可将 `scripts/desktop-theme` 链接到 `~/.local/bin/desktop-theme`。Hyprland 启动时会初始化主题链接，也可运行 `desktop-theme init` 手动初始化。主题文件在 `themes/`，当前选择保存在 `${XDG_STATE_HOME:-~/.local/state}/desktop-theme/current`。Neovim 通过自己的 `shinn.configs.theme` 模块读取同一个主题入口。

## 桌面通知

Arch Linux 上安装 `dunst`、`libnotify` 和 `papirus-icon-theme`。运行 `desktop-theme init` 或进入 Hyprland 时，主题脚本会在缺少配置时将 `~/.config/dunst` 链接到仓库的 `dunst/`。已有独立配置时会保留该配置并提示路径。

通知布局在 `dunst/dunstrc`，微信、QQ、键盘和系统状态的规则在 `dunst/dunstrc.d/10-apps.conf`。切换主题时，Dunst 通过 `dunstrc.d/90-theme.conf` 读取当前主题的 `dunst.conf`，并由 `dunstctl reload` 刷新。修改布局后也可以手动执行该命令。

## Rofi 搜索与工作流

在另一台机器上把仓库放到 `~/Documents/config`，从仓库根目录执行以下命令。需要 Rofi 2.1、Python 3、Hyprland 和 `xdg-open`。Rofi 图标使用 Papirus-Dark，Arch Linux 上安装 `papirus-icon-theme` 即可。托盘搜索依赖 `python-dbus`（Arch Linux 包名）和 Waybar 的 `tray` 模块。蓝牙菜单还需要 BlueZ 的 `bluetoothctl`、`rfkill` 和 `notify-send`。

```bash
./scripts/install-rofi
./scripts/desktop-theme init
hyprctl reload
```

安装脚本会链接 Rofi 配置，并按当前仓库位置在用户的 `applications` 目录生成 6 个启动项。重复运行可以更新路径。遇到其他 Rofi 配置或同名启动项时，脚本会提示先备份。主题配色和工作流脚本由 Git 管理，运行时的 `rofi/theme-active.rasi` 由主题命令生成。

按 `Super + D`（本机为左 Alt + D）搜索应用和操作，或右键点击 Waybar 的主题图标。用 `Super + P` 切换窗口或激活托盘应用。收进托盘的 QQ、WeChat 等应用会显示为 `QQ · Tray`、`WeChat · Tray`。

| 输入 | 操作 |
| --- | --- |
| `shutdown`、`reboot`、`suspend`、`hibernate`、`lock` | 选择电源操作。关机、重启、待机和休眠需要再次确认。 |
| `bluetooth`、`bt` | 打开 Waybar 使用的蓝牙菜单。 |
| `close firefox` | 在筛选后的列表中选择要关闭的窗口。 |
| `kill qq`、`kill wechat` | 从有窗口或托盘图标的应用中选择进程并确认。强制结束会关闭该进程所有窗口，可能丢失未保存的内容。 |
| `dict resilient`、`dict 斟` | 在默认浏览器打开有道词典或汉典。 |

输入 `close`、`kill` 或 `dict` 也可以先打开对应菜单。若输入与应用名重叠，可用 `!workflow` 限定搜索，例如 `!workflow dict resilient`。

在这三个菜单中按 `Alt + ←` 返回上一级，按 `Esc` 退出。强制退出确认页会先返回进程列表，再按一次回到搜索页。返回搜索页时会恢复进入工作流前的搜索词。

## 切换壁纸

壁纸统一放在 `~/Pictures/wallpapers/`，由 `awww` 显示。按 `Super + Shift + W`（本机 `Super` 为左 Alt）打开带缩略图预览的 rofi 选择器，输入文件名即可搜索。

```bash
wallpaper pick             # 打开选择器
wallpaper set goku         # 按文件名关键字或完整路径设置
wallpaper next             # 下一张（命令行）
wallpaper prev             # 上一张（命令行）
wallpaper random           # 随机切换（命令行）
wallpaper list             # 列出壁纸，* 标记当前
wallpaper current          # 查看当前壁纸路径
wallpaper --outputs eDP-1 set goku   # 只应用到指定输出；默认所有输出
```

用 FFmpeg 将 MP4 转为循环播放的动态 WebP。默认保留原视频，按原比例缩放到 2048×1152 以内，帧率为 30。输出写入壁纸库，已有同名文件时可以用 `--name` 另取名称。

```bash
wallpaper convert ~/Downloads/scene.mp4
wallpaper --outputs eDP-1 convert ~/Downloads/scene.mp4 --name scene-15fps --fps 15 --apply
```

加上 `--apply` 会在转换完成后立即切换壁纸。动态 WebP 和 GIF 在电池供电时暂停，接电时如果所有屏幕都有平铺或全屏窗口也会暂停。切换到空工作区即可查看动画。

也可用环境变量 `WALLPAPER_OUTPUTS=eDP-1` 固定输出。切换默认使用从屏幕中心向外扩散的圆形动画（0.8 秒）；可用 `AWWW_TRANSITION`（如 `random`、`outer`、`wave`）、`AWWW_TRANSITION_POS`（如 `center`、`top-left`、`0.3,0.6`）和 `AWWW_TRANSITION_DURATION` 调整。登录时 Hyprland 会通过 `~/.local/state/wallpaper/current` 自动恢复上次选择的壁纸。Hyprlock 读取同目录下的 `lock-background`，静态壁纸使用原图，动态 WebP 使用 ImageMagick 提取的首帧。新机器可将 `scripts/wallpaper` 链接到 `~/.local/bin/wallpaper`。
