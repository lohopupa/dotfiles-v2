local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local previewers = require("telescope.previewers")
local make_entry = require("telescope.make_entry")

-- Get files with unresolved conflicts from git
local function get_conflict_files()
  local cmd = "git diff --name-only --diff-filter=U"
  local handle = io.popen(cmd)
  if not handle then
    return {}
  end

  local result = handle:read("*a")
  handle:close()

  local files = {}
  for file in result:gmatch("[^\r\n]+") do
    table.insert(files, file)
  end

  return files
end

-- Search for conflict markers in all files
local function search_conflict_markers(opts)
  opts = opts or {}

  -- Pattern matches <<<<<<< HEAD, ======= and >>>>>>> markers
  local pattern = "^(<{7,}|={7,}|>{7,})"

  pickers
    .new(opts, {
      prompt_title = "Conflict Markers (All Files)",
      finder = finders.new_job(function(prompt)
        return vim.tbl_flatten({
          "rg",
          "--vimgrep",
          "--no-heading",
          "--line-number",
          "--column",
          "--smart-case",
          pattern,
        })
      end, opts.entry_maker or make_entry.gen_from_vimgrep(opts)),
      sorter = conf.generic_sorter(opts),
      previewer = conf.grep_previewer(opts),
      attach_mappings = function(prompt_bufnr, map)
        actions.select_default:replace(function()
          actions.close(prompt_bufnr)
          local selection = action_state.get_selected_entry()
          vim.cmd(
            string.format("edit +%d %s", selection.lnum, selection.filename)
          )
        end)
        return true
      end,
    })
    :find()
end

-- Search for conflict markers in current buffer only
local function search_conflict_markers_current(opts)
  opts = opts or {}

  local current_file = vim.api.nvim_buf_get_name(0)
  if current_file == "" then
    vim.notify("No file in current buffer", vim.log.levels.WARN)
    return
  end

  local pattern = "^(<{7,}|={7,}|>{7,})"

  pickers
    .new(opts, {
      prompt_title = "Conflict Markers (Current File)",
      finder = finders.new_job(function(prompt)
        return vim.tbl_flatten({
          "rg",
          "--vimgrep",
          "--no-heading",
          "--line-number",
          "--column",
          "--smart-case",
          pattern,
          current_file,
        })
      end, opts.entry_maker or make_entry.gen_from_vimgrep(opts)),
      sorter = conf.generic_sorter(opts),
      previewer = conf.grep_previewer(opts),
      attach_mappings = function(prompt_bufnr, map)
        actions.select_default:replace(function()
          actions.close(prompt_bufnr)
          local selection = action_state.get_selected_entry()
          vim.cmd("normal! " .. selection.lnum .. "G")
        end)
        return true
      end,
    })
    :find()
end

-- List conflict files picker
local function conflict_files(opts)
  opts = opts or {}

  local files = get_conflict_files()

  if #files == 0 then
    vim.notify("No conflicted files found", vim.log.levels.INFO)
    return
  end

  pickers
    .new(opts, {
      prompt_title = "Conflict Files",
      finder = finders.new_table({
        results = files,
      }),
      sorter = conf.generic_sorter(opts),
      previewer = conf.file_previewer(opts),
      attach_mappings = function(prompt_bufnr, map)
        actions.select_default:replace(function()
          actions.close(prompt_bufnr)
          local selection = action_state.get_selected_entry()
          vim.cmd("edit " .. selection[1])
        end)
        return true
      end,
    })
    :find()
end

return require("telescope").register_extension({
  exports = {
    conflict_files = conflict_files,
    conflict_markers = search_conflict_markers,
    conflict_markers_current = search_conflict_markers_current,
  },
})
