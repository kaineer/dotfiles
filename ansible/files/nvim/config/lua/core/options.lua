-- core/options.lua

local assign = require("core.utils").assign

-- Herdr (and other GUIs) start nvim with a short PATH. Mason LSP wrappers use
-- `#!/usr/bin/env node`, and fnm's node is not on that PATH otherwise.
do
  local fnm_bin = vim.fn.expand("~/.local/share/fnm/aliases/default/bin")
  if vim.fn.isdirectory(fnm_bin) == 1 then
    local path = vim.env.PATH or ""
    if not path:find(fnm_bin, 1, true) then
      vim.env.PATH = fnm_bin .. ":" .. path
    end
  end
end

-- Options
assign(vim.opt, {
	-- Indent
	expandtab = true,
	smarttab = true,
	shiftwidth = 2,
	tabstop = 2,

	-- Search
	hlsearch = false,
	incsearch = true,
	ignorecase = true,
	smartcase = true,

	-- Interface
	splitbelow = true,
	splitright = true,
	number = true, -- sure
	relativenumber = false, -- I am not a fan of relative numbering
	cursorline = true, -- because it is convenient
	wrap = true, -- code should not hide after right edge
	termguicolors = true, -- because nord theme needs rgb colors

	-- clipboard = "unnamedplus", -- system clipboard

	swapfile = false,
	fileencoding = "utf-8",

	hidden = true,

	cmdheight = 0,

  laststatus = 0,
})

vim.opt.clipboard:append("unnamedplus")

vim.opt.fillchars:append({ vert = "┃" })

-- Global options
assign(vim.g, {
	markdown_fenced_languages = {
		"html",
		"python",
		"lua",
		"vim",
		"typescript",
		"javascript",
		"json",
	},
})

vim.o.winborder = vim.g.neopane and "" or "double"

vim.filetype.add {
  extension = { j2 = 'jinja' },
}
