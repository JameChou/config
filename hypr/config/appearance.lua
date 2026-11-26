hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 0,
    border_size = 1,
    col = {
      active_border = "rgba(9962b7ee)",
      inactive_border = "rgba(595959aa)",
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
      color = "rgba(1a1a1aee)",
    },
    blur = {
      enabled = true,
      size = 3,
      passes = 1,
      vibrancy = 0.1696,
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
