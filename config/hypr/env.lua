-- Environment variables
-- In Lua, use hl.env() for env vars and define local variables for bind shortcuts

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("TERMINAL", "kitty")

-- Variables for use in keybindings
terminal = "kitty"
fileManager = "dolphin"
menu = "fuzzel"
ocr_cmd = "ocr"
screenshot = "scr"
web_browser = "google-chrome-stable"

primary = "eDP-1"
secondary = "DP-1"
vertical = "HDMI-A-2"
