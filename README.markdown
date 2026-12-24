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

按 `Super + Shift + T` 或点击 Waybar 左侧的主题按钮，可以在当前默认外观和 Gruvbox Dark 之间切换。桌面默认使用 Catppuccin Mocha，Neovim 保留 Kanagawa。Hyprlock 在下次锁屏时取用所选配色。

```bash
desktop-theme status
desktop-theme list
desktop-theme set gruvbox-dark
desktop-theme set default
```

新机器可将 `scripts/desktop-theme` 链接到 `~/.local/bin/desktop-theme`。Hyprland 启动时会初始化主题链接，也可运行 `desktop-theme init` 手动初始化。主题文件在 `themes/`，当前选择保存在 `${XDG_STATE_HOME:-~/.local/state}/desktop-theme/current`。Neovim 通过自己的 `shinn.configs.theme` 模块读取同一个主题入口。
