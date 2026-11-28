--------------------------------------------------------------------------------
-- Display tabs and buffers
--------------------------------------------------------------------------------
local UIIcons = require 'assets.icons'.get('ui', true)
local Icons = {
  TruncLeft = UIIcons.Left,
  TruncRight = UIIcons.Right,
}
local Utils = require 'heirline.utils'
local BufferBlock = require 'core.ui.heirline.tabline.bufblk'
local TabBlock = require 'core.ui.heirline.tabline.tabblk'

local AUG =
  vim.api.nvim_create_augroup('HeirlineBufferTabline', { clear = true })

-- initialize the buflist cache
---@type integer[]
local BuflistCache = {}
---@type boolean
local Dirty = true

local function ensure_cache()
  if Dirty then
    BuflistCache = vim.tbl_filter(function(b)
      ---@cast b integer
      return vim.bo[b].buflisted == true
    end, vim.api.nvim_list_bufs())
    Dirty = false
  end
  return BuflistCache
end

local function expire()
  Dirty = true
end

vim.api.nvim_create_autocmd({ 'BufAdd', 'BufDelete' }, {
  group = AUG,
  callback = expire,
})

vim.api.nvim_create_autocmd('OptionSet', {
  group = AUG,
  pattern = 'buflisted',
  callback = expire,
})

---@type HeirlineComponent
local Buffers = Utils.make_buflist({ BufferBlock }, {
  provider = Icons.TruncLeft,
  hl = { fg = 'overlay2' },
}, {
  provider = Icons.TruncRight,
  hl = { fg = 'overlay2' },
}, ensure_cache, false)

---@type HeirlineComponent
local Tabs = Utils.make_tablist(TabBlock)

---@type HeirlineComponent
local Tabline = {
  condition = function()
    return vim.bo.filetype ~= 'alpha'
  end,
  --- Add an Offset component if use neo-tree
  Buffers,
  { provider = '│', hl = { fg = 'overlay2' } },
  { provider = '%=' },
  Tabs,
}

return Tabline
