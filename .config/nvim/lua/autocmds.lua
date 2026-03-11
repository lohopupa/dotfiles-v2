local DEVICE_NAME = "cx-2.4g-wireless-receiver"
local ENGLISH_LAYOUT_NUMBER = 0

local function get_current_layout()
  local output = vim.fn.system("hyprctl devices -j")
  local keyboards = vim.fn.json_decode(output)
  for _, keyboard in ipairs(keyboards.keyboards) do
    if keyboard.name == DEVICE_NAME then
      return keyboard.active_layout_index or ENGLISH_LAYOUT_NUMBER
    end
  end
  return ENGLISH_LAYOUT_NUMBER
end

local function swhitch_layout(layout)
  vim.fn.system("hyprctl switchxkblayout " .. DEVICE_NAME .. " " .. layout)
end
--
-- ============================================
-- Neovim Autocommands
-- ============================================

local M = {}

function M.setup()
  M.insert_mode_layout = get_current_layout()
  M.prev_mode = nil
  -- ============ HIGHLIGHT ON YANK ============
  vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup(
      "kickstart-highlight-yank",
      { clear = true }
    ),
    callback = function()
      vim.hl.on_yank()
    end,
  })
  vim.api.nvim_create_autocmd("ModeChanged", {
    desc = "Detect mode changes between insert and normal/visual",
    group = vim.api.nvim_create_augroup("mode-change", { clear = true }),
    pattern = { "*:*" },
    callback = function()
      local mode = vim.api.nvim_get_mode().mode

      if mode == "i" then
        if M.insert_mode_layout ~= ENGLISH_LAYOUT_NUMBER then
          swhitch_layout(M.insert_mode_layout)
        end
      else
        local current_layout = get_current_layout()
        if M.prev_mode == "i" then
          M.insert_mode_layout = current_layout
        end
        if current_layout ~= ENGLISH_LAYOUT_NUMBER then
          swhitch_layout(ENGLISH_LAYOUT_NUMBER)
        end
      end
      M.prev_mode = mode
      --     vim.fn.system(
      --       "echo 'Entered " .. mode .. " mode' foo=" .. M.foo .. " >>./test"
      --     )
    end,
  })
  -- -- ============ EXECUTE LINE COMMAND ============
  vim.api.nvim_create_user_command("ExecuteLine", function()
    local line = vim.fn.getline(".")
    local output = vim.fn.systemlist(line)
    vim.fn.append(vim.fn.line("."), output)
  end, {})
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "kulala",
    callback = function()
      vim.opt.foldlevel = 99
    end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    command = "wincmd L",
  })
  -- ============ AUTO REVERT MODE ===============
  vim.api.nvim_create_autocmd(
    { "FocusGained", "BufEnter" },
    { command = "silent! checktime" }
  )
  -- ============ AUTO VENV ACTIVATION ============
  vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged" }, {
    callback = function()
      local cwd = vim.fn.getcwd()
      local venv_path = cwd .. "/.venv"

      if vim.fn.isdirectory(venv_path) == 1 then
        vim.env.VIRTUAL_ENV = venv_path
        vim.env.PATH = venv_path .. "/bin:" .. vim.env.PATH

        -- tell python lsp to use this venv
        vim.g.python3_host_prog = venv_path .. "/bin/python"

        vim.notify("venv activated: " .. venv_path, vim.log.levels.INFO)
      end
    end,
  })
end

return M
