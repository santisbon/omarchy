local keyboard = require("default.hypr.keyboard")

-- Essential application bindings.
o.bind("SUPER + RETURN", "Terminal", o.launch_terminal())
o.bind("SUPER + SHIFT + RETURN", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + F", "File manager", { omarchy = "files" })
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { omarchy = "files-cwd" })
o.bind("SUPER + SHIFT + B", "Browser", { omarchy = "browser" })
o.bind("SUPER + SHIFT + ALT + B", "Browser (private)", { omarchy = "browser --private" })
o.bind("SUPER + SHIFT + N", "Editor", { omarchy = "editor" })

if o.preinstalled_bindings_enabled() then
  -- Bindings for preinstalled Omarchy applications, TUIs, and web apps.
  o.bind("SUPER + ALT + RETURN", "Tmux", { omarchy = "terminal-tmux" })
  o.bind("SUPER + CTRL + RETURN", "Herdr", { omarchy = "terminal-herdr" })
  o.bind("SUPER + SHIFT + ALT + M", "Music TUI", { tui = "cliamp", focus = true })
  o.bind("SUPER + SHIFT + O", "Obsidian", { omarchy = "obsidian" })
  o.bind("SUPER + SHIFT + " .. keyboard.key("SLASH"), "Passwords", { omarchy = "1password" })
  -- GNOME Calculator in place of Omarchy's Omacalc, which has no Ubuntu build.
  o.bind("SUPER + SHIFT + Q", "Calculator", "gnome-calculator")
  o.bind("XF86Calculator", "Calculator", "gnome-calculator")

  -- Hotkeys for apps and web apps whose services depend on the region
  -- (docs/regions.md).
  require("default.hypr.require_optional").module("default.hypr.bindings.regions." .. o.region())
end

-- Thunderbird, from Install > Service (the Snap Store), on the key HEY's email binding used:
-- bound only while its snap is installed. Hyprland reads bindings when it loads its
-- configuration, so the Thunderbird install and remove entries reload it afterwards.
if o.cmd_present("/snap/bin/thunderbird") then
  o.bind("SUPER + SHIFT + E", "Email", o.launch_sole("thunderbird", "/snap/bin/thunderbird"))
end
