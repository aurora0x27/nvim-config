--------------------------------------------------------------------------------
-- Mode identifier -- Hint current mode, shrink to blocks when window is small
--------------------------------------------------------------------------------
local MODE_NAME = require 'core.ui.heirline.common.modes'.MODE_NAME
local ViMode = {
  init = function(self)
    self.mode = vim.fn.mode()
  end,
  static = {
    mode_name = MODE_NAME,
  },
  provider = function(self)
    if vim.o.columns < 80 then
      return '  '
    end
    return ' ' .. (self.mode_name[self.mode] or 'UNKNOWN') .. ' '
  end,
  hl = function(self)
    return {
      fg = 'black',
      bg = self.mode_hl[self.mode] or 'red',
      bold = true,
    }
  end,
  update = true,
}

return ViMode
