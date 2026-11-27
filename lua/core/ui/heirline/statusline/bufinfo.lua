--------------------------------------------------------------------------------
-- Display encoding, file format and indent width
--------------------------------------------------------------------------------
local IcoUI = require 'assets.icons'.get('ui')
local IcoMisc = require 'assets.icons'.get('misc')

---@class BufInfo: HeirlineComponent
---@field icon? { indent: string, bar: string }

---@type BufInfo
local BufInfo = {
  static = {
    icon = {
      indent = IcoUI.Tab,
      bar = IcoMisc.Vbar,
    },
  },
  ---@param self BufInfo
  provider = function(self)
    local enc = #vim.bo.fileencoding ~= 0 and (vim.bo.fileencoding .. ' ') or ''
    return enc
      .. vim.bo.fileformat
      .. ' '
      .. self.icon.indent
      .. ' '
      .. vim.bo.tabstop
      .. ' '
  end,
  condition = function()
    return vim.o.columns >= 120
  end,
  hl = { fg = 'text_fg', italic = true },
}

return BufInfo
