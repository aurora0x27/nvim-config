--------------------------------------------------------------------------------
-- Buffer display element
--------------------------------------------------------------------------------
local summary = require 'utils.strx'.summary
local UIIcons = require 'assets.icons'.get('ui', true)
local BufferPoolManager = require 'core.bpm'

---@class BufBlk: HeirlineComponent
---@field filepath? string
---@field extension? string
---@field filename? string
---@field display_name? string
---@field modified? boolean
---@field buffer_padding? integer
---@field buffer_min_width? integer
---@field filename_max_length? integer
---@field icon? string
---@field icon_hl? string

-- Identify focus
---@class ActiveMark: HeirlineComponent
---@field active_icon? string
---@field inactive_icon? string

---@type ActiveMark
local ActiveMark = {
  static = {
    active_icon = '┃ ',
    inactive_icon = '│ ',
  },
  ---@param self ActiveMark
  provider = function(self)
    return self.is_active and self.active_icon or self.inactive_icon
  end,
  ---@param self ActiveMark
  hl = function(self)
    return self.is_active and { fg = 'lavender' } or { fg = 'overlay2' }
  end,
}

---@type HeirlineComponent
local Padding = {
  ---@param self BufBlk
  provider = function(self)
    return string.rep(' ', self.buffer_padding)
  end,
}

---@type HeirlineComponent
local FileIcon = {
  ---@param self BufBlk
  init = function(self)
    self.icon, self.icon_hl =
      require 'nvim-web-devicons'.get_icon(self.filename, self.extension)
    self.icon = self.icon or '󰈙'
    self.icon_hl = self.icon_hl or 'subtext0'
  end,
  ---@param self BufBlk
  provider = function(self)
    return self.icon and (self.icon .. ' ')
  end,
  ---@param self BufBlk
  hl = function(self)
    return self.icon_hl
  end,
}

---@class ModifiedIcon: HeirlineComponent
---@field modified? boolean
---@field modified_icon? string

---@type ModifiedIcon
local ModifiedIcon = {
  static = {
    modified_icon = UIIcons.MiddleDot,
  },
  ---@param self ModifiedIcon
  provider = function(self)
    return self.modified and self.modified_icon or '  '
  end,
  hl = { fg = 'teal' },
}

-- Display summarized filename
---@class FileName: HeirlineComponent
---@field display_name? string

---@type FileName
local FileName = {
  ---@param self FileName
  provider = function(self)
    return self.display_name
  end,
  ---@param self FileName
  hl = function(self)
    return self.is_active and { fg = 'text_fg', bold = true, italic = true }
      or { fg = 'subtext0' }
  end,
}

---@type BufBlk
local BufBlk = {
  static = {
    buffer_min_width = 20,
    filename_max_length = 18,
  },
  ---@param self BufBlk
  init = function(self)
    self.filepath = vim.api.nvim_buf_get_name(self.bufnr)
    self.extension = vim.fn.fnamemodify(self.filepath, ':e')
    local name = BufferPoolManager.resolve_bufname(self.bufnr)
    self.filename = name ~= '' and name or '[No Name]'
    self.display_name = summary(self.filename, self.filename_max_length, 8, 8)
    self.modified =
      vim.api.nvim_get_option_value('modified', { buf = self.bufnr })
    local current_width = 4 + vim.fn.strdisplaywidth(self.display_name)
    local padding_needed = math.max(2, self.buffer_min_width - current_width)
    self.buffer_padding = math.floor(padding_needed / 2)
  end,
  on_click = {
    ---@param self BufBlk
    minwid = function(self)
      return self.bufnr
    end,
    callback = function(_, minwid, _, button)
      if button == 'l' then
        vim.api.nvim_set_current_buf(minwid)
      end
    end,
    name = 'heirline_buffer_switch_button',
  },
  ActiveMark,
  Padding,
  FileIcon,
  FileName,
  Padding,
  ModifiedIcon,
}

return BufBlk
