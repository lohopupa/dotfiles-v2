local M = {}

function M.setup()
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

  vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight yanked text",
    group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
    callback = function()
      vim.hl.on_yank()
    end,
  })

  vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    command = "wincmd L",
  })

  vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
    command = "silent! checktime",
  })
end

return M
