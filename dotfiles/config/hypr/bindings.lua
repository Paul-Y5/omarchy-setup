-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Personal bindings.
-- Browser (SUPER+SHIFT+B and SUPER+SHIFT+RETURN still work too).
o.bind("SUPER + B", "Browser", { omarchy = "browser" })

-- Close window: SUPER+W -> SUPER+Q
hl.unbind("SUPER + W")
o.bind("SUPER + Q", "Close window", hl.dsp.window.close())

-- Dismiss last notification: SUPER+COMMA -> SUPER+N
hl.unbind("SUPER + comma")
o.bind("SUPER + N", "Dismiss last notification", "omarchy-shell notifications dismissOne")

-- Lock screen explorer
o.bind("SUPER + SHIFT + L", "Lock screen explorer", "omarchy-shell lock explore")

-- Spotify Vinyl (replaces default Music shortcut)
hl.unbind("SUPER + SHIFT + M")
o.bind("SUPER + SHIFT + M", "Spotify", "omarchy-shell shell toggle funcoder.spotify '{}'")

-- >>> spotlight setup tour (managed; rerun via "Run Setup Tour") >>>
o.bind("ALT + SPACE", "Spotlight", "omarchy-shell shell toggle io.github.maajix.spotlight '{}'")
-- <<< spotlight setup tour <<<

-- Toggle workspace layout without the notification pop-up (was: omarchy-hyprland-workspace-layout-toggle).
hl.unbind("SUPER + L")
o.bind("SUPER + L", "Toggle workspace layout", "$HOME/.local/bin/workspace-layout-toggle-quiet")

-- SUPER+SPACE opens Spotlight (was: Omarchy menu).
hl.unbind("SUPER + SPACE")
o.bind("SUPER + SPACE", "Spotlight", "omarchy-shell shell toggle io.github.maajix.spotlight '{}'")
-- SUPER+M stays free: no Omarchy menu, no minimize (the dock is off).
hl.unbind("SUPER + M")

-- Lid close: while docked (external monitor, no immediate lock), shorten the
-- idle-lock timeout to 60s instead of the normal ~8 min. Lid open restores it.
hl.unbind("switch:on:Lid Switch")
hl.unbind("switch:off:Lid Switch")
o.bind("switch:on:Lid Switch", "Lock (short timeout when docked)", "$HOME/.local/bin/lid-close-short-lock", { locked = true })
o.bind("switch:off:Lid Switch", "Restore lock timeout", "$HOME/.local/bin/lid-open-restore-lock", { locked = true })

-- Hide the focused window from screen sharing and screenshots (drawn black there).
o.bind("SUPER + CTRL + M", "Hide window from screen share", "hyprctl dispatch 'hl.dsp.window.set_prop({ prop = \"no_screen_share\", value = \"toggle\" })' && omarchy-notification-send \"Screen share\" \"Window visibility toggled\" -t 2000")

-- Pick a project and open it in VS Code and herdr.
o.bind("SUPER + P", "Open project", "omarchy-launch-tui $HOME/.local/bin/p")
