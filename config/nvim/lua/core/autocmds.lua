-- ============================================================================
-- Autocommands
-- ============================================================================

local DEVICE_NAME = "cx-2.4g-wireless-receiver"
local ENGLISH_LAYOUT = 0

local function get_current_layout()
  local output = vim.fn.system("hyprctl devices -j")
  local keyboards = vim.fn.json_decode(output)
  for _, kb in ipairs(keyboards.keyboards) do
    if kb.name == DEVICE_NAME then
      return kb.active_layout_index or ENGLISH_LAYOUT
    end
  end
  return ENGLISH_LAYOUT
end

local function switch_layout(layout)
  vim.fn.system("hyprctl switchxkblayout " .. DEVICE_NAME .. " " .. layout)
end

local M = {}

function M.setup()
  local insert_layout = get_current_layout()

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("my.lsp", { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if not client then
        return
      end

      if client:supports_method("textDocument/completion") then
        vim.lsp.completion.enable(true, client.id, args.buf, {
          autotrigger = true,
        })
      end
    end,
  })
  vim.api.nvim_create_autocmd("FileType", {
    callback = function()
      pcall(vim.treesitter.start)
    end,
  })
  -- ============ HIGHLIGHT ON YANK ============
  vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight yanked text",
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    callback = function()
      vim.hl.on_yank()
    end,
  })

  -- -- ============ MODE CHANGE (keyboard layout) ============
  -- vim.api.nvim_create_autocmd("ModeChanged", {
  --   desc = "Switch keyboard layout on mode change",
  --   group = vim.api.nvim_create_augroup("mode-layout", { clear = true }),
  --   pattern = { "*:*" },
  --   callback = function()
  --     local mode = vim.api.nvim_get_mode().mode
  --
  --     if mode == "i" then
  --       if insert_layout ~= ENGLISH_LAYOUT then
  --         switch_layout(insert_layout)
  --       end
  --     else
  --       local current = get_current_layout()
  --       if mode == "n" or mode == "v" then
  --         insert_layout = current
  --       end
  --       if current ~= ENGLISH_LAYOUT then
  --         switch_layout(ENGLISH_LAYOUT)
  --       end
  --     end
  --   end,
  -- })
  --
  -- ============ FOLD LEVEL FOR KULALA ============
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "kulala",
    callback = function()
      vim.opt.foldlevel = 99
    end,
  })

  -- ============ QF WINDOW ============
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    command = "wincmd L",
  })

  -- ============ AUTO REVERT ============
  vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
    command = "silent! checktime",
  })

  -- ============ AUTO VENV ACTIVATION ============
  vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged" }, {
    callback = function()
      local cwd = vim.fn.getcwd()
      local venv = cwd .. "/.venv"
      if vim.fn.isdirectory(venv) == 1 then
        vim.env.VIRTUAL_ENV = venv
        vim.env.PATH = venv .. "/bin:" .. vim.env.PATH
        vim.g.python3_host_prog = venv .. "/bin/python"
        vim.notify("venv: " .. venv, vim.log.levels.INFO)
      end
    end,
  })

  -- ============ USER COMMANDS ============
  vim.api.nvim_create_user_command("ExecuteLine", function()
    local line = vim.fn.getline(".")
    local output = vim.fn.systemlist(line)
    vim.fn.append(vim.fn.line("."), output)
  end, {})
end

-- ============ AUTOSUGGEST ============
require("extra.autosuggest")

return M
