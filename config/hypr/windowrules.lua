-- Window rules

hl.window_rule({
  name = "suppress-maximize-events",
  match = {
    class = ".*",
  },
  suppress_event = "maximize",
})

hl.window_rule({
  name = "fix-xwayland-drags",
  match = {
    xwayland = true,
    float = true,
    fullscreen = false,
    pin = false,
  },
  no_focus = false,
})

hl.window_rule({
  name = "move-hyprland-run",
  match = {
    class = "hyprland-run",
  },
  move = "20 monitor_h-120",
  float = true,
})

-- Firefox Picture-in-Picture
hl.window_rule({
  name = "pip-firefox",
  match = {
    title = "^(Picture-in-Picture)$",
    class = "^(firefox)$",
  },
  float = true,
  pin = true,
  size = { 640, 360 },
  move = "100%-660 100%-400",
  opacity = 0.95,
})

-- Chrome/Chromium Picture-in-Picture
hl.window_rule({
  name = "pip-chrome",
  match = {
    title = "^(Picture.in.picture|Picture in picture)$",
    class = "^(chrome|chromium|google-chrome)$",
  },
  float = true,
  pin = true,
  size = { 640, 360 },
  move = "100%-660 100%-400",
  opacity = 0.95,
})

-- Brave Picture-in-Picture
hl.window_rule({
  name = "pip-brave",
  match = {
    title = "^(Picture.in.picture|Picture in picture)$",
    class = "^(brave|Brave-browser)$",
  },
  float = true,
  pin = true,
  size = { 640, 360 },
  move = "100%-660 100%-400",
  opacity = 0.95,
})

-- MPV as floating PiP
hl.window_rule({
  name = "pip-mpv",
  match = {
    class = "^(mpv)$",
    title = "^(.*mpv.*)$",
  },
  float = true,
  pin = true,
  size = { 640, 360 },
  move = "100%-660 100%-400",
})

hl.window_rule({
  name = "satty-float",
  match = {
    class = "com.gabm.satty",
  },
  float = true,
})

-- hl.window_rule({
--   name = "spotify",
--   match = {
--     class = "Spotify",
--   },
--   workspace = "11 silent",
-- })

-- hl.window_rule({
--   name = "telegram",
--   match = {
--     class = "org.telegram.desktop",
--   },
--   workspace = "11 silent",
-- })

-- hl.window_rule({
--   name = "discord",
--   match = {
--     class = "discord",
--   },
--   workspace = "12 silent",
-- })
--
hl.window_rule({
  name = "walker",
  match = {
    class = "walker",
  },
  monitor = "DP-2",
})

-- OCR nvim
hl.window_rule({
  name = "ocr-nvim",
  match = {
    class = "ocr-nvim",
  },
  float = true,
  center = true,
  size = { 1000, 900 },
})

-- Fuzzel
hl.window_rule({
  name = "fuzzel",
  match = {
    class = "^(fuzzel)$",
  },
  monitor = "DP-2",
  float = true,
  center = true,
  focus_on_activate = true,
})

-- AmneziaVPN
hl.window_rule({
  name = "amnezia-vpn",
  match = {
    class = "AmneziaVPN",
  },
  monitor = "DP-2",
  float = true,
  center = true,
  focus_on_activate = true,
})
