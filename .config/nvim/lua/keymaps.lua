local M = {}

function M.setup()
  local map = vim.keymap.set

  -- Search for visually selected text
  map("v", "//", 'y/\\V<C-R>=escape(@","/\\\\")<CR><CR>', { noremap = true })

  -- ============ BASIC KEYMAPS ============
  map(
    "n",
    "<leader>w",
    ":write<CR>",
    { silent = true, desc = "[W]rite current buffer" }
  )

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
      lsp_map("gra", vim.lsp.buf.code_action, "Code [A]ction", { "n", "x" })

      -- Symbols (buffer-local via LSP attach)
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
  -- <leader>ss removed — duplicate of <leader>/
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

  -- ============ LSP ACTIONS ============
  map("n", "<leader>lh", vim.lsp.buf.hover, { desc = "[L]SP [H]over" })
  map("n", "<leader>la", vim.lsp.buf.code_action, { desc = "[L]SP [A]ction" }) -- fixed desc (was [H]over)
  map("n", "<leader>lf", function()
    require("conform").format({ async = true, lsp_fallback = true })
  end, { desc = "[L]SP [F]ormat file" })
  map("v", "<leader>lf", function()
    require("conform").format({ async = true, lsp_fallback = true })
  end, { desc = "[L]SP [F]ormat selection" })

  -- ============ DIAGNOSTICS ============
  -- <leader>ld removed — consolidated into <leader>dd below
  map(
    "n",
    "<leader>dd",
    vim.diagnostic.open_float,
    { desc = "[D]iagnostic float" }
  )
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
  map("n", "<leader>dw", function()
    telescope.diagnostics({ severity = vim.diagnostic.severity.WARN })
  end, { desc = "[D]iagnostics [W]arnings workspace" })
  map(
    "n",
    "<leader>dp",
    vim.diagnostic.goto_prev,
    { desc = "[D]iagnostic [P]rev" }
  )
  map(
    "n",
    "<leader>dn",
    vim.diagnostic.goto_next,
    { desc = "[D]iagnostic [N]ext" }
  )

  -- ============ NAVIGATION (Jump list) ============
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
  -- Moved from <leader>m* to <leader>h* to free <leader>m* for multicursor
  local harpoon = require("harpoon")
  map("n", "<leader>ha", function()
    harpoon:list():add()
  end, { desc = "[H]arpoon [A]dd bookmark" })
  map("n", "<leader>hl", function()
    harpoon.ui:toggle_quick_menu(harpoon:list())
  end, { desc = "[H]arpoon [L]ist bookmarks" })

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
  map("n", "<leader>q", ":bd<CR>", { silent = true, desc = "[B]uffer [Q]uit" })
  map(
    "n",
    "<leader>Q",
    ":bd!<CR>",
    { silent = true, desc = "[B]uffer [Q]uit (force)" }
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
    { silent = true, desc = "Next buffer" }
  )
  map(
    "n",
    "<S-Tab>",
    ":BufferLineCyclePrev<CR>",
    { silent = true, desc = "Previous buffer" }
  )

  -- ============ FILE EXPLORER ============
  map(
    "n",
    "<leader>.",
    ":Oil<CR>",
    { silent = true, desc = "[.] File explorer" }
  )

  -- ============ SEARCH CENTERING ============
  map("n", "n", "nzz", { desc = "Next search (centered)" })
  map("n", "N", "Nzz", { desc = "Previous search (centered)" })
  map("n", "*", "*zz", { desc = "Search word (centered)" })
  map("n", "#", "#zz", { desc = "Search word back (centered)" })
  map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down (centered)" })
  map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up (centered)" })

  -- ============ GIT (<C-g> prefix) ============
  -- NOTE: <C-g> natively shows file info — that's shadowed here intentionally.
  local gitsigns = require("gitsigns")
  map(
    "n",
    "<C-g>g",
    ":LazyGit<CR>",
    { silent = true, desc = "Git GUI (LazyGit)" }
  )
  map("n", "<C-g>r", gitsigns.reset_hunk, { desc = "Git [R]eset hunk" })
  map("n", "<C-g>n", gitsigns.next_hunk, { desc = "Git [N]ext hunk" })
  map("n", "<C-g>p", gitsigns.prev_hunk, { desc = "Git [P]rev hunk" })
  map("n", "<C-g>s", gitsigns.stage_hunk, { desc = "Git [S]tage hunk" })
  map(
    "n",
    "<C-g>u",
    gitsigns.undo_stage_hunk,
    { desc = "Git [U]ndo stage hunk" }
  )
  map("n", "<C-g>h", gitsigns.preview_hunk, { desc = "Git preview [H]unk" }) -- was gP, distinct from gp now
  map("n", "<C-g>b", gitsigns.blame_line, { desc = "Git [B]lame line" })
  map(
    "n",
    "<C-g>d",
    ":DiffviewOpen<CR>",
    { silent = true, desc = "Git [D]iff view" }
  )
  map(
    "n",
    "<C-g>q",
    ":DiffviewClose<CR>",
    { silent = true, desc = "Git [Q]uit diff view" }
  )

  -- Git Conflict Resolution (all consolidated under <C-g>c*)
  -- <leader>sc and <leader>gcl were duplicates — both now live here
  -- ============ GIT CONFLICT RESOLUTION ============
  map(
    "n",
    "<leader>co",
    ":Conflict ours<CR>",
    { silent = true, desc = "Conflict: [O]urs" }
  )
  map(
    "n",
    "<leader>ct",
    ":Conflict theirs<CR>",
    { silent = true, desc = "Conflict: [T]heirs" }
  )
  map(
    "n",
    "<leader>cb",
    ":Conflict both<CR>",
    { silent = true, desc = "Conflict: [B]oth" }
  )
  map(
    "n",
    "<leader>cd",
    ":Conflict none<CR>",
    { silent = true, desc = "Conflict: [D]iscard" }
  )
  map("n", "<leader>cn", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "W")
  end, { desc = "Conflict: [N]ext" })
  map("n", "<leader>cp", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "bW")
  end, { desc = "Conflict: [P]revious" })
  map(
    "n",
    "<leader>ca",
    ":Telescope conflict_markers<CR>",
    { silent = true, desc = "Conflict: [A]ll markers" }
  )
  map(
    "n",
    "<leader>cf",
    ":Telescope conflict_markers_current<CR>",
    { silent = true, desc = "Conflict: Current [F]ile" }
  )
  map(
    "n",
    "<leader>cl",
    ":Telescope conflict_files<CR>",
    { silent = true, desc = "Conflict: File [L]ist" }
  )

  -- ============ MULTI-CURSOR ============
  -- Moved from bare `m*` (was shadowing vim marks!) to <leader>m*
  -- mM renamed to mN for consistency with mn
  local mc = require("multicursor-nvim")

  map({ "n", "v" }, "mj", function()
    mc.lineAddCursor(1)
  end, { desc = "MC: Add cursor down" })
  map({ "n", "v" }, "mk", function()
    mc.lineAddCursor(-1)
  end, { desc = "MC: Add cursor up" })
  map({ "n", "v" }, "mn", function()
    mc.matchAddCursor(1)
  end, { desc = "MC: Match next occurrence" })
  map({ "n", "v" }, "mN", function()
    mc.matchAddCursor(-1)
  end, { desc = "MC: Match prev occurrence" })
  map({ "n", "v" }, "ma", function()
    mc.matchAllAddCursors()
  end, { desc = "MC: Match all occurrences" })
  map({ "n", "v" }, "ms", function()
    mc.skipCursor(1)
  end, { desc = "MC: Skip to next match" })
  map(
    "v",
    "mi",
    mc.insertVisual,
    { desc = "MC: Insert at start of each line" }
  )
  map(
    "v",
    "mA",
    mc.appendVisual,
    { desc = "MC: Append at end of each line" }
  )

  -- Single <Esc> handler — multicursor-aware, handles nohlsearch in else branch
  -- (replaces the earlier standalone nohlsearch map)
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

  -- Visual mode (now using function callbacks instead of string commands)
  map("x", "<leader>tu", function()
    cc.convert_selection(cc.to_upper)
  end, { desc = "[T]ext [U]PPER (visual)" })
  map("x", "<leader>tl", function()
    cc.convert_selection(cc.to_lower)
  end, { desc = "[T]ext [L]ower (visual)" })
  map("x", "<leader>ts", function()
    cc.convert_selection(cc.to_snake_case)
  end, { desc = "[T]ext [S]nake_case (visual)" })
  map("x", "<leader>tp", function()
    cc.convert_selection(cc.to_pascal_case)
  end, { desc = "[T]ext [P]ascalCase (visual)" })
  map("x", "<leader>tc", function()
    cc.convert_selection(cc.to_camel_case)
  end, { desc = "[T]ext [C]amelCase (visual)" })

  -- ============ COPY LOCATION ============
  map("n", "<leader>yl", function()
    local file = vim.fn.expand("%")
    local line = vim.fn.line(".")
    vim.fn.setreg("+", file .. ":" .. line)
    vim.notify(file .. ":" .. line .. " copied!")
  end, { noremap = true, silent = true, desc = "[C]opy file [L]ocation" })

  -- ============ UNDO TREE ============
  map("n", "<leader>u", function()
    require("undotree").toggle()
  end, { desc = "[U]ndo tree toggle" })

  -- ============ OIL FILE BROWSER ============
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
        vim.fn.system({ "chmod", "+x", filepath })
        if vim.v.shell_error == 0 then
          vim.notify("Made executable: " .. entry.name, vim.log.levels.INFO)
          vim.cmd("edit")
        else
          vim.notify("Failed to chmod", vim.log.levels.ERROR)
        end
      end, { buffer = true, desc = "Oil: Make file executable" })
    end,
  })

  -- ============ LINE MOVEMENT ============
  map(
    "n",
    "<leader>j",
    ":m .+1<CR>==",
    { silent = true, desc = "Move line down" }
  )
  map(
    "n",
    "<leader>k",
    ":m .-2<CR>==",
    { silent = true, desc = "Move line up" }
  )
  map(
    "v",
    "<leader>j",
    ":m '>+1<CR>gv=gv",
    { silent = true, desc = "Move selection down" }
  )
  map(
    "v",
    "<leader>k",
    ":m '<-2<CR>gv=gv",
    { silent = true, desc = "Move selection up" }
  )

  -- ============ KULALA (REST CLIENT) ============
  map("n", "<leader>rs", function()
    require("kulala").run()
  end, { desc = "[R]EST [S]end request" })
  map("n", "<leader>rt", function()
    require("kulala").toggle_view()
  end, { desc = "[R]EST [T]oggle view" })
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
  end, { desc = "[R]EST [R]eplay last" })
  map("n", "<leader>ri", function()
    require("kulala").inspect()
  end, { desc = "[R]EST [I]nspect request" })
  map("n", "<leader>re", function()
    require("kulala").set_selected_env()
  end, { desc = "[R]EST [E]nvironment set" })
  map("n", "<leader>rc", function()
    require("kulala").copy()
  end, { desc = "[R]EST [C]opy as cURL" })
  map("n", "<leader>rg", function()
    require("kulala").search()
  end, { desc = "[R]EST [G]rep requests" })
  map("n", "<leader>rq", function()
    require("kulala").close()
  end, { desc = "[R]EST [Q]uit window" })
  map("n", "<leader>rb", function()
    require("kulala").scratchpad()
  end, { desc = "[R]EST scratch[B]ad" })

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

  -- ============ OPENCODE (AI Agent) ============
  local oc = require("opencode.api")
  map("n", "<leader>og", function()
    oc.toggle()
  end, { desc = "[O]pencode toggle" })
  map("n", "<leader>oi", function()
    oc.open_input()
  end, { desc = "[O]pencode [I]nput window" })
  map("n", "<leader>oI", function()
    oc.open_input_new_session()
  end, { desc = "[O]pencode new session input" })
  map("n", "<leader>oo", function()
    oc.open_output()
  end, { desc = "[O]pencode [O]utput window" })
  map("n", "<leader>ot", function()
    oc.toggle_focus()
  end, { desc = "[O]pencode toggle focus" })
  map("n", "<leader>oT", function()
    oc.timeline()
  end, { desc = "[O]pencode [T]imeline" })
  map("n", "<leader>oq", function()
    oc.close()
  end, { desc = "[O]pencode [Q]uit/close UI" })
  map("n", "<leader>os", function()
    oc.select_session()
  end, { desc = "[O]pencode select session" })
  map("n", "<leader>oR", function()
    vim.cmd("Opencode session rename")
  end, { desc = "[O]pencode rename session" })
  map("n", "<leader>op", function()
    oc.configure_provider()
  end, { desc = "[O]pencode configure provider" })
  map("n", "<leader>oV", function()
    oc.configure_variant()
  end, { desc = "[O]pencode configure variant" })
  map({ "v", "n" }, "<leader>oy", function(opts)
    oc.add_visual_selection(opts or {})
  end, { desc = "[O]pencode add selection" })
  map({ "v", "n" }, "<leader>oY", function(opts)
    oc.add_visual_selection_inline(opts or {})
  end, { desc = "[O]pencode inline selection" })
  map("n", "<leader>oz", function()
    oc.toggle_zoom()
  end, { desc = "[O]pencode toggle zoom" })
  map("n", "<leader>ov", function()
    oc.paste_image()
  end, { desc = "[O]pencode paste image" })
  map("n", "<leader>od", function()
    oc.diff_open()
  end, { desc = "[O]pencode diff open" })
  map("n", "<leader>o]", function()
    oc.diff_next()
  end, { desc = "[O]pencode diff next" })
  map("n", "<leader>o[", function()
    oc.diff_prev()
  end, { desc = "[O]pencode diff prev" })
  map("n", "<leader>oc", function()
    oc.diff_close()
  end, { desc = "[O]pencode diff close" })
  map("n", "<leader>ora", function()
    oc.diff_revert_all_last_prompt()
  end, { desc = "[O]pencode revert all (prompt)" })
  map("n", "<leader>ort", function()
    oc.diff_revert_this_last_prompt()
  end, { desc = "[O]pencode revert this (prompt)" })
  map("n", "<leader>orA", function()
    oc.diff_revert_all_session()
  end, { desc = "[O]pencode revert all (session)" })
  map("n", "<leader>orT", function()
    oc.diff_revert_this_session()
  end, { desc = "[O]pencode revert this (session)" })
  map("n", "<leader>ox", function()
    oc.swap_position()
  end, { desc = "[O]pencode swap position" })
  map("n", "<leader>ott", function()
    oc.toggle_tool_output()
  end, { desc = "[O]pencode toggle tool output" })
  map("n", "<leader>otr", function()
    oc.toggle_reasoning_output()
  end, { desc = "[O]pencode toggle reasoning output" })
  map({ "n", "x" }, "<leader>o/", function()
    oc.quick_chat()
  end, { desc = "[O]pencode quick chat" })
end

return M
