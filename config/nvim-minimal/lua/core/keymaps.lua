local M = {}

local keymaps_list = {}

local function track(mode, lhs, desc)
  if desc and desc ~= "" then
    table.insert(keymaps_list, { mode = mode, lhs = lhs, desc = desc })
  end
end

function M.map(mode, lhs, rhs, opts)
  opts = opts or {}
  local desc = opts.desc or ""
  vim.keymap.set(mode, lhs, rhs, opts)
  if desc ~= "" then
    track(mode, lhs, desc)
  end
end

function M.get_keymaps()
  return keymaps_list
end

function M.setup()
  local map = M.map

  map({ "v" }, "<Tab>", function()
    return ">gv"
  end, { expr = true, desc = "Move selection" })

  map({ "v" }, "<S-Tab>", function()
    return "<gv"
  end, { expr = true, desc = "Move selection" })

  -- ============ BASIC ============
  map("n", "<leader>w", function()
    vim.cmd("write")
  end, { desc = "[W]rite buffer" })

  -- ============ SEARCH ============
  local telescope = require("telescope.builtin")
  map("n", "<leader>sf", telescope.find_files, { desc = "[S]earch [F]iles" })
  map("n", "<leader>sg", telescope.live_grep, { desc = "[S]earch [G]rep" })
  map("n", "<leader>/", telescope.current_buffer_fuzzy_find, { desc = "[/] Search in file" })
  map("n", "<leader>sy", telescope.lsp_document_symbols, { desc = "[S]earch [Y]mbols" })
  map("n", "<leader>sY", telescope.lsp_workspace_symbols, { desc = "[S]earch workspace [Y]mbols" })
  map("n", "<leader>sb", telescope.buffers, { desc = "[S]earch [B]uffers" })
  map("n", "<leader>ss", telescope.builtin, { desc = "[S]earch [S]elect Telescope" })
  map("n", "<leader>sh", telescope.help_tags, { desc = "[S]earch [H]elp" })
  map("n", "<leader>sk", telescope.keymaps, { desc = "[S]earch [K]eymaps" })
  map("n", "<leader>sc", telescope.commands, { desc = "[S]earch [C]ommands" })
  map("n", "<leader>sr", telescope.resume, { desc = "[S]earch [R]esume" })
  map("n", "<leader>s.", telescope.oldfiles, { desc = "[S]earch Recent Files" })
  map("n", "<leader>s/", function()
    telescope.live_grep({
      grep_open_files = true,
      prompt_title = "Live Grep in Open Files",
    })
  end, { desc = "[S]earch [/] in Open Files" })
  map("n", "<leader>sn", function()
    telescope.find_files({ cwd = vim.fn.stdpath("config") })
  end, { desc = "[S]earch [N]eovim files" })
  map("n", "<leader><leader>", telescope.buffers, { desc = "[ ] Find existing buffers" })

  -- ============ LSP ============
  map("n", "K", '<cmd>lua vim.lsp.buf.hover({border = "rounded"})<cr>', { desc = "Hover documentation" })
  map("n", "<leader>la", vim.lsp.buf.code_action, { desc = "[L]SP [A]ction" })
  map("n", "<leader>lf", function()
    require("conform").format({ async = true, lsp_fallback = true })
  end, { desc = "[L]SP [F]ormat" })
  map("v", "<leader>lf", function()
    require("conform").format({ async = true, lsp_fallback = true })
  end, { desc = "[L]SP [F]ormat selection" })

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("keymaps-lsp", { clear = true }),
    callback = function(event)
      local lsp_map = function(keys, func, desc, mode)
        mode = mode or "n"
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
      end

      lsp_map("grd", telescope.lsp_definitions, "[G]oto [D]efinition")
      lsp_map("grr", telescope.lsp_references, "[G]oto [R]eferences")
      lsp_map("gri", telescope.lsp_implementations, "[G]oto [I]mplementation")
      lsp_map("grt", telescope.lsp_type_definitions, "[G]oto [T]ype Def")
      lsp_map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

      vim.keymap.set("n", "grn", function()
        return ":IncRename " .. vim.fn.expand("<cword>")
      end, { expr = true, buffer = event.buf, desc = "LSP: [R]e[n]ame" })
      lsp_map("gra", vim.lsp.buf.code_action, "[A]ction", { "n", "x" })

      lsp_map("gO", telescope.lsp_document_symbols, "Document [S]ymbols")
      lsp_map("gW", telescope.lsp_dynamic_workspace_symbols, "[W]orkspace symbols")

      local client = vim.lsp.get_client_by_id(event.data.client_id)
      local function supports(client_, method, bufnr)
        if vim.fn.has("nvim-0.11") == 1 then
          return client_:supports_method(method, bufnr)
        else
          return client_.supports_method(method, { bufnr = bufnr })
        end
      end

      if client and supports(client, vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
        local hl_group = vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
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

      if client and supports(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
        lsp_map("<leader>th", function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
        end, "Toggle [I]nlays")
      end
    end,
  })

  -- ============ DIAGNOSTICS ============
  map("n", "<leader>dd", vim.diagnostic.open_float, { desc = "[D]iagnostic float" })
  map("n", "<leader>dl", function()
    telescope.diagnostics({ bufnr = 0 })
  end, { desc = "[D]iagnostics current buffer" })
  map("n", "<leader>dL", function()
    telescope.diagnostics()
  end, { desc = "[D]iagnostics [L]ist workspace" })
  map("n", "<leader>de", function()
    telescope.diagnostics({ bufnr = 0, severity = vim.diagnostic.severity.ERROR })
  end, { desc = "[D]iagnostics [E]rrors buffer" })
  map("n", "<leader>dE", function()
    telescope.diagnostics({ severity = vim.diagnostic.severity.ERROR })
  end, { desc = "[D]iagnostics [E]rrors workspace" })
  map("n", "<leader>dw", function()
    telescope.diagnostics({ severity = vim.diagnostic.severity.WARN })
  end, { desc = "[D]iagnostics [W]arnings workspace" })
  map("n", "<leader>dp", vim.diagnostic.goto_prev, { desc = "[D]iagnostic [P]rev" })
  map("n", "<leader>dn", vim.diagnostic.goto_next, { desc = "[D]iagnostic [N]ext" })

  -- ============ NAVIGATION ============
  map("n", "<leader>gb", "<C-o>zz", { desc = "[G]o [B]ack" })
  map("n", "<leader>gf", "<C-i>zz", { desc = "[G]o [F]orward" })
  map("n", "n", "nzz", { desc = "Next search (centered)" })
  map("n", "N", "Nzz", { desc = "Prev search (centered)" })
  map("n", "*", "*zz", { desc = "Search word (centered)" })
  map("n", "#", "#zz", { desc = "Search word back (centered)" })
  map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down (centered)" })
  map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up (centered)" })

  -- ============ BUFFERS ============
  map("n", "<leader>q", ":bd<CR>", { desc = "[B]uffer [Q]uit" })
  map("n", "<leader>Q", ":bd!<CR>", { desc = "[B]uffer [Q]uit (force)" })
  map("n", "<leader>be", ":enew<CR>", { desc = "[B]uffer [N]ew empty" })
  map("n", "<Tab>", ":BufferLineCycleNext<CR>", { desc = "Next buffer" })
  map("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", { desc = "Prev buffer" })

  -- ============ FILE EXPLORER ============
  map("n", "<leader>.", ":Oil<CR>", { desc = "[.] Explorer" })

  -- ============ GIT ============
  local gs = require("gitsigns")
  map("n", "<C-g>r", gs.reset_hunk, { desc = "[R]eset hunk" })
  map("n", "<C-g>n", gs.next_hunk, { desc = "[N]ext hunk" })
  map("n", "<C-g>p", gs.prev_hunk, { desc = "[P]rev hunk" })
  map("n", "<C-g>s", gs.stage_hunk, { desc = "[S]tage hunk" })
  map("n", "<C-g>u", gs.undo_stage_hunk, { desc = "[U]ndo stage hunk" })
  map("n", "<C-g>h", gs.preview_hunk, { desc = "[H]Preview hunk" })
  map("n", "<C-g>b", gs.blame_line, { desc = "[B]lame line" })

  -- Git conflict resolution
  map("n", "<leader>co", ":Conflict ours<CR>", { desc = "Conflict: [O]urs" })
  map("n", "<leader>ct", ":Conflict theirs<CR>", { desc = "Conflict: [T]heirs" })
  map("n", "<leader>cb", ":Conflict both<CR>", { desc = "Conflict: [B]oth" })
  map("n", "<leader>cd", ":Conflict none<CR>", { desc = "Conflict: [D]iscard" })
  map("n", "<leader>cn", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "W")
  end, { desc = "[N]ext conflict" })
  map("n", "<leader>cp", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "bW")
  end, { desc = "[P]rev conflict" })
  map("n", "<leader>ca", ":Telescope conflict_markers<CR>", { desc = "[A]ll markers" })
  map("n", "<leader>cf", ":Telescope conflict_markers_current<CR>", { desc = "Current [F]ile" })
  map("n", "<leader>cl", ":Telescope conflict_files<CR>", { desc = "File [L]ist" })

  -- ============ MULTI-CURSOR ============
  local mc = require("multicursor-nvim")
  map({ "n", "v" }, "mj", function() mc.lineAddCursor(1) end, { desc = "MC: cursor down" })
  map({ "n", "v" }, "mk", function() mc.lineAddCursor(-1) end, { desc = "MC: cursor up" })
  map({ "n", "v" }, "mn", function() mc.matchAddCursor(1) end, { desc = "MC: match next" })
  map({ "n", "v" }, "mN", function() mc.matchAddCursor(-1) end, { desc = "MC: match prev" })
  map({ "n", "v" }, "ma", function() mc.matchAllAddCursors() end, { desc = "MC: match all" })
  map({ "n", "v" }, "ms", function() mc.skipCursor(1) end, { desc = "MC: skip to next" })
  map("v", "mi", mc.insertVisual, { desc = "MC: insert at start" })
  map("v", "mA", mc.appendVisual, { desc = "MC: append at end" })

  map("n", "<Esc>", function()
    if not mc.cursorsEnabled() then
      mc.enableCursors()
    elseif mc.hasCursors() then
      mc.clearCursors()
    else
      vim.cmd("nohlsearch")
    end
  end, { desc = "Clear cursors / search highlights" })

  -- ============ LINE MOVEMENT ============
  map("n", "<leader>j", ":m .+1<CR>==", { desc = "Move line [D]own" })
  map("n", "<leader>k", ":m .-2<CR>==", { desc = "Move line [U]p" })
  map("v", "<leader>j", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
  map("v", "<leader>k", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

  -- ============ FLASH ============
  map({ "n", "x", "o" }, "s", function()
    require("flash").jump()
  end, { desc = "Flash: Jump" })
  map({ "n", "x", "o" }, "S", function()
    require("flash").treesitter()
  end, { desc = "Flash: Treesitter" })

  -- ============ TROUBLE ============
  map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", { desc = "Trouble: [X] diagnostics" })
  map("n", "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", { desc = "Trouble: [B]uffer diagnostics" })
  map("n", "<leader>xs", "<cmd>Trouble symbols toggle<CR>", { desc = "Trouble: [S]ymbols" })
  map("n", "<leader>xl", "<cmd>Trouble loclist toggle<CR>", { desc = "Trouble: [L]oclist" })
  map("n", "<leader>xq", "<cmd>Trouble qflist toggle<CR>", { desc = "Trouble: [Q]uickfix" })

  -- ============ UTILITIES ============
  map("n", "<leader>yl", function()
    local file = vim.fn.expand("%")
    local line = vim.fn.line(".")
    local loc = file .. ":" .. line
    vim.fn.setreg("+", loc)
    vim.notify(loc .. " copied!")
  end, { desc = "[L]ocation copy" })

  vim.cmd("packadd nvim.undotree")
  map("n", "<leader>u", function()
    require("undotree").open()
  end, { desc = "[U]ndo tree" })

  -- ============ TREESITTER/LSP SELECTION ============
  map({ "n", "x", "o" }, "<A-o>", function()
    if vim.treesitter.get_parser(nil, nil, { error = false }) then
      require("vim.treesitter._select").select_parent(vim.v.count1)
    else
      vim.lsp.buf.selection_range(vim.v.count1)
    end
  end, { desc = "Select parent treesitter node or outer incremental lsp selections" })

  map({ "n", "x", "o" }, "<A-i>", function()
    if vim.treesitter.get_parser(nil, nil, { error = false }) then
      require("vim.treesitter._select").select_child(vim.v.count1)
    else
      vim.lsp.buf.selection_range(-vim.v.count1)
    end
  end, { desc = "Select child treesitter node or inner incremental lsp selections" })

  -- ============ PASS TO WHICH-KEY ============
  local wk = require("which-key")
  wk.add(keymaps_list)
end

return M
