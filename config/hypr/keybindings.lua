local mainMod = "SUPER"
-- TODO: Create bind_cmd functions
-- or create a map
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(web_browser))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(menu))

-- TODO: do it better
hl.bind("Print", hl.dsp.exec_cmd("/home/lohopupa/dotfiles/bin/scr"))
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd(ocr_cmd))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind(
  mainMod .. " + V",
  hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu | cliphist decode | wl-copy")
)
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd("hyprlock"))

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.kill())

hl.unbind("CTRL + RETURN")

-- TODO: Find out what is the deal with dispatch
hl.bind(mainMod .. " + F", function()
  hl.dispatch(hl.dsp.window.fullscreen(), "1")
end)
hl.bind(mainMod .. " + SHIFT + F", function()
  hl.dispatch(hl.dsp.window.fullscreen(), "0")
end)
hl.bind(mainMod .. " + CTRL + F", function()
  hl.dispatch(hl.dsp.window.fullscreen_state(), "0 2")
end)

hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }))

-- Direction bindings
local directions = {
  h = "left",
  l = "right",
  k = "up",
  j = "down",
}

for key, direction in pairs(directions) do
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = direction }))
end

local workspaces = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }

for _, ws in ipairs(workspaces) do
  hl.bind(mainMod .. " + " .. ws, hl.dsp.focus({ workspace = ws }))
  hl.bind(
    mainMod .. " + SHIFT + " .. ws,
    hl.dsp.window.move({ workspace = ws })
  )
end

hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ workspace = "e-1" }))

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(
  mainMod .. " + SHIFT + S",
  hl.dsp.window.move({ workspace = "special:magic" })
)

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
