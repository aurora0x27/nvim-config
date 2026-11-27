--------------------------------------------------------------------------------
-- Mode identifier -- Hint current mode, shrink to blocks when window is small
--------------------------------------------------------------------------------
local MODE_NAME = require 'core.ui.heirline.common.modes'.MODE_NAME

---@class ViMode: HeirlineComponent
---@field mode? string
---@field mode_hl? table<string, string>
---@field mode_name? table<string, string>

---@type ViMode
local ViMode = {
  ---@param self ViMode
  init = function(self)
    self.mode = vim.fn.mode()
  end,
  static = {
    mode_name = MODE_NAME,
  },
  ---@param self ViMode
  provider = function(self)
    if vim.o.columns < 80 then
      return '  '
    end
    return ' ' .. (self.mode_name[self.mode] or 'UNKNOWN') .. ' '
  end,
  ---@param self ViMode
  hl = function(self)
    return {
      fg = 'black',
      bg = self.mode_hl[self.mode] or 'red',
      bold = true,
    }
  end,
}

return ViMode
