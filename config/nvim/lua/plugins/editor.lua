vim.pack.add({
    { src = "https://github.com/jake-stewart/multicursor.nvim.git", branch = "1.0" },
    { src = "https://github.com/yochem/jq-playground.nvim.git" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter.git", branch = "main" },
    { src = "https://github.com/ThePrimeagen/harpoon.git", branch = "harpoon2", name = "harpoon" },
    { src = "https://github.com/echasnovski/mini.nvim.git" },
    { src = "https://github.com/folke/trouble.nvim.git" },
    { src = "https://github.com/danymat/neogen.git" },
    { src = "https://github.com/folke/flash.nvim" },
})

require("multicursor-nvim").setup()

require("nvim-treesitter").setup({
    ensure_installed = { "python", "go", "javascript" },
    highlight = { enable = true },
})

-- require("harpoon"):setup()

require("mini.trailspace").setup()
require("mini.align").setup({
    mappings = {
        start = "<leader>a",
        start_with_preview = "<leader>A",
    },
})
require("mini.ai").setup({
    n_lines = 500,
    mappings = {
        around_next = 'aa',
        inside_next = 'ii',
    }
})
require("mini.surround").setup()
local statusline = require("mini.statusline")
statusline.setup({ use_icons = vim.g.have_nerd_font })

statusline.active = function()
    local macro = (function()
        local reg = vim.fn.reg_recording()
        return reg ~= "" and ("  @" .. reg) or ""
    end)()

    local venv = (function()
        local v = vim.env.VIRTUAL_ENV
        return v and (" " .. vim.fn.fnamemodify(v, ":h:t")) or ""
    end)()

    local diagnostics = (function()
        local e =
            #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
        local w =
            #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.WARN })
        local out = ""
        if e > 0 then
            out = out .. " " .. e .. " "
        end
        if w > 0 then
            out = out .. " " .. w .. " "
        end
        return out
    end)()

    local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
    local git = MiniStatusline.section_git({ trunc_width = 75 })
    local filename = MiniStatusline.section_filename({ trunc_width = 140 })
    local fileinfo = MiniStatusline.section_fileinfo({ trunc_width = 120 })

    return MiniStatusline.combine_groups({
        { hl = mode_hl, strings = { mode, macro } },
        { hl = "MiniStatuslineDevinfo", strings = { git } },
        "%<",
        { hl = "MiniStatuslineFilename", strings = { filename } },
        "%=",
        {
            hl = "MiniStatuslineDevinfo",
            strings = { diagnostics, wordcount, venv },
        },
        { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },
        { hl = mode_hl, strings = { "%2l:%-2v" } },
    })
end

require("trouble").setup({
    position = "right",
    width = 50,
})

require("neogen").setup({
    snippet_engine = "luasnip",
})
