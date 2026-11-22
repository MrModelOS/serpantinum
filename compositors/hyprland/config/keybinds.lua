local mainMod = _G.mainMod or "SUPER"
local terminal = _G.terminal or "kitty"

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
-- In mixed mode a tiled window is pulled out into floating as soon as it is
-- dragged, so it can be placed anywhere and snap to edges like in GNOME's
-- Tiling Assistant. Tiling and floating keep Hyprland's normal drag.
hl.bind(mainMod .. " + mouse:272", function()
  local w = hl.get_active_window()
  if w and (_G.layoutMode or "mixed") == "mixed" and not w.floating and (w.fullscreen or 0) == 0 then
    hl.dispatch(hl.dsp.window.float({ action = "on", window = w }))
  end
  hl.dispatch(hl.dsp.window.drag())
end, { mouse = true, description = "Move window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- In mixed and floating layouts, dropping a window on the left or right screen
-- edge sends it to the previous or next workspace. Windows stay where they are
-- in tiling mode, where the edge is used by the layout itself.
local function move_window_to_adjacent_workspace()
  local mode = _G.layoutMode or "mixed"
  if mode == "tiling" then return end

  local w = hl.get_active_window()
  if not w or (w.fullscreen or 0) ~= 0 then return end
  if w.workspace and w.workspace.special then return end

  local pos = hl.get_cursor_pos()
  local mon = hl.get_monitor_at_cursor()
  if not pos or not mon or not mon.width then return end

  -- Cursor coordinates are logical, while monitor width is in physical pixels.
  local scale = mon.scale or 1
  local mon_width = mon.width / scale
  local edge = math.max(24, math.floor(mon_width * 0.02))
  local from_left = pos.x - mon.x
  local from_right = mon.x + mon_width - pos.x
  local direction = nil
  local probe = nil

  if from_left <= edge then
    direction = "r-1"
    probe = pos.x - edge
  elseif from_right <= edge then
    direction = "r+1"
    probe = pos.x + edge
  else
    return
  end

  local neighbor = hl.get_monitor_at(probe, pos.y)
  if neighbor and neighbor.name ~= mon.name then return end

  hl.dispatch(hl.dsp.window.move({ window = w, workspace = direction, follow = false }))
end

-- No description so the helper bind stays out of the readable shortcut list.
hl.bind(mainMod .. " + mouse:272", move_window_to_adjacent_workspace, { drag = true, transparent = true })

hl.bind(mainMod .. " + SHIFT + Left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true, description = "Resize window left" })
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true, description = "Resize window right" })
hl.bind(mainMod .. " + SHIFT + Up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true, description = "Resize window up" })
hl.bind(mainMod .. " + SHIFT + Down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true, description = "Resize window down" })

hl.bind(mainMod .. " + CTRL + Left", hl.dsp.window.move({ direction = "l" }), { description = "Move window left" })
hl.bind(mainMod .. " + CTRL + Right", hl.dsp.window.move({ direction = "r" }), { description = "Move window right" })
hl.bind(mainMod .. " + CTRL + Up", hl.dsp.window.move({ direction = "u" }), { description = "Move window up" })
hl.bind(mainMod .. " + CTRL + Down", hl.dsp.window.move({ direction = "d" }), { description = "Move window down" })

-- GNOME-style window management. The arrow keys pull a floating window back
-- into the tiling layout, move it around in the layout, and maximize/restore
-- it without touching the mouse.
local function tiled_active_window()
  local w = hl.get_active_window()
  if not w or (w.fullscreen or 0) == 2 then return nil end
  if (w.fullscreen or 0) == 1 then
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = w }))
  end
  if w.floating then
    hl.dispatch(hl.dsp.window.float({ action = "off", window = w }))
  end
  return w
end

local function move_active_window(direction)
  if not tiled_active_window() then return end
  hl.dispatch(hl.dsp.window.move({ direction = direction }))
end

hl.bind(mainMod .. " + Left", function() move_active_window("l") end, { description = "Tile / move window left" })
hl.bind(mainMod .. " + Right", function() move_active_window("r") end, { description = "Tile / move window right" })
hl.bind(mainMod .. " + Up", function()
  local w = tiled_active_window()
  if not w then return end
  hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "set", window = w }))
end, { description = "Tile / maximize window" })
hl.bind(mainMod .. " + Down", function()
  local w = hl.get_active_window()
  if not w then return end
  if w.floating then
    hl.dispatch(hl.dsp.window.float({ action = "off", window = w }))
  else
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = w }))
  end
end, { description = "Restore / tile window" })

hl.bind(mainMod .. " + ALT + Left", hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(mainMod .. " + ALT + Right", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(mainMod .. " + ALT + Up", hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(mainMod .. " + ALT + Down", hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close window" })
hl.bind(mainMod .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), { description = "Toggle fullscreen" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("serpantinum brightness lower"), { locked = true, description = "Brightness down" })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("serpantinum brightness raise"), { locked = true, description = "Brightness up" })

hl.bind("Print", hl.dsp.exec_cmd("serpantinum screenshot"), { locked = true, description = "Screenshot region" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd("serpantinum screenshot --edit"), { locked = true, description = "Screenshot region and edit" })
hl.bind("SUPER + Print", hl.dsp.exec_cmd("serpantinum screenshot --full"), { locked = true, description = "Screenshot full screen" })
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd("serpantinum screenshot --full --edit"), { locked = true, description = "Screenshot full screen and edit" })

hl.bind("XF86PowerOff", hl.dsp.exec_cmd("serpantinum lock"), { locked = true, description = "Lock screen" })
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("serpantinum lock"), { repeating = true, locked = true, description = "Lock screen" })

hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play / pause" })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play / pause" })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play / pause" })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Previous track" })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Next track" })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("serpantinum volume mic-toggle"), { locked = true, description = "Mute microphone" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("serpantinum volume mute-toggle"), { locked = true, description = "Mute audio" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("serpantinum volume lower"), { repeating = true, locked = true, description = "Volume down" })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("serpantinum volume raise"), { repeating = true, locked = true, description = "Volume up" })

hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("firefox"), { description = "Firefox" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("ski"), { description = "Files" })
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal), { description = "Terminal" })

hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("serpantinum reload"), { description = "Reload shell" })
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("serpantinum msg toggle clipboard"), { description = "Clipboard" })
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("serpantinum msg toggle launcher"), { description = "Launcher" })
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("serpantinum msg toggle music"), { description = "Music player" })
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("serpantinum msg toggle system"), { description = "System panel" })
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("serpantinum msg toggle wallpaper"), { description = "Wallpaper picker" })
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("serpantinum msg toggle calendar"), { description = "Calendar" })
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("serpantinum msg toggle network"), { description = "Network" })
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("serpantinum msg toggle volume"), { description = "Volume panel" })
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd("serpantinum msg toggle settings"), { description = "Settings" })
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("serpantinum msg bar autohide"), { description = "Toggle bar autohide" })

for i = 1, 10 do
  local ws = tostring(i)
  local key = tostring(i % 10)
  hl.bind(mainMod .. " + " .. key, hl.dsp.exec_cmd("serpantinum msg workspace " .. ws), { description = "Workspace " .. ws })
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.exec_cmd("serpantinum msg workspace " .. ws .. " move"), { description = "Move window to workspace " .. ws })
end

-- Shortcuts created in Settings > Keybinds. The file is generated by
-- src/scripts/keybinds.sh and is optional.
local config_home = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
pcall(dofile, config_home .. "/hypr/config/keybinds_custom.lua")
