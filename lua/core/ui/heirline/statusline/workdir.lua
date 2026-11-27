--------------------------------------------------------------------------------
-- Display current workspace dir path with a summary string
--------------------------------------------------------------------------------
local tools = require 'utils.fs'
local get_logical_cwd = tools.get_logical_cwd
local shorten_path = tools.shorten_path

local CWD = get_logical_cwd()

---@class WorkDir: HeirlineComponent
---@field cwd? string
---@field icon? string

---@type WorkDir
local WorkDir = {
  static = {
    cwd = vim.fn.fnamemodify(CWD, ':~'),
  },
  ---@param self WorkDir
  init = function(self)
    self.icon = '  ' .. (Profile.allow_workspace_patch and '! ' or ' ')
  end,
  ---@param self WorkDir
  provider = function(self)
    if vim.o.columns < 80 then
      return ' '
    end
    if vim.o.columns < 100 then
      return self.icon
    end
    return self.icon .. shorten_path(self.cwd)
  end,
  hl = function()
    return {
      fg = 'black',
      bold = true,
    }
  end,
}

return WorkDir
