return {
  {
    "3rd/time-tracker.nvim",
    dependencies = {
      "3rd/sqlite.nvim",
    },
    event = "VeryLazy",
    config = function()
      require("time-tracker").setup({
        data_file = vim.fn.stdpath("data") .. "/time-tracker.db",
        tracking_timeout_seconds = 5 * 60,
      })
    end,
  },
  {
    "ptdewey/pendulum-nvim",
    config = function()
      require("pendulum").setup({
        log_file = vim.env.HOME .. "/pendulum-log.csv",
        timeout_len = 180,
        timer_len = 120,
        gen_reports = true,
        top_n = 5,
        hours_n = 10,
        time_format = "12h",
        time_zone = "UTC",
      })
    end,
  },
}
