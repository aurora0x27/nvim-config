--------------------------------------------------------------------------------
-- Hint cursor position -- line and column
--------------------------------------------------------------------------------
---@type HeirlineComponent
local CursorPos = {
  provider = function()
    return string.format(' %d:%d ', vim.fn.line '.', vim.fn.col '.')
  end,
  hl = { fg = 'text_fg', bold = true },
  condition = function()
    return vim.o.columns >= 80
  end,
}

return CursorPos
