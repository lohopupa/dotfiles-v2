local M = {}

function M.setup()
  local map = vim.keymap.set
  -- Search for visually selected text
  vim.keymap.set(
    "v",
    "//",
    'y/\\V<C-R>=escape(@","/\\\\")<CR><CR>',
    { noremap = true }
  )
  -- ============ BASIC KEYMAPS ============
  map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
  map("n", "<leader>w", ":write<CR>", { desc = "[W]rite current buffer" })
  -- vim.keymap.set("n", "<leader>x", function()
  --   local line = vim.fn.getline(".")
  --   vim.cmd("silent lua " .. line)
  -- end, { noremap = true })
  -- ============ LSP KEYMAPS (LspAttach) ============
  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
    callback = function(event)
      local lsp_map = function(keys, func, desc, mode)
        mode = mode or "n"
        vim.keymap.set(
          mode,
          keys,
          func,
          { buffer = event.buf, desc = "LSP: " .. desc }
        )
      end

      -- Navigation
      lsp_map(
        "grd",
        require("telescope.builtin").lsp_definitions,
        "[G]oto [D]efinition"
      )
      lsp_map(
        "grr",
        require("telescope.builtin").lsp_references,
        "[G]oto [R]eferences"
      )
      lsp_map(
        "gri",
        require("telescope.builtin").lsp_implementations,
        "[G]oto [I]mplementation"
      )
      lsp_map(
        "grt",
        require("telescope.builtin").lsp_type_definitions,
        "[G]oto [T]ype Definition"
      )
      lsp_map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

      -- Actions
      vim.keymap.set("n", "grn", function()
        return ":IncRename " .. vim.fn.expand("<cword>")
      end, { expr = true, buffer = event.buf, desc = "LSP: [R]e[n]ame" })
      lsp_map(
        "gra",
        vim.lsp.buf.code_action,
        "[G]oto Code [A]ction",
        { "n", "x" }
      )

      -- Symbols
      lsp_map(
        "gO",
        require("telescope.builtin").lsp_document_symbols,
        "Open Document Symbols"
      )
      lsp_map(
        "gW",
        require("telescope.builtin").lsp_dynamic_workspace_symbols,
        "Open Workspace Symbols"
      )

      -- Document highlight
      local client = vim.lsp.get_client_by_id(event.data.client_id)

      local function client_supports_method(client_, method, bufnr)
        if vim.fn.has("nvim-0.11") == 1 then
          return client_:supports_method(method, bufnr)
        else
          return client_.supports_method(method, { bufnr = bufnr })
        end
      end

      if
        client
        and client_supports_method(
          client,
          vim.lsp.protocol.Methods.textDocument_documentHighlight,
          event.buf
        )
      then
        local highlight_augroup =
          vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
          buffer = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd("LspDetach", {
          group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds({
              group = "lsp-highlight",
              buffer = event2.buf,
            })
          end,
        })
      end

      -- Inlay hints
      if
        client
        and client_supports_method(
          client,
          vim.lsp.protocol.Methods.textDocument_inlayHint,
          event.buf
        )
      then
        lsp_map("<leader>th", function()
          vim.lsp.inlay_hint.enable(
            not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf })
          )
        end, "[T]oggle Inlay [H]ints")
      end
    end,
  })

  -- ============ SEARCH ============
  local telescope = require("telescope.builtin")
  map("n", "<leader>sf", telescope.find_files, { desc = "[S]earch [F]iles" })
  map("n", "<leader>sg", telescope.live_grep, { desc = "[S]earch [G]rep" })
  map(
    "n",
    "<leader>ss",
    telescope.current_buffer_fuzzy_find,
    { desc = "[S]earch in [S]ame file" }
  )
  map(
    "n",
    "<leader>/",
    telescope.current_buffer_fuzzy_find,
    { desc = "[/] Search in current file" }
  )
  map(
    "n",
    "<leader>sy",
    telescope.lsp_document_symbols,
    { desc = "[S]earch s[Y]mbols" }
  )
  map(
    "n",
    "<leader>sY",
    telescope.lsp_workspace_symbols,
    { desc = "[S]earch workspace s[Y]mbols" }
  )
  map("n", "<leader>sb", telescope.buffers, { desc = "[S]earch [B]uffers" })
  map(
    "n",
    "<leader>sc",
    ":Telescope conflict_files<CR>",
    { desc = "[S]earch [C]onflict files" }
  )
  map(
    "n",
    "<leader>gca",
    ":Telescope conflict_markers<CR>",
    { desc = "[G]it [C]onflicts [A]ll files" }
  )

  map(
    "n",
    "<leader>gcf",
    ":Telescope conflict_markers_current<CR>",
    { desc = "[G]it [C]onflicts current [F]ile" }
  )

  map(
    "n",
    "<leader>gcl",
    ":Telescope conflict_files<CR>",
    { desc = "[G]it [C]onflict files [L]ist" }
  )
  -- ============ LSP ACTIONS (Additional) ============
  map("n", "<leader>lh", vim.lsp.buf.hover, { desc = "[L]SP [H]over" })
  map("n", "<leader>la", vim.lsp.buf.code_action, { desc = "[L]SP [H]over" })
  map(
    "n",
    "<leader>ld",
    vim.diagnostic.open_float,
    { desc = "[L]ine [D]iagnostics" }
  )
  map("n", "<leader>lf", function()
    require("conform").format({ async = true, lsp_fallback = true })
  end, { desc = "[L]SP [F]ormat file" })
  map("v", "<leader>lf", function()
    require("conform").format({ async = true, lsp_fallback = true })
  end, { desc = "[L]SP [F]ormat selection" })

  -- ============ DIAGNOSTICS ============
  map("n", "<leader>dl", function()
    telescope.diagnostics({ bufnr = 0 })
  end, { desc = "[D]iagnostics current buffer" })

  map(
    "n",
    "<leader>dL",
    telescope.diagnostics,
    { desc = "[D]iagnostics [L]ist workspace" }
  )

  map("n", "<leader>de", function()
    telescope.diagnostics({
      bufnr = 0,
      severity = vim.diagnostic.severity.ERROR,
    })
  end, { desc = "[D]iagnostics [E]rrors current buffer" })

  map("n", "<leader>dE", function()
    telescope.diagnostics({ severity = vim.diagnostic.severity.ERROR })
  end, { desc = "[D]iagnostics [E]rrors workspace" })

  -- Additional useful mappings
  map("n", "<leader>dw", function()
    telescope.diagnostics({ severity = vim.diagnostic.severity.WARN })
  end, { desc = "[D]iagnostics [W]arnings workspace" })

  map("n", "<leader>dp", vim.diagnostic.goto_prev, { desc = "Prev diagnostic" })
  map("n", "<leader>dn", vim.diagnostic.goto_next, { desc = "Next diagnostic" })

  map(
    "n",
    "<leader>dd",
    vim.diagnostic.open_float,
    { desc = "[D]iagnostic float" }
  )

  map("n", "<leader>ds", function()
    vim.diagnostic.show_position_diagnostics()
  end, { desc = "[D]iagnostic [S]how under cursor" })

  -- map("n", "<leader>pn", function()
  --   vim.diagnostic.jump({ count = 1 })
  -- end, { desc = "[P]roblem [N]ext" })
  --
  -- map("n", "<leader>pp", function()
  --   vim.diagnostic.jump({ count = -1 })
  -- end, { desc = "[P]roblem [P]revious" })
  --
  -- map("n", "<leader>pl", telescope.diagnostics, { desc = "[P]roblems [L]ist" })
  -- ============ NAVIGATION (Back/Forward) ============
  map("n", "<leader>gb", "<C-o>zz", { desc = "[G]o [B]ack" })
  map("n", "<leader>gf", "<C-i>zz", { desc = "[G]o [F]orward" })

  -- ============ SELECTION ============
  map("n", "<leader>v", function()
    require("nvim-treesitter.incremental_selection").init_selection()
  end, { desc = "Start [V]isual selection" })
  map("v", "<leader>v", function()
    require("nvim-treesitter.incremental_selection").node_incremental()
  end, { desc = "Expand [V]isual selection" })
  map("v", "<leader>V", function()
    require("nvim-treesitter.incremental_selection").node_decremental()
  end, { desc = "Shrink [V]isual selection" })

  -- ============ BOOKMARKS (Harpoon) ============
  local harpoon = require("harpoon")
  map("n", "<leader>ma", function()
    harpoon:list():add()
  end, { desc = "[M]ark [A]dd bookmark" })
  map("n", "<leader>ml", function()
    harpoon.ui:toggle_quick_menu(harpoon:list())
  end, { desc = "[M]arks [L]ist bookmarks" })

  -- ============ BUFFERS ============
  map(
    "n",
    "<leader>bn",
    ":BufferLineCycleNext<CR>",
    { silent = true, desc = "[B]uffer [N]ext" }
  )
  map(
    "n",
    "<leader>bp",
    ":BufferLineCyclePrev<CR>",
    { silent = true, desc = "[B]uffer [P]revious" }
  )
  map(
    "n",
    "<leader>q",
    ":bd<CR>",
    { silent = true, desc = "[B]uffer [Q] Close" }
  )
  map(
    "n",
    "<leader>Q",
    ":bd!<CR>",
    { silent = true, desc = "[B]uffer [Q] Close (force)" }
  )
  map(
    "n",
    "<leader>be",
    ":enew<CR>",
    { silent = true, desc = "[B]uffer [E]mpty new" }
  )
  map(
    "n",
    "<Tab>",
    ":BufferLineCycleNext<CR>",
    { silent = true, desc = "[Tab] Next buffer" }
  )
  map(
    "n",
    "<S-Tab>",
    ":BufferLineCyclePrev<CR>",
    { silent = true, desc = "[Shift-Tab] Previous buffer" }
  )

  -- ============ FILE EXPLORER ============
  map("n", "<leader>.", ":Oil<CR>", { desc = "[.] File explorer" })

  -- ============ SEARCH CENTERING ============
  map("n", "n", "nzz", { desc = "[n]ext search (centered)" })
  map("n", "N", "Nzz", { desc = "[N] Previous search (centered)" })
  map("n", "*", "*zz", { desc = "[*] Search word (centered)" })
  map("n", "#", "#zz", { desc = "[#] Search word back (centered)" })
  map("n", "<C-d>", "<C-d>zz", { desc = "[Ctrl-d] Scroll down (centered)" })
  map("n", "<C-u>", "<C-u>zz", { desc = "[Ctrl-u] Scroll up (centered)" })

  -- ============ GIT ============
  local gitsigns = require("gitsigns")
  map("n", "<leader>gg", ":LazyGit<CR>", { desc = "[G]it [G]UI (LazyGit)" })
  map("n", "<leader>gr", gitsigns.reset_hunk, { desc = "[G]it [R]eset hunk" })
  map("n", "<leader>gn", gitsigns.next_hunk, { desc = "[G]it [N]ext hunk" })
  map("n", "<leader>gp", gitsigns.prev_hunk, { desc = "[G]it [P]revious hunk" })
  map("n", "<leader>gs", gitsigns.stage_hunk, { desc = "[G]it [S]tage hunk" })
  map(
    "n",
    "<leader>gu",
    gitsigns.undo_stage_hunk,
    { desc = "[G]it [U]ndo stage hunk" }
  )
  map(
    "n",
    "<leader>gP",
    gitsigns.preview_hunk,
    { desc = "[G]it [P]review hunk" }
  )
  map("n", "<leader>gB", gitsigns.blame_line, { desc = "[G]it [B]lame line" })
  map("n", "<leader>gD", ":DiffviewOpen<CR>", { desc = "[G]it [D]iff view" })
  map(
    "n",
    "<leader>gq",
    ":DiffviewClose<CR>",
    { desc = "[G]it [Q]uit diff view" }
  )

  -- ============ GIT CONFLICT RESOLUTION ============
  -- Accept conflict versions
  map(
    "n",
    "<leader>gco",
    ":Conflict ours<CR>",
    { desc = "[G]it [C]onflict [O]urs (current)" }
  )
  map(
    "n",
    "<leader>gct",
    ":Conflict theirs<CR>",
    { desc = "[G]it [C]onflict [T]heirs (incoming)" }
  )
  map(
    "n",
    "<leader>gcb",
    ":Conflict both<CR>",
    { desc = "[G]it [C]onflict [B]oth" }
  )
  map(
    "n",
    "<leader>gcd",
    ":Conflict none<CR>",
    { desc = "[G]it [C]onflict [D]iscard/Accept none" }
  )
  map("n", "<leader>gcn", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "W")
  end, { desc = "[G]it [C]onflict [N]ext" })

  map("n", "<leader>gcp", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "bW")
  end, { desc = "[G]it [C]onflict [P]revious" })

  -- ============ MULTI-CURSOR ============
  local mc = require("multicursor-nvim")

  map({ "n", "v" }, "mj", function()
    mc.lineAddCursor(1)
  end, { desc = "MC: Add cursor down" })
  map({ "n", "v" }, "mk", function()
    mc.lineAddCursor(-1)
  end, { desc = "MC: Add cursor up" })
  map({ "n", "v" }, "mm", function()
    mc.matchAddCursor(1)
  end, { desc = "MC: Match next occurrence" })
  map({ "n", "v" }, "mM", function()
    mc.matchAddCursor(-1)
  end, { desc = "MC: Match prev occurrence" })
  map({ "n", "v" }, "ma", function()
    mc.matchAllAddCursors()
  end, { desc = "MC: Match all occurrences" })
  map({ "n", "v" }, "mq", function()
    mc.skipCursor(1)
  end, { desc = "MC: Skip to next match" })
  map("v", "mI", mc.insertVisual, { desc = "MC: Insert at start of each line" })
  map("v", "mA", mc.appendVisual, { desc = "MC: Append at end of each line" })

  map("n", "<Esc>", function()
    if not mc.cursorsEnabled() then
      mc.enableCursors()
    elseif mc.hasCursors() then
      mc.clearCursors()
    else
      vim.cmd("nohlsearch")
    end
  end, { desc = "Clear cursors / search highlights" })
  -- ============ EXECUTE LINE ============
  map("n", "<leader>e", function()
    local line = vim.fn.getline(".")
    local output = vim.fn.systemlist(line)
    vim.fn.append(vim.fn.line("."), output)
  end, { noremap = true, silent = true, desc = "[E]xecute current line" })

  -- ============ CASE CONVERSION ============
  local cc = require("utils")

  -- Normal mode
  map("n", "<leader>tu", function()
    cc.convert_word(cc.to_upper)
  end, { desc = "[T]ext [U]PPER" })
  map("n", "<leader>tl", function()
    cc.convert_word(cc.to_lower)
  end, { desc = "[T]ext [L]ower" })
  map("n", "<leader>ts", function()
    cc.convert_word(cc.to_snake_case)
  end, { desc = "[T]ext [S]nake_case" })
  map("n", "<leader>tp", function()
    cc.convert_word(cc.to_pascal_case)
  end, { desc = "[T]ext [P]ascalCase" })
  map("n", "<leader>tc", function()
    cc.convert_word(cc.to_camel_case)
  end, { desc = "[T]ext [C]amelCase" })

  -- ============ Undo tree ============
  -- Keymap for undo tree plugin
  map("n", "<leader>u", function()
    require("undotree").toggle()
  end, { desc = "[U]ndo tree toggle" })

  -- ============ OIL FILE BROWSER ============
  -- Oil-specific keymaps (only available in oil buffers)
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "oil",
    callback = function()
      vim.keymap.set("n", "<leader>x", function()
        local oil = require("oil")
        local entry = oil.get_cursor_entry()
        if not entry then
          vim.notify("No file under cursor", vim.log.levels.WARN)
          return
        end

        local dir = oil.get_current_dir()
        if not dir then
          vim.notify("Not in a directory", vim.log.levels.WARN)
          return
        end

        local filepath = dir .. entry.name

        -- Make executable
        vim.fn.system({ "chmod", "+x", filepath })

        if vim.v.shell_error == 0 then
          vim.notify("Made executable: " .. entry.name, vim.log.levels.INFO)
          -- Refresh Oil to show updated permissions
          vim.cmd("edit")
        else
          vim.notify("Failed to chmod", vim.log.levels.ERROR)
        end
      end, { buffer = true, desc = "Oil: Make file executable" })
    end,
  })

  -- Visual mode
  map(
    "x",
    "<leader>tu",
    ":<C-u>lua require('utils').convert_selection(require('utils').to_upper)<CR>",
    { desc = "[T]ext [U]PPER (visual)" }
  )
  map(
    "x",
    "<leader>tl",
    ":<C-u>lua require('utils').convert_selection(require('utils').to_lower)<CR>",
    { desc = "[T]ext [L]ower (visual)" }
  )
  map(
    "x",
    "<leader>ts",
    ":<C-u>lua require('utils').convert_selection(require('utils').to_snake_case)<CR>",
    { desc = "[T]ext [S]nake_case (visual)" }
  )
  map(
    "x",
    "<leader>tp",
    ":<C-u>lua require('utils').convert_selection(require('utils').to_pascal_case)<CR>",
    { desc = "[T]ext [P]ascalCase (visual)" }
  )
  map(
    "x",
    "<leader>tc",
    ":<C-u>lua require('utils').convert_selection(require('utils').to_camel_case)<CR>",
    { desc = "[T]ext [C]amelCase (visual)" }
  )
  map("n", "<leader>cl", function()
    local file = vim.fn.expand("%")
    local line = vim.fn.line(".")
    vim.fn.setreg("+", file .. ":" .. line)
    vim.notify(file .. ":" .. line .. " copied!")
  end, { noremap = true, silent = true })
  -- ============ LINE MOVEMENT ============
  -- Normal mode - move current line up/down
  map("n", "<leader>j", ":m .+1<CR>==", { desc = "Move line down" })
  map("n", "<leader>k", ":m .-2<CR>==", { desc = "Move line up" })

  -- Visual mode - move selected lines up/down
  map("v", "<leader>j", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
  map("v", "<leader>k", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
  -- ============ KULALA (REST CLIENT) ============
  -- HTTP requests and REST API testing
  map("n", "<leader>rs", function()
    require("kulala").run()
  end, { desc = "[R]EST [S]end request" })

  map("n", "<leader>rt", function()
    require("kulala").toggle_view()
  end, { desc = "[R]EST [T]oggle request/response view" })

  map("n", "<leader>rp", function()
    require("kulala").jump_prev()
  end, { desc = "[R]EST [P]revious request" })

  map("n", "<leader>rn", function()
    require("kulala").jump_next()
  end, { desc = "[R]EST [N]ext request" })

  map("n", "<leader>ra", function()
    require("kulala").run_all()
  end, { desc = "[R]EST [A]ll requests" })

  map("n", "<leader>rr", function()
    require("kulala").replay()
  end, { desc = "[R]EST [R]eplay last request" })

  map("n", "<leader>ri", function()
    require("kulala").inspect()
  end, { desc = "[R]EST [I]nspect current request" })

  map("n", "<leader>re", function()
    require("kulala").set_selected_env()
  end, { desc = "[R]EST [E]nvironment set" })

  map("n", "<leader>rc", function()
    require("kulala").copy()
  end, { desc = "[R]EST [C]opy as cURL" })

  map("n", "<leader>rg", function()
    require("kulala").search()
  end, { desc = "[R]EST [G]rep/search requests" })

  map("n", "<leader>rq", function()
    require("kulala").close()
  end, { desc = "[R]EST [Q]uit/close window" })

  map("n", "<leader>rb", function()
    require("kulala").scratchpad()
  end, { desc = "[R]EST scratchpad [B]uffer" })

  -- ============ FLASH ============
  map({ "n", "x", "o" }, "s", function()
    require("flash").jump()
  end, { desc = "Flash: Jump" })

  map({ "n", "x", "o" }, "S", function()
    require("flash").treesitter()
  end, { desc = "Flash: Treesitter jump" })

  -- ============ TROUBLE ============
  map(
    "n",
    "<leader>xx",
    "<cmd>Trouble diagnostics toggle<CR>",
    { desc = "Trouble: Workspace diagnostics" }
  )
  map(
    "n",
    "<leader>xb",
    "<cmd>Trouble diagnostics toggle filter.buf=0<CR>",
    { desc = "Trouble: Buffer diagnostics" }
  )
  map(
    "n",
    "<leader>xs",
    "<cmd>Trouble symbols toggle<CR>",
    { desc = "Trouble: Symbols" }
  )
  map(
    "n",
    "<leader>xl",
    "<cmd>Trouble loclist toggle<CR>",
    { desc = "Trouble: Location list" }
  )
  map(
    "n",
    "<leader>xq",
    "<cmd>Trouble qflist toggle<CR>",
    { desc = "Trouble: Quickfix list" }
  )

  -- ============ NEOGEN ============
  map("n", "<leader>ng", function()
    require("neogen").generate()
  end, { desc = "Neogen: Generate docstring" })
end
return M
