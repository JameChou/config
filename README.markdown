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

## 手动切换主题

按 `Super + Shift + T`（本机映射为左 Alt）或点击 Waybar 左侧的主题按钮，可以在当前默认外观和 Gruvbox Dark 之间切换。默认主题为桌面的 Catppuccin Mocha、Neovim 的 Kanagawa、Zsh 的 Catppuccin、tmux 的 Tokyo Night 和 Yazi 的 Catppuccin Mocha。Hyprlock 在下次锁屏时取用所选配色。

```bash
desktop-theme status
desktop-theme list
desktop-theme set gruvbox-dark
desktop-theme set default
```

切换时 tmux 状态栏即时刷新，Zsh 在下一次显示提示符时更新。部署前已经打开的 Zsh 可以运行 `source ~/Documents/config/oh-my-posh/desktop-theme.zsh` 载入主题支持。tmux 的两套主题都由 TPM 管理。

Fcitx5 候选窗口随主题切换，默认使用已安装的 `catppuccin-mocha-blue`，Gruvbox 使用仓库里的金色高亮主题。Yazi 通过 `yazi/theme.toml` 软链接读取当前主题；已经打开的 Yazi 按 `, t` 重新加载主题，新打开的窗口会自动使用当前主题。两套主题下 Kitty 的不透明度为 `0.85`。Gruvbox 的 Kitty 背景是 `#1d2021`，在其中打开 Neovim 时，编辑区使用实色 `#282828`。

新机器可将 `scripts/desktop-theme` 链接到 `~/.local/bin/desktop-theme`。Hyprland 启动时会初始化主题链接，也可运行 `desktop-theme init` 手动初始化。主题文件在 `themes/`，当前选择保存在 `${XDG_STATE_HOME:-~/.local/state}/desktop-theme/current`。Neovim 通过自己的 `shinn.configs.theme` 模块读取同一个主题入口。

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

也可用环境变量 `WALLPAPER_OUTPUTS=eDP-1` 固定输出。切换默认使用从屏幕中心向外扩散的圆形动画（0.8 秒）；可用 `AWWW_TRANSITION`（如 `random`、`outer`、`wave`）、`AWWW_TRANSITION_POS`（如 `center`、`top-left`、`0.3,0.6`）和 `AWWW_TRANSITION_DURATION` 调整。登录时 Hyprland 会自动恢复上次选择的壁纸；Hyprlock 通过 `~/.local/state/wallpaper/current` 软链接跟随当前壁纸。新机器可将 `scripts/wallpaper` 链接到 `~/.local/bin/wallpaper`。
