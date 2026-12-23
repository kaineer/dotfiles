-- autocmd/yaml.lua

local yamlfold = require("core.yamlfold")

return {
  name = "YamlFold",
  config = function(cmd)
    cmd("FileType", {
      pattern = "yaml",
      callback = function()
        vim.wo.foldenable = true
        vim.wo.foldmethod = "expr"
        vim.wo.foldexpr = yamlfold.foldexpr
        vim.wo.foldlevel = 0
      end,
    })
  end,
}
