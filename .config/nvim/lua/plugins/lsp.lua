vim.pack.add({
    { src = "https://github.com/saghen/blink.cmp.git", version = "1.*" },
    { src = "https://github.com/L3MON4D3/LuaSnip.git", version = "2.*" },
    { src = "https://github.com/folke/lazydev.nvim.git" },
    { src = "https://github.com/neovim/nvim-lspconfig.git" },
    { src = "https://github.com/williamboman/mason.nvim.git" },
    { src = "https://github.com/williamboman/mason-lspconfig.nvim.git" },
    { src = "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim.git" },
    { src = "https://github.com/j-hui/fidget.nvim.git" },
    { src = "https://github.com/stevearc/conform.nvim.git" },
    { src = "https://github.com/smjonas/inc-rename.nvim.git" },
})

require("mason").setup()

require("blink.cmp").setup({
    keymap = { preset = "default" },
    appearance = { nerd_font_variant = "mono" },
    completion = {
        documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },
    sources = {
        default = { "lsp", "path", "snippets", "lazydev" },
        providers = {
            lazydev = {
                module = "lazydev.integrations.blink",
                score_offset = 100,
            },
        },
    },
    snippets = { preset = "luasnip" },
    fuzzy = { implementation = "lua" },
    signature = { enabled = true },
})

vim.diagnostic.config({
    severity_sort = true,
    float = { border = "rounded", source = "if_many" },
    underline = { severity = vim.diagnostic.severity.ERROR },
    signs = vim.g.have_nerd_font and {
        text = {
            [vim.diagnostic.severity.ERROR] = "󰅚 ",
            [vim.diagnostic.severity.WARN] = "󰀪 ",
            [vim.diagnostic.severity.INFO] = "󰋽 ",
            [vim.diagnostic.severity.HINT] = "󰌶 ",
        },
    } or {},
    virtual_text = {
        source = "if_many",
        spacing = 2,
        format = function(diagnostic)
            return diagnostic.message
        end,
    },
})

local config = require("config")
local capabilities = require("blink.cmp").get_lsp_capabilities()

local servers = {
    gopls = {
        settings = {
            gopls = {
                analyses = { unusedparams = true },
                staticcheck = true,
                gofumpt = true,
            },
        },
    },
    lua_ls = {
        settings = {
            Lua = {
                completion = { callSnippet = "Replace" },
                diagnostics = { globals = { "vim" } },
                format = {
                    enable = true,
                    defaultConfig = {
                        max_line_length = tostring(config.line_length),
                    },
                },
            },
        },
    },
    omnisharp = {
        cmd = {
            "dotnet",
            vim.fn.stdpath("data")
                .. "/mason/packages/omnisharp/libexec/OmniSharp.dll",
        },
        enable_roslyn_analyzers = true,
        enable_import_completion = true,
        organize_imports_on_format = true,
    },
    yamlls = {
        settings = {
            yaml = {
                schemas = {
                    ["https://raw.githubusercontent.com/docker/cli/master/docs/reference/compose_file/compose.json"] = "docker-compose*.{yml,yaml}",
                },
                validate = true,
            },
        },
    },
}

local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
    "stylua",
})

require("mason-tool-installer").setup({
    ensure_installed = ensure_installed,
})

require("mason-lspconfig").setup({
    handlers = {
        function(server_name)
            local server = servers[server_name] or {}
            server.capabilities = vim.tbl_deep_extend(
                "force",
                {},
                capabilities,
                server.capabilities or {}
            )
            require("lspconfig")[server_name].setup(server)
        end,
    },
})

require("conform").setup({
    formatters_by_ft = {
        lua = { "stylua" },
        go = { "gofumpt", "goimports" },
        python = { "black" },
        json = { "prettier" },
        jsonc = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        html = { "prettier" },
        css = { "prettier" },
        cs = { "csharpier" },
    },
    formatters = {
        stylua = {
            prepend_args = {
                "--indent-type",
                "Spaces",
                "--indent-width",
                "2",
                "--column-width",
                tostring(config.line_length),
            },
        },
        black = {
            command = "black",
            args = {
                "--line-length=" .. tostring(config.line_length),
                "--quiet",
                "-",
            },
            stdin = true,
        },
        ruff = {
            command = "ruff",
            args = {
                "check",
                "--fix",
                "--unsafe-fixes",
                "--stdin-filename",
                "$FILENAME",
                "-",
            },
            stdin = true,
        },
        prettier = {
            prepend_args = {
                "--use-tabs=false",
                "--tab-width=2",
                "--trailing-comma=none",
                "--print-width=" .. tostring(config.line_length),
            },
        },
        csharpier = {
            command = "dotnet-csharpier",
        },
    },
})

require("inc_rename").setup()
