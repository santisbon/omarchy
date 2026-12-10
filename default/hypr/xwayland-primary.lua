-- Keep the primary X screen on the focused monitor.
--
-- Programs under Xwayland, most games among them, size themselves for the
-- primary X screen, and take the first screen Xwayland lists when none is
-- primary. Hyprland never sets one, so a game started on any other monitor
-- draws a picture sized for the first one, centered off its own window. With
-- the primary screen following focus, a program sizes itself for the monitor
-- it starts on.
--
-- While a game window is open the primary screen stays where it is: Wine
-- follows X's screen layout, and moving the primary screen under a running
-- game could disturb it.

local M = {}

-- Monitor names are connector names such as "DP-1" or "eDP-1"; anything else
-- is not passed to the shell.
local function command(name)
  if type(name) ~= "string" or not name:match("^[%w_.-]+$") then
    return nil
  end
  return "xrandr --output '" .. name .. "' --primary"
end
M.command = command

local function game_open()
  for _, window in ipairs(hl.get_windows() or {}) do
    if o.has_tag(window, "game") then
      return true
    end
  end
  return false
end

function M.follow(monitor)
  if monitor == nil or monitor.is_mirror or game_open() then
    return
  end
  local cmd = command(monitor.name)
  if cmd then
    hl.exec_cmd(cmd)
  end
end

local function follow_active()
  M.follow(hl.get_active_monitor())
end

hl.on("monitor.focused", M.follow)
-- Xwayland lists its screens again when monitors come and go.
hl.on("hyprland.start", follow_active)
hl.on("monitor.added", follow_active)
hl.on("monitor.removed", follow_active)

return M
