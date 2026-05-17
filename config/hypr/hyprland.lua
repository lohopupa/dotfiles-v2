-- Hyprland Lua Configuration
-- Since Hyprland 0.55, hyprlang is deprecated in favor of lua.
-- Each require() is a separate Lua scope; errors in one file don't stop others.

require("env")
require("monitors")
require("autostart")
require("appearance")
require("input")
require("keybindings")
require("workspaces")
require("windowrules")
require("permissions")
