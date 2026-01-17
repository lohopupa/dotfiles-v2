return {
  {
    "huggingface/llm.nvim",
    enabled = false,
    opts = {
      backend = "ollama",
      model = "codellama:7b",
      url = "http://localhost:11434/api/generate",
      tokens_to_clear = { "<|endoftext|>", "\n\n" },
      fim = {
        enabled = true,
        prefix = "<PRE>",
        middle = "<MID>",
        suffix = "<SUF>",
      },
      model_name = "codellama", -- Add this
      request_body = {
        options = {
          temperature = 0.2,
          top_p = 0.95,
          num_predict = 60, -- Limit tokens
        },
      },
      context_window = 2048, -- Reduce this
      enable_suggestions_on_startup = true,
    },
  },
}
