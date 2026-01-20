return {
  "nvim-telescope/telescope.nvim",
  dependencies = { "nvim-lua/plenary.nvim", "nvim-tree/nvim-web-devicons" },
  config = function()
    require("telescope").setup({
      defaults = {
        file_ignore_patterns = {
          "node_modules",
          "^.git/",
          "^[.]venv/",
          "^venv/",
          "__pycache__",
          "%.pyc$",
          "^target/", -- Rust
          "^build/", -- General build output
          "^dist/", -- Distribution files
          "%.o$", -- C/C++ object files
          "%.class$", -- Java class files
          "^.next/", -- Next.js
          "^.nuxt/", -- Nuxt.js
          "%.min%.js$", -- Minified JS
        },
      },
      pickers = {
        find_files = {
          hidden = true,
        },
        buffers = {
          hidden = true,
        },
      },
    })
    require("telescope").load_extension("conflict_files")
  end,
}
