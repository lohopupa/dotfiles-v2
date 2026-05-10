-- ============================================================================
-- Keymaps (single source of truth - action + description together)
-- ============================================================================

local M = {}

function M.setup()
    local map = vim.keymap.set

    map("i", "<CR>", function()
        return vim.fn.pumvisible() == 1 and "<C-y>" or "<CR>"
    end, { expr = true, silent = true })

    -- Manually trigger completion
    map("i", "<C-Space>", function()
        vim.lsp.completion.get()
    end, { desc = "Trigger LSP completion" })

    -- ── Snippet navigation (built-in vim.snippet) ─────────────────
    map({ "i", "s" }, "<Tab>", function()
        if vim.snippet.active({ direction = 1 }) then
            return "<Cmd>lua vim.snippet.jump(1)<CR>"
        end
        return "<Tab>"
    end, { expr = true })

    map({ "i", "s" }, "<S-Tab>", function()
        if vim.snippet.active({ direction = -1 }) then
            return "<Cmd>lua vim.snippet.jump(-1)<CR>"
        end
        return "<S-Tab>"
    end, { expr = true })
    -- ============ BASIC ============
    map("n", "<leader>w", function()
        vim.cmd("write")
    end, { desc = "[W]rite buffer" })
    map("n", "<leader>e", function()
        local line = vim.fn.getline(".")
        local output = vim.fn.systemlist(line)
        vim.fn.append(vim.fn.line("."), output)
    end, { desc = "[E]xecute line" })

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

    -- ============ LSP ============
    map("n", "<leader>lh", vim.lsp.buf.hover, { desc = "[L]SP [H]over" })
    map("n", "<leader>la", vim.lsp.buf.code_action, { desc = "[L]SP [A]ction" })
    map("n", "<leader>lf", function()
        require("conform").format({ async = true, lsp_fallback = true })
    end, { desc = "[L]SP [F]ormat" })
    map("v", "<leader>lf", function()
        require("conform").format({ async = true, lsp_fallback = true })
    end, { desc = "[L]SP [F]ormat selection" })

    -- ============ DIAGNOSTICS ============
    map(
        "n",
        "<leader>dd",
        vim.diagnostic.open_float,
        { desc = "[D]iagnostic float" }
    )
    map("n", "<leader>dl", function()
        require("telescope").extensions.diagnostics.diagnostics({ bufnr = 0 })
    end, { desc = "[D]iagnostics current buffer" })
    map("n", "<leader>dL", function()
        require("telescope").extensions.diagnostics()
    end, { desc = "[D]iagnostics [L]ist workspace" })
    map("n", "<leader>de", function()
        require("telescope").extensions.diagnostics.diagnostics({
            bufnr = 0,
            severity = vim.diagnostic.severity.ERROR,
        })
    end, { desc = "[D]iagnostics [E]rrors buffer" })
    map("n", "<leader>dE", function()
        require("telescope").extensions.diagnostics.diagnostics({
            severity = vim.diagnostic.severity.ERROR,
        })
    end, { desc = "[D]iagnostics [E]rrors workspace" })
    map("n", "<leader>dw", function()
        require("telescope").extensions.diagnostics.diagnostics({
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

    -- ============ SELECTION (treesitter) ============
    map("n", "<leader>v", function()
        require("nvim-treesitter.incremental_selection").init_selection()
    end, { desc = "[V]isual selection start" })
    map("v", "<leader>v", function()
        require("nvim-treesitter.incremental_selection").node_incremental()
    end, { desc = "[V]isual selection expand" })
    map("v", "<leader>V", function()
        require("nvim-treesitter.incremental_selection").node_decremental()
    end, { desc = "[V]isual selection shrink" })

    -- ============ HARPOON ============
    map("n", "<leader>ha", function()
        require("harpoon"):list():add()
    end, { desc = "[H]arpoon [A]dd bookmark" })
    map("n", "<leader>hl", function()
        require("harpoon").ui:toggle_quick_menu(require("harpoon").list())
    end, { desc = "[H]arpoon [L]ist bookmarks" })

    -- ============ BUFFERS ============
    map(
        "n",
        "<leader>bn",
        ":BufferLineCycleNext<CR>",
        { desc = "[B]uffer [N]ext" }
    )
    map(
        "n",
        "<leader>bp",
        ":BufferLineCyclePrev<CR>",
        { desc = "[B]uffer [P]rev" }
    )
    map("n", "<leader>q", ":bd<CR>", { desc = "[B]uffer [Q]uit" })
    map("n", "<leader>p", '"_dP', { desc = "Better paste" })
    map("n", "<leader>Q", ":bd!<CR>", { desc = "[B]uffer [Q]uit (force)" })
    map("n", "<leader>be", ":enew<CR>", { desc = "[B]uffer [N]ew empty" })
    map("n", "<Tab>", ":BufferLineCycleNext<CR>", { desc = "Next buffer" })
    map("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", { desc = "Prev buffer" })

    -- ============ FILE EXPLORER ============
    map("n", "<leader>.", ":Oil<CR>", { desc = "[.] Explorer" })

    -- ============ GIT ============
    map("n", "<leader>gg", ":LazyGit<CR>", { desc = "Git [G]UI" })
    map("n", "<C-g>g", ":LazyGit<CR>", { desc = "Git [G]UI" })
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

    -- Single <Esc> handler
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
    local cc = require("extra.case_convert")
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
    map("v", "<leader>tu", function()
        cc.convert_selection(cc.to_upper)
    end, { desc = "[T]ext [U]PPER (visual)" })
    map("v", "<leader>tl", function()
        cc.convert_selection(cc.to_lower)
    end, { desc = "[T]ext [L]ower (visual)" })
    map("v", "<leader>ts", function()
        cc.convert_selection(cc.to_snake_case)
    end, { desc = "[T]ext [S]nake_case (visual)" })
    map("v", "<leader>tp", function()
        cc.convert_selection(cc.to_pascal_case)
    end, { desc = "[T]ext [P]ascalCase (visual)" })
    map("v", "<leader>tc", function()
        cc.convert_selection(cc.to_camel_case)
    end, { desc = "[T]ext [C]amelCase (visual)" })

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

    -- ============ KULALA (REST) ============
    local kulala = require("kulala")
    map("n", "<leader>rs", function()
        kulala.run()
    end, { desc = "[R]EST [S]end" })
    map("n", "<leader>rt", function()
        kulala.toggle_view()
    end, { desc = "[R]EST [T]oggle view" })
    map("n", "<leader>rp", function()
        kulala.jump_prev()
    end, { desc = "[R]EST [P]rev" })
    map("n", "<leader>rn", function()
        kulala.jump_next()
    end, { desc = "[R]EST [N]ext" })
    map("n", "<leader>ra", function()
        kulala.run_all()
    end, { desc = "[R]EST [A]ll" })
    map("n", "<leader>rr", function()
        kulala.replay()
    end, { desc = "[R]EST [R]eplay" })
    map("n", "<leader>ri", function()
        kulala.inspect()
    end, { desc = "[R]EST [I]nspect" })
    map("n", "<leader>re", function()
        kulala.set_selected_env()
    end, { desc = "[R]EST [E]nvironment" })
    map("n", "<leader>rc", function()
        kulala.copy()
    end, { desc = "[R]EST [C]opy cURL" })
    map("n", "<leader>rg", function()
        kulala.search()
    end, { desc = "[R]EST [G]rep" })
    map("n", "<leader>rq", function()
        kulala.close()
    end, { desc = "[R]EST [Q]uit" })
    map("n", "<leader>rb", function()
        kulala.scratchpad()
    end, { desc = "[R]EST scratch[B]ad" })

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

    -- ============ OIL FILE EXPLORER ============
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
                    vim.notify("Not in directory", vim.log.levels.WARN)
                    return
                end
                local filepath = dir .. entry.name
                vim.fn.system({ "chmod", "+x", filepath })
                if vim.v.shell_error == 0 then
                    vim.notify("Made executable: " .. entry.name,
                        vim.log.levels.INFO)
                    vim.cmd("edit")
                else
                    vim.notify("chmod failed", vim.log.levels.ERROR)
                end
            end, { buffer = true, desc = "Make executable" })
        end,
    })

    -- ============ SEARCH CENTERING (already mapped above) ============
    -- n, N, *, #, <C-d>, <C-u> centered above

    -- ============ V SEARCH ============
    map(
        "v",
        "//",
        'y/\\V<C-R>=escape(@","/\\\\")<CR><CR>',
        { noremap = true, desc = "Visual: search selection" }
    )

    -- ============ AUTOSUGGEST (infill) ============
    map("i", "<Tab>", function()
        local ac = require("extra.autosuggest")
        if ac.current_suggestion ~= "" then
            ac.accept()
        else
            vim.api.nvim_feedkeys(
                vim.api.nvim_replace_termcodes("<Tab>", true, false, true),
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
    vim.keymap.set(
        { "n", "x", "o" },
        "<A-o>",
        function()
            if vim.treesitter.get_parser(nil, nil, { error = false }) then
                require("vim.treesitter._select").select_parent(vim.v.count1)
            else
                vim.lsp.buf.selection_range(vim.v.count1)
            end
        end,
        {
            desc =
            "Select parent treesitter node or outer incremental lsp selections",
        }
    )

    vim.keymap.set(
        { "n", "x", "o" },
        "<A-i>",
        function()
            if vim.treesitter.get_parser(nil, nil, { error = false }) then
                require("vim.treesitter._select").select_child(vim.v.count1)
            else
                vim.lsp.buf.selection_range(-vim.v.count1)
            end
        end,
        { desc =
        "Select child treesitter node or inner incremental lsp selections" }
    )

    -- ============ LSP KEYMAPS (buffer-local) ============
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
                    vim.api.nvim_create_augroup("lsp-highlight",
                        { clear = false })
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
                    group = vim.api.nvim_create_augroup("lsp-detach",
                        { clear = true }),
                    callback = function(ev)
                        vim.lsp.buf.clear_references()
                        vim.api.nvim_clear_autocmds({ group = hl_group, buffer =
                        ev.buf })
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
end

-- ============ WHICH-KEY MENU ============
function M.which_key()
    local wk = require("which-key")
    wk.add({
        { "<leader>g",   group = "Git" },
        { "<leader>s",   group = "Search" },
        { "<leader>l",   group = "LSP" },
        { "<leader>p",   group = "Better paste" },
        { "<leader>m",   group = "Marks/Bookmarks" },
        { "<leader>b",   group = "Buffers" },
        { "<leader>t",   group = "Transform" },
        { "<leader>u",   group = "Undo" },
        { "<leader>.",   desc = "Explorer" },
        { "<leader>/",   desc = "Search in file" },
        { "<leader>e",   desc = "Execute line" },
        { "<leader>v",   desc = "Selection" },
        { "<leader>V",   desc = "Shrink selection" },
        { "<leader>x",   group = "Trouble" },
        { "<leader>lh",  desc = "Hover" },
        { "<leader>ld",  desc = "Line diagnostics" },
        { "<leader>lf",  desc = "Format" },
        { "<leader>sf",  desc = "Search files" },
        { "<leader>sg",  desc = "Grep" },
        { "<leader>sy",  desc = "Symbols" },
        { "<leader>sY",  desc = "Workspace symbols" },
        { "<leader>sb",  desc = "Buffers" },
        { "<leader>gg",  desc = "LazyGit" },
        { "<leader>gn",  desc = "Next hunk" },
        { "<leader>gp",  desc = "Prev hunk" },
        { "<leader>gs",  desc = "Stage hunk" },
        { "<leader>gu",  desc = "Undo stage" },
        { "<leader>gP",  desc = "Preview hunk" },
        { "<leader>gB",  desc = "Blame" },
        { "<leader>gD",  desc = "Diff view" },
        { "<leader>gb",  desc = "Go back" },
        { "<leader>gf",  desc = "Go forward" },
        { "<leader>gc",  group = "Conflicts" },
        { "<leader>gco", desc = "Accept ours" },
        { "<leader>gct", desc = "Accept theirs" },
        { "<leader>gcb", desc = "Accept both" },
        { "<leader>gcn", desc = "Discard" },
        { "<leader>gcj", desc = "Next conflict" },
        { "<leader>gck", desc = "Prev conflict" },
        { "]x",          desc = "Next conflict" },
        { "[x",          desc = "Prev conflict" },
        { "<leader>ha",  desc = "Add bookmark" },
        { "<leader>hl",  desc = "List bookmarks" },
        { "<leader>bn",  desc = "Next buffer" },
        { "<leader>bp",  desc = "Prev buffer" },
        { "<leader>bb",  desc = "Close buffer" },
        { "<leader>bB",  desc = "Close (force)" },
        { "<leader>be",  desc = "New buffer" },
        { "<leader>th",  desc = "Toggle inlay" },
        { "<leader>tu",  desc = "To UPPER" },
        { "<leader>tl",  desc = "To lower" },
        { "<leader>ts",  desc = "To snake_case" },
        { "<leader>tp",  desc = "To PascalCase" },
        { "<leader>tc",  desc = "To camelCase" },
        { "mm",          desc = "Match next" },
        { "mj",          desc = "Cursor down" },
        { "mk",          desc = "Cursor up" },
        { "ma",          desc = "Match all" },
        { "grd",         desc = "Goto definition" },
        { "grr",         desc = "Goto references" },
        { "gri",         desc = "Goto implementation" },
        { "grt",         desc = "Goto type def" },
        { "grD",         desc = "Goto declaration" },
        { "grn",         desc = "Rename" },
        { "gra",         desc = "Code action" },
        { "gO",          desc = "Document symbols" },
        { "gW",          desc = "Workspace symbols" },
        { "<leader>o",   group = "Opencode" },
        { "<leader>og",  desc = "Toggle opencode" },
        { "<leader>oi",  desc = "Opencode input" },
        { "<leader>oI",  desc = "Opencode new session" },
        { "<leader>oo",  desc = "Opencode output" },
        { "<leader>ot",  desc = "Toggle focus" },
        { "<leader>oT",  desc = "Timeline" },
        { "<leader>oq",  desc = "Close UI" },
        { "<leader>os",  desc = "Select session" },
        { "<leader>oR",  desc = "Rename session" },
        { "<leader>op",  desc = "Configure provider" },
        { "<leader>oV",  desc = "Configure variant" },
        { "<leader>oy",  desc = "Add selection" },
        { "<leader>oY",  desc = "Inline selection" },
        { "<leader>oz",  desc = "Toggle zoom" },
        { "<leader>ov",  desc = "Paste image" },
        { "<leader>od",  desc = "Diff open" },
        { "<leader>o]",  desc = "Diff next" },
        { "<leader>o[",  desc = "Diff prev" },
        { "<leader>oc",  desc = "Diff close" },
        { "<leader>ora", desc = "Revert all (prompt)" },
        { "<leader>ort", desc = "Revert this (prompt)" },
        { "<leader>orA", desc = "Revert all (session)" },
        { "<leader>orT", desc = "Revert this (session)" },
        { "<leader>ox",  desc = "Swap position" },
        { "<leader>ott", desc = "Toggle tool output" },
        { "<leader>otr", desc = "Toggle reasoning output" },
        { "<leader>o/",  desc = "Quick chat" },
        { "<Tab>",       desc = "Next buffer" },
        { "<S-Tab>",     desc = "Prev buffer" },
        { "n",           desc = "Next search (centered)" },
        { "N",           desc = "Prev search (centered)" },
        { "*",           desc = "Search word (centered)" },
        { "#",           desc = "Search word back (centered)" },
    })
end

return M
