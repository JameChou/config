local state_home = os.getenv("XDG_STATE_HOME")
if not state_home or state_home == "" then
  state_home = os.getenv("HOME") .. "/.local/state"
end
local load_theme = loadfile(state_home .. "/desktop-theme/current/hyprland.lua")
local theme = load_theme and load_theme() or {
  active_border = "rgba(9962b7ee)",
  inactive_border = "rgba(595959aa)",
  shadow = "rgba(1a1a1aee)",
}

-- Waybar 与 Kitty 共用 Hyprland 的背景模糊参数。
hl.layer_rule({
  name = "waybar-blur",
  match = { namespace = "^waybar$" },
  blur = true,
})

hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 0,
    border_size = 1,
    col = {
      active_border = theme.active_border,
      inactive_border = theme.inactive_border,
    },
    resize_on_border = false,
    allow_tearing = false,
    layout = "dwindle",
  },
  decoration = {
    rounding = 5,
    rounding_power = 2,
    active_opacity = 1.0,
    inactive_opacity = 1.0,
    shadow = {
      enabled = true,
      range = 4,
      render_power = 3,
      color = theme.shadow,
    },
    blur = {
      enabled = true,
      size = 8,
      passes = 3,
      vibrancy = 0.2,
    },
  },
  xwayland = {
    force_zero_scaling = true,
  },
  -- 0.57 默认开启此项；NVIDIA 渲染 + Intel 输出的混合显卡下会过滤出无法导入的 dmabuf 格式，
  -- 导致 kitty / Firefox 等 GPU 客户端窗口空白，hyprtoolkit 程序（更新/捐赠弹窗）崩溃。
  -- 恢复 0.56 的默认行为。
  -- quirks = {
  --   skip_non_kms_dmabuf_formats = 0,
  -- },
})
