hl.config({
  animations = {
    enabled = true
  },
})

-- 进入时快速响应、平缓收尾，离开时逐渐加速。
hl.curve("ease_enter", { type = "bezier", points = { { 0.2, 0.65 }, { 0.3, 1 } } })
hl.curve("ease_leave", { type = "bezier", points = { { 0.35, 0 }, { 0.7, 0.55 } } })
hl.curve("ease_move", { type = "bezier", points = { { 0.25, 0.4 }, { 0.25, 1 } } })

-- 窗口开合用小幅缩放，平铺布局调整继承 windows 的移动曲线。
hl.animation({ leaf = "windows", enabled = true, speed = 1.8, bezier = "ease_move" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.1, bezier = "ease_enter", style = "popin 92%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "ease_leave", style = "popin 92%" })

-- 淡入淡出与窗口缩放同步。
hl.animation({ leaf = "fade", enabled = true, speed = 1.8, bezier = "ease_move" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2.1, bezier = "ease_enter" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.5, bezier = "ease_leave" })

-- Rofi 直接显示，避免菜单切换时等待图层动画。
hl.layer_rule({
  name = "rofi-no-animation",
  match = { namespace = "^rofi$" },
  no_anim = true,
})

-- 图层（wlogout 等）
hl.animation({ leaf = "layers", enabled = true, speed = 1.8, bezier = "ease_move" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 1.8, bezier = "ease_enter", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.4, bezier = "ease_leave" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.8, bezier = "ease_enter" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.4, bezier = "ease_leave" })

-- 其他
hl.animation({ leaf = "border", enabled = true, speed = 1.6, bezier = "ease_move" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 3, bezier = "ease_move" })

-- 普通工作区保持瞬切。
hl.animation({ leaf = "workspaces", enabled = false })
hl.animation({ leaf = "workspacesIn", enabled = false })
hl.animation({ leaf = "workspacesOut", enabled = false })

-- scratchpad 不算 workspace 切换，保留一个快速的纵向滑入
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 2.2, bezier = "ease_enter", style = "slidevert" })
hl.animation({ leaf = "specialWorkspaceOut", enabled = true, speed = 1.6, bezier = "ease_leave", style = "slidevert" })
