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
  -- local insert_layout = get_current_layout()

  -- ============ LSP COMPLETION ============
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

  -- ============ LSP KEYMAPS (buffer-local) ============
  local km = require("core.keymaps")

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("my-lsp-keymaps", { clear = true }),
    callback = function(event)
      local client = vim.lsp.get_client_by_id(event.data.client_id)
      local function supports(client_, method, bufnr)
        if vim.fn.has("nvim-0.11") == 1 then
          return client_:supports_method(method, bufnr)
        else
          return client_.supports_method(method, { bufnr = bufnr })
        end
      end

      if
        client
        and supports(
          client,
          vim.lsp.protocol.Methods.textDocument_documentHighlight,
          event.buf
        )
      then
        local hl_group =
          vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
          buffer = event.buf,
          group = hl_group,
          callback = vim.lsp.buf.document_highlight,
        })
        vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
          buffer = event.buf,
          group = hl_group,
          callback = vim.lsp.buf.clear_references,
        })
        vim.api.nvim_create_autocmd("LspDetach", {
          group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
          callback = function(ev)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds({ group = hl_group, buffer = ev.buf })
          end,
        })
      end
    end,
  })

  -- ============ FILETYPE ============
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
      local home = vim.fn.expand("~")
      local stop_at = vim.fn.fnamemodify(home, ":h") -- e.g. /home, not /home/you
      local dir = vim.fn.getcwd()

      while dir ~= stop_at and dir ~= "/" do
        local venv = dir .. "/.venv"
        if vim.fn.isdirectory(venv) == 1 then
          vim.env.VIRTUAL_ENV = venv
          vim.env.PATH = venv .. "/bin:" .. vim.env.PATH
          vim.g.python3_host_prog = venv .. "/bin/python"
          vim.notify("venv: " .. venv, vim.log.levels.INFO)
          return
        end
        local parent = vim.fn.fnamemodify(dir, ":h")
        if parent == dir then
          break
        end -- safety: already at fs root
        dir = parent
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
