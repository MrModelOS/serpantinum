---
sidebar_position: 1
title: Hyprland
sidebar_label: Hyprland
slug: /configure/compositors/hyprland
---

# Hyprland

Configuration is stored in `~/.config/hypr`. The main file is `hyprland.lua`, which loads modules from the `config/` directory:

- `variables.lua` - modifier keys, default applications, and the managed window layout mode
- `env.lua` - environment variables
- `autostart.lua` - startup processes
- `monitors.lua` - display and resolution setup
- `settings.lua` - window decorations, blur, animations, and input
- `keybinds.lua` - keybindings for compositor actions and shell controls

## Window layout

`variables.lua` stores the layout mode used by `settings.lua`:

```lua
layoutMode = "mixed"
```

- `tiling` - application windows tile. Dialogs and small utility windows open floating.
- `mixed` - application windows tile by default, and dialogs and small utility windows open floating. Drag a tiled window with **Super + left mouse button** to float it. Floating windows snap to screen edges and nearby windows, similar to GNOME's Tiling Assistant. This is the default mode.
- `floating` - every window floats freely and opens centered.

Change it from **Settings → General** or from the command line:

```bash
serpantinum layout tiling
serpantinum layout mixed
serpantinum layout floating
```

The value is also stored in `settings.json` as `windowLayout.mode`, so the last selected mode is restored on the next login. Floating and tiled states of already-open windows are updated immediately.

In `mixed` and `floating` modes you can send a window to another workspace with the mouse: drag it to the left or right edge of the screen and release it. The window moves to the previous or next workspace while you stay on the current one.

## Autostart

The shell daemon and clipboard history are launched from `config/autostart.lua`:

```lua
hl.on("hyprland.start", function()
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
  hl.exec_cmd("serpantinumd start")
end)
```

`serpantinumd start` also starts the [audio engine](/audio).

## Keybindings

| Shortcut | Window action |
| --- | --- |
| **Super + Left / Right** | Return a floating window to the tiling layout and move or swap it in that direction. |
| **Super + Up** | Tile the focused window if needed and maximize it. |
| **Super + Down** | Restore a maximized window or return a floating window to the tiling layout. |
| **Super + Alt + arrow** | Focus the neighboring window. |
| **Super + Ctrl + arrow** | Move the focused window in the layout. |
| **Super + Shift + arrow** | Resize the focused window. |

Shell overlays and controls are bound in `config/keybinds.lua` using `serpantinum msg toggle <module>`:

- `launcher` - application launcher
- `system` - system control panel
- `clipboard` - clipboard history
- `music` - media player
- `wallpaper` - wallpaper selector
- `calendar` - calendar popout
- `network` - wi-fi and network connections
- `volume` - audio output and input slider
- `settings` - open Serpantinum settings; the **General** tab switches the window layout mode, and the **Keybinds** tab lists all active shortcuts, lets you edit or translate their descriptions, and add your own shortcuts with the **+** button

Workspace switching is routed through the shell to update bar indicators:

```lua
for i = 1, 10 do
  hl.bind("SUPER + " .. (i % 10), hl.dsp.exec_cmd("serpantinum msg workspace " .. i))
  hl.bind("SUPER + SHIFT + " .. (i % 10), hl.dsp.exec_cmd("serpantinum msg workspace " .. i .. " move"))
end
```

Custom shortcuts created with **+** in the Keybinds tab are stored in `settings.json` as `keybinds.custom` and written to `config/keybinds_custom.lua`, which `config/keybinds.lua` loads at the end. The trash button on any row moves that shortcut to `keybinds.trash` without asking: custom entries are dropped from `keybinds.custom`, and built-in ones are added to `keybinds.removed` and unbound with `hl.unbind` in the same generated file. Trashed shortcuts can be restored from the **Deleted shortcuts** section or with `Ctrl+Z` within 30 days; after that they are deleted permanently. **Empty trash** asks for confirmation and deletes the whole list at once. The generated file is rewritten on every change and must not be edited by hand.

Quick utility actions:
- Lock screen: `serpantinum lock`
- Reload shell: `serpantinum reload`
- Bar autohide: `serpantinum msg bar autohide`
- Screenshots: `serpantinum screenshot` (add `--edit`, `--full`, or `--full --edit`)
- Brightness: `serpantinum brightness lower` and `serpantinum brightness raise`
- Volume: `serpantinum volume lower`, `serpantinum volume raise`, and `serpantinum volume mute-toggle`
