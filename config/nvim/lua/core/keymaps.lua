-- ============================================================================
-- Keymaps (single source of truth)
-- ============================================================================

local M = {}

-- All keymaps collected during setup, passed to which-key
local keymaps_list = {}

-- Map key: { mode, lhs, desc } (desc optional for which-key)
local function track(mode, lhs, desc)
  if desc and desc ~= "" then
    table.insert(keymaps_list, { mode = mode, lhs = lhs, desc = desc })
  end
end

--- Create a keymap and register with which-key
--- @param mode string|string[]
--- @param lhs string
--- @param rhs string|fun():string|fun(_:any, _:any):string|fun(_:any, _:any)
--- @param opts? table
function M.map(mode, lhs, rhs, opts)
  opts = opts or {}
  local desc = opts.desc or ""

  vim.keymap.set(mode, lhs, rhs, opts)

  if desc ~= "" then
    track(mode, lhs, desc)
  end
end

--- Get collected keymaps for which-key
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
 -- Completion handled by blink.cmp keymap preset (default)
  -- <C-Space> = trigger completion
  -- <Tab> = accept completion / expand snippet
  -- <S-Tab> = jump snippet backward
  -- <CR> = accept completion when popup visible

  -- ============ BASIC ============
  map("n", "<leader>w", function()
    vim.cmd("write")
  end, { desc = "[W]rite buffer" })

  -- ============ SEARCH ============
  map(
    "n",
    "<leader>sf",
    require("telescope.builtin").find_files,
    { desc = "[S]earch [F]iles" }
  )
  map(
    "n",
    "<leader>sg",
    require("telescope.builtin").live_grep,
    { desc = "[S]earch [G]rep" }
  )
  map(
    "n",
    "<leader>/",
    require("telescope.builtin").current_buffer_fuzzy_find,
    { desc = "[/] Search in file" }
  )
  map(
    "n",
    "<leader>sy",
    require("telescope.builtin").lsp_document_symbols,
    { desc = "[S]earch [Y]mbols" }
  )
  map(
    "n",
    "<leader>sY",
    require("telescope.builtin").lsp_workspace_symbols,
    { desc = "[S]earch workspace [Y]mbols" }
  )
  map(
    "n",
    "<leader>sb",
    require("telescope.builtin").buffers,
    { desc = "[S]earch [B]uffers" }
  )
  map(
    "n",
    "<leader>ss",
    require("telescope.builtin").builtin,
    { desc = "[S]earch [S]elect Telescope" }
  )
  map(
    "n",
    "<leader>sh",
    require("telescope.builtin").help_tags,
    { desc = "[S]earch [H]elp" }
  )
  map(
    "n",
    "<leader>sk",
    require("telescope.builtin").keymaps,
    { desc = "[S]earch [K]eymaps" }
  )
  map(
    "n",
    "<leader>sc",
    require("telescope.builtin").commands,
    { desc = "[S]earch [C]ommands" }
  )
  map(
    "n",
    "<leader>sr",
    require("telescope.builtin").resume,
    { desc = "[S]earch [R]esume" }
  )
  map(
    "n",
    "<leader>s.",
    require("telescope.builtin").oldfiles,
    { desc = "[S]earch Recent Files" }
  )
  map(
    "n",
    "<leader>s/",
    function()
      require("telescope.builtin").live_grep({
        grep_open_files = true,
        prompt_title = "Live Grep in Open Files",
      })
    end,
    { desc = "[S]earch [/] in Open Files" }
  )
  map(
    "n",
    "<leader>sn",
    function()
      require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
    end,
    { desc = "[S]earch [N]eovim files" }
  )
  map(
    "n",
    "<leader><leader>",
    require("telescope.builtin").buffers,
    { desc = "[ ] Find existing buffers" }
  )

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
        vim.keymap.set(
          mode,
          keys,
          func,
          { buffer = event.buf, desc = "LSP: " .. desc }
        )
      end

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
        "[G]oto [T]ype Def"
      )
      lsp_map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

      vim.keymap.set("n", "grn", function()
        return ":IncRename " .. vim.fn.expand("<cword>")
      end, { expr = true, buffer = event.buf, desc = "LSP: [R]e[n]ame" })
      lsp_map("gra", vim.lsp.buf.code_action, "[A]ction", { "n", "x" })

      lsp_map(
        "gO",
        require("telescope.builtin").lsp_document_symbols,
        "Document [S]ymbols"
      )
      lsp_map(
        "gW",
        require("telescope.builtin").lsp_dynamic_workspace_symbols,
        "[W]orkspace symbols"
      )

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
            vim.api.nvim_clear_autocmds({
              group = hl_group,
              buffer = ev.buf,
            })
          end,
        })
      end

      if
        client
        and supports(
          client,
          vim.lsp.protocol.Methods.textDocument_inlayHint,
          event.buf
        )
      then
        lsp_map("<leader>th", function()
          vim.lsp.inlay_hint.enable(
            not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf })
          )
        end, "Toggle [I]nlays")
      end
    end,
  })
  -- ============ DIAGNOSTICS ============
  map(
    "n",
    "<leader>dd",
    vim.diagnostic.open_float,
    { desc = "[D]iagnostic float" }
  )
  map("n", "<leader>dl", function()
    require("telescope.builtin").diagnostics({ bufnr = 0 })
  end, { desc = "[D]iagnostics current buffer" })
  map("n", "<leader>dL", function()
    require("telescope.builtin").diagnostics()
  end, { desc = "[D]iagnostics [L]ist workspace" })
  map("n", "<leader>de", function()
    require("telescope.builtin").diagnostics({
      bufnr = 0,
      severity = vim.diagnostic.severity.ERROR,
    })
  end, { desc = "[D]iagnostics [E]rrors buffer" })
  map("n", "<leader>dE", function()
    require("telescope.builtin").diagnostics({
      severity = vim.diagnostic.severity.ERROR,
    })
  end, { desc = "[D]iagnostics [E]rrors workspace" })
  map("n", "<leader>dw", function()
    require("telescope.builtin").diagnostics({
      severity = vim.diagnostic.severity.WARN,
    })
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
  map("n", "<C-g>g", ":Neogit<CR>", { desc = "Git [G]UI" })
  map("n", "<C-g>r", require("gitsigns").reset_hunk, { desc = "[R]eset hunk" })
  map("n", "<C-g>n", require("gitsigns").next_hunk, { desc = "[N]ext hunk" })
  map("n", "<C-g>p", require("gitsigns").prev_hunk, { desc = "[P]rev hunk" })
  map("n", "<C-g>s", require("gitsigns").stage_hunk, { desc = "[S]tage hunk" })
  map(
    "n",
    "<C-g>u",
    require("gitsigns").undo_stage_hunk,
    { desc = "[U]ndo stage hunk" }
  )
  map(
    "n",
    "<C-g>h",
    require("gitsigns").preview_hunk,
    { desc = "[H]Preview hunk" }
  )
  map("n", "<C-g>b", require("gitsigns").blame_line, { desc = "[B]lame line" })
  map("n", "<C-g>d", ":DiffviewOpen<CR>", { desc = "[D]iff view" })
  map("n", "<C-g>q", ":DiffviewClose<CR>", { desc = "[Q]uit diff view" })

  -- Git conflict resolution
  map("n", "<leader>co", ":Conflict ours<CR>", { desc = "Conflict: [O]urs" })
  map(
    "n",
    "<leader>ct",
    ":Conflict theirs<CR>",
    { desc = "Conflict: [T]heirs" }
  )
  map("n", "<leader>cb", ":Conflict both<CR>", { desc = "Conflict: [B]oth" })
  map("n", "<leader>cd", ":Conflict none<CR>", { desc = "Conflict: [D]iscard" })
  map("n", "<leader>cn", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "W")
  end, { desc = "[N]ext conflict" })
  map("n", "<leader>cp", function()
    vim.fn.search("^<\\{7\\} \\|^=\\{7\\}$\\|^>\\{7\\} ", "bW")
  end, { desc = "[P]rev conflict" })
  map(
    "n",
    "<leader>ca",
    ":Telescope conflict_markers<CR>",
    { desc = "[A]ll markers" }
  )
  map(
    "n",
    "<leader>cf",
    ":Telescope conflict_markers_current<CR>",
    { desc = "Current [F]ile" }
  )
  map(
    "n",
    "<leader>cl",
    ":Telescope conflict_files<CR>",
    { desc = "File [L]ist" }
  )

  -- ============ MULTI-CURSOR ============
  local mc = require("multicursor-nvim")
  map({ "n", "v" }, "mj", function()
    mc.lineAddCursor(1)
  end, { desc = "MC: cursor down" })
  map({ "n", "v" }, "mk", function()
    mc.lineAddCursor(-1)
  end, { desc = "MC: cursor up" })
  map({ "n", "v" }, "mn", function()
    mc.matchAddCursor(1)
  end, { desc = "MC: match next" })
  map({ "n", "v" }, "mN", function()
    mc.matchAddCursor(-1)
  end, { desc = "MC: match prev" })
  map({ "n", "v" }, "ma", function()
    mc.matchAllAddCursors()
  end, { desc = "MC: match all" })
  map({ "n", "v" }, "ms", function()
    mc.skipCursor(1)
  end, { desc = "MC: skip to next" })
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

  -- ============ CASE CONVERSION ============
  local tc = require("textcase")

  -- Current word (normal mode)
  map("n", "gau", function() tc.current_word("to_upper_case") end, { desc = "[ga] [u]pper_case" })
  map("n", "gal", function() tc.current_word("to_lower_case") end, { desc = "[ga] [l]ower_case" })
  map("n", "gas", function() tc.current_word("to_snake_case") end, { desc = "[ga] [s]nake_case" })
  map("n", "gad", function() tc.current_word("to_dot_case") end, { desc = "[ga] [d]ot_case" })
  map("n", "gan", function() tc.current_word("to_constant_case") end, { desc = "[ga] [n]ormal_case" })
  map("n", "ga,", function() tc.current_word("to_comma_case") end, { desc = "[ga] comma_case" })
  map("n", "gaa", function() tc.current_word("to_phrase_case") end, { desc = "[ga] [a] phrase_case" })
  map("n", "gac", function() tc.current_word("to_camel_case") end, { desc = "[ga] [c]amel_case" })
  map("n", "gap", function() tc.current_word("to_pascal_case") end, { desc = "[ga] [p]ascal_case" })
  map("n", "gat", function() tc.current_word("to_title_case") end, { desc = "[ga] [t]itle_case" })
  map("n", "gaf", function() tc.current_word("to_path_case") end, { desc = "[ga] [f]ile_path_case" })

  -- LSP rename
  map("n", "gaU", function() tc.lsp_rename("to_upper_case") end, { desc = "[ga] [U]pper_case rename" })
  map("n", "gaL", function() tc.lsp_rename("to_lower_case") end, { desc = "[ga] [L]ower_case rename" })
  map("n", "gaS", function() tc.lsp_rename("to_snake_case") end, { desc = "[ga] [S]nake_case rename" })
  map("n", "gaN", function() tc.lsp_rename("to_constant_case") end, { desc = "[ga] [N]ormal_case rename" })
  map("n", "ga,", function() tc.lsp_rename("to_comma_case") end, { desc = "[ga] comma_case rename" })
  map("n", "gaA", function() tc.lsp_rename("to_phrase_case") end, { desc = "[ga] [A] phrase_case rename" })
  map("n", "gaC", function() tc.lsp_rename("to_camel_case") end, { desc = "[ga] [C]amel_case rename" })
  map("n", "gaP", function() tc.lsp_rename("to_pascal_case") end, { desc = "[ga] [P]ascal_case rename" })
  map("n", "gaT", function() tc.lsp_rename("to_title_case") end, { desc = "[ga] [T]itle_case rename" })
  map("n", "gaF", function() tc.lsp_rename("to_path_case") end, { desc = "[ga] [F]ile_path_case rename" })

  -- Operator (normal mode, operator-pending)
  map("n", "geu", function() tc.operator("to_upper_case") end, { desc = "[ge] [u]pper_case" })
  map("n", "gel", function() tc.operator("to_lower_case") end, { desc = "[ge] [l]ower_case" })
  map("n", "ges", function() tc.operator("to_snake_case") end, { desc = "[ge] [s]nake_case" })
  map("n", "gen", function() tc.operator("to_constant_case") end, { desc = "[ge] [n]ormal_case" })
  map("n", "ge,", function() tc.operator("to_comma_case") end, { desc = "[ge] comma_case" })
  map("n", "gea", function() tc.operator("to_phrase_case") end, { desc = "[ge] [a] phrase_case" })
  map("n", "gec", function() tc.operator("to_camel_case") end, { desc = "[ge] [c]amel_case" })
  map("n", "gep", function() tc.operator("to_pascal_case") end, { desc = "[ge] [p]ascal_case" })
  map("n", "get", function() tc.operator("to_title_case") end, { desc = "[ge] [t]itle_case" })
  map("n", "gef", function() tc.operator("to_path_case") end, { desc = "[ge] [f]ile_path_case" })

  -- Telescope
  map({ "n", "x" }, "ga.", "<cmd>TextCaseOpenTelescope<CR>", { desc = "[ga] Telescope" })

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
  map(
    "n",
    "<leader>xx",
    "<cmd>Trouble diagnostics toggle<CR>",
    { desc = "Trouble: [X] diagnostics" }
  )
  map(
    "n",
    "<leader>xb",
    "<cmd>Trouble diagnostics toggle filter.buf=0<CR>",
    { desc = "Trouble: [B]uffer diagnostics" }
  )
  map(
    "n",
    "<leader>xs",
    "<cmd>Trouble symbols toggle<CR>",
    { desc = "Trouble: [S]ymbols" }
  )
  map(
    "n",
    "<leader>xl",
    "<cmd>Trouble loclist toggle<CR>",
    { desc = "Trouble: [L]oclist" }
  )
  map(
    "n",
    "<leader>xq",
    "<cmd>Trouble qflist toggle<CR>",
    { desc = "Trouble: [Q]uickfix" }
  )

  -- ============ NEOGEN ============
  map("n", "<leader>ng", function()
    require("neogen").generate()
  end, { desc = "Neogen: [G]enerate docstring" })

  -- ============ AUTOSUGGEST (infill) ============
  map("i", "<C-Tab>", function()
    local ac = require("extra.autosuggest")
    if ac.current_suggestion ~= "" then
      ac.accept()
    else
      vim.api.nvim_feedkeys(
        vim.api.nvim_replace_termcodes("<C-Tab>", true, false, true),
        "n",
        false
      )
    end
  end, { noremap = true, desc = "Accept suggestion" })
  map({ "i", "n" }, "<C-]>", function()
    local ac = require("extra.autosuggest")
    if ac.debug_open then
      ac._open_debug_window()
    else
      ac._manual_trigger()
    end
  end, { noremap = true, desc = "Infill: debug / manual trigger" })

  -- incremental selection treesitter/lsp
  map({ "n", "x", "o" }, "<A-o>", function()
    if vim.treesitter.get_parser(nil, nil, { error = false }) then
      require("vim.treesitter._select").select_parent(vim.v.count1)
    else
      vim.lsp.buf.selection_range(vim.v.count1)
    end
  end, {
    desc = "Select parent treesitter node or outer incremental lsp selections",
  })

  map({ "n", "x", "o" }, "<A-i>", function()
    if vim.treesitter.get_parser(nil, nil, { error = false }) then
      require("vim.treesitter._select").select_child(vim.v.count1)
    else
      vim.lsp.buf.selection_range(-vim.v.count1)
    end
  end, {
    desc = "Select child treesitter node or inner incremental lsp selections",
  })

  -- ============ OPENCODE ============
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

  -- ============ PASS TO WHICH-KEY ============
  local wk = require("which-key")
  wk.add(keymaps_list)
end

return M
