return {
  urls = {
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/nvim-telescope/telescope.nvim",
    "https://github.com/nvim-telescope/telescope-ui-select.nvim",
    "https://github.com/nvim-telescope/telescope-project.nvim",
    "https://github.com/nvim-telescope/telescope-ui-select.nvim",
  },
  setup = function()
    local theme = require("telescope.themes").get_ivy()
    local pkg = require("telescope")
    local utils = require("core.utils")
    local each = utils.each
    local merge = utils.merge
    local map = utils.map
    local filter = utils.filter

    local custom_defaults = {
      file_ignore_patterns = { "node_modules" },
      borderchars = { " ", " " },
      file_sorter = require("telescope.sorters").get_fuzzy_file,
      shorten_path = true,
      color_devicons = true,
    }

    local base_dirs = filter({
      "/git",
      "/devel/kaineer",
      "/devel/itc",
    }, function(dir)
      local path = vim.fn.expand("~") .. dir
      return vim.fn.isdirectory(path) ~= 0
    end)

    local settings = {
      defaults = merge({}, theme, custom_defaults),
      extensions = {
        project = {
          base_dirs = map(base_dirs, function(partial)
            return {
              path = vim.fn.expand("~") .. partial,
              max_depth = 3,
            }
          end),
          theme = "ivy",
        },
        ["ui-select"] = {
          require("telescope.themes").get_dropdown({}),
        },
      },
    }

    pkg.setup(settings)

    -- Upstream leaves eventignore=all when the preview window is already
    -- gone (scheduled set_buf fails), which kills filetype detection.
    require("telescope.utils").win_set_buf_noautocmd = function(win, buf)
      if not vim.api.nvim_win_is_valid(win) then
        return
      end
      local save_ei = vim.o.eventignore
      vim.o.eventignore = "all"
      pcall(vim.api.nvim_win_set_buf, win, buf)
      vim.o.eventignore = save_ei
    end

    each({ "project", "ui-select" }, pkg.load_extension)

    local builtin = require("telescope.builtin")
    local extensions = pkg.extensions

    local wk = require("which-key")

    wk.add({
      { "<leader>of", builtin.find_files, desc = "Open file" },
      { "<leader>od", builtin.diagnostics, desc = "Open diagnostics" },
      { "<leader>ob", builtin.buffers, desc = "Open buffers" },
      { "<leader>oh", builtin.oldfiles, desc = "Open history" },
      { "<leader>om", builtin.marks, desc = "Open marks" },
      { "<leader>op", extensions.project.project, desc = "Select project" },
      { "<leader>oq", builtin.quickfixhistory, desc = "Quickfix history" },
      { "<leader>rg", builtin.live_grep, desc = "RG in files" },
      { "<leader>/", builtin.current_buffer_fuzzy_find, desc = "grep in buffer" },
      { "<leader>ogf", builtin.git_files, desc = "Open git files" },
      { "<leader>ogb", builtin.git_branches, desc = "Open git branches" },
      { "<leader>ogs", builtin.git_stash, desc = "Open git stash" },
      { "<leader>ogg", builtin.git_status, desc = "Open git status" },
      { "<leader>ov", ":Videre<cr>", desc = "Videre" },
    })
  end,
}
