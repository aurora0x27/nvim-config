--------------------------------------------------------------------------------
-- Implement an incline
--------------------------------------------------------------------------------
local summary = require 'utils.strx'.summary
local function is_new_file()
  local filename = vim.fn.expand('%')
  return filename ~= ''
    and vim.bo.buftype == ''
    and vim.fn.filereadable(filename) == 0
end

---@class BufName: HeirlineComponent
---@field mode? string
---@field mode_hl? table<string, string>

---@type BufName
local BufName = {
  ---@param self BufName
  init = function(self)
    self.mode = vim.fn.mode()
  end,
  provider = function()
    local filename = vim.fn.expand '%:t'
    local extension = vim.fn.expand '%:e'
    local present, icons = pcall(require, 'nvim-web-devicons')
    local icon = present and icons.get_icon(filename, extension)
      or (#filename > 0 and '' or '[None]')
    if #icon > 0 then
      icon = icon .. ' '
    end
    filename = summary(filename)
    if #filename > 0 then
      filename = filename .. ' '
    end
    local symbols = {}
    if vim.bo.modified then
      table.insert(symbols, '[+]')
    end
    if require 'utils.detect'.is_bigfile(0) then
      table.insert(symbols, '[BIG]')
    end
    if vim.bo.readonly == true then
      table.insert(symbols, '[RO]')
    end
    if is_new_file() then
      table.insert(symbols, '[New]')
    end
    local prefix = #symbols > 0 and (table.concat(symbols, '') .. ' ') or ''
    if vim.o.columns < 120 then
      return prefix
    end
    return prefix .. icon .. filename
  end,
  ---@param self BufName
  hl = function(self)
    return { fg = self.mode_hl[self.mode] or 'replace', bold = true }
  end,
}

return BufName
