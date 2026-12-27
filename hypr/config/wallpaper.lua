local state = os.getenv("XDG_STATE_HOME")
if not state or state == "" then
  state = os.getenv("HOME") .. "/.local/state"
end

-- 只控制动图，静态壁纸的切换动画按原设置播放。
local function animated()
  local file = io.open(state .. "/wallpaper/current", "rb")
  if not file then return false end
  local header = file:read(21) or ""
  file:close()
  return header:sub(1, 3) == "GIF"
    or (header:sub(13, 16) == "VP8X" and #header == 21 and header:byte(21) % 4 >= 2)
end

local function on_battery()
  local file = io.open("/sys/class/power_supply/BAT0/status", "r")
  if not file then return false end
  local status = file:read("*l")
  file:close()
  return status == "Discharging"
end

local function covered(workspace)
  if not workspace then return false end
  for _, window in ipairs(workspace:get_windows()) do
    if window.mapped and not window.hidden and (not window.floating or (window.fullscreen or 0) ~= 0) then
      return true
    end
  end
  return false
end

local function should_pause()
  if on_battery() then return true end
  -- awww 的暂停作用于整个守护进程，任一屏幕露出桌面时都保留播放。
  for _, monitor in ipairs(hl.get_monitors()) do
    if monitor.dpms_status and not monitor.is_mirror
      and not covered(monitor.active_workspace) and not covered(monitor.active_special_workspace) then
      return false
    end
  end
  return true
end

local paused
local function update()
  local playing = animated()
  local pause = playing and should_pause()
  if paused == nil and not playing then
    paused = false
  end
  if pause ~= paused then
    hl.exec_cmd(pause and "awww pause" or "awww unpause")
    paused = pause
  end
end

return hl.timer(update, { type = "repeat", timeout = 1000 })
