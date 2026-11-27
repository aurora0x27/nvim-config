--------------------------------------------------------------------------------
-- Bottom statusline customization
--------------------------------------------------------------------------------
local ViMode = require 'core.ui.heirline.statusline.vimode'
local FileType = require 'core.ui.heirline.statusline.filetype'
local GitStatus = require 'core.ui.heirline.statusline.git-status'
local ScrollBar = require 'core.ui.heirline.statusline.scroll-bar'
local CursorPos = require 'core.ui.heirline.statusline.cursor-pos'
local Diagnostics = require 'core.ui.heirline.statusline.diagnostics'
local LSPInfo = require 'core.ui.heirline.statusline.lsp-info'
local Incline = require 'core.ui.heirline.statusline.incline'
local WorkDir = require 'core.ui.heirline.statusline.workdir'
local BufInfo = require 'core.ui.heirline.statusline.bufinfo'
local SessionInfo = require 'core.ui.heirline.statusline.session'

local MODE_HL = require 'core.ui.heirline.common.modes'.MODE_HL

---@class RightCornerBlock: HeirlineComponent
---@field mode? string
---@field mode_hl? table<string, string>

---@type RightCornerBlock
local RightCornerBlock = {
  ---@param self RightCornerBlock
  init = function(self)
    self.mode = vim.fn.mode()
  end,
  ---@param self RightCornerBlock
  hl = function(self)
    return {
      bg = self.mode_hl[self.mode] or 'blue',
    }
  end,
  WorkDir,
  SessionInfo,
  { provider = ' ' },
}

local IconUI = require 'assets.icons'.get('ui', true)

---@class DebugModeFlag: HeirlineComponent
---@field icon? string

---@type DebugModeFlag
local DebugModeFlag = {
  static = {
    icon = IconUI.Bug,
  },
  condition = function()
    return vim.g.debug_mode == '1'
  end,
  ---@param self DebugModeFlag
  provider = function(self)
    return self.icon
  end,
  hl = { fg = 'yellow' },
}

---@class RestrictModeFlag: HeirlineComponent
---@field icon? string

---@type RestrictModeFlag
local RestrictModeFlag = {
  static = {
    icon = IconUI.LockAlt,
  },
  condition = function()
    return vim.g.nvim_restricted_mode
  end,
  ---@param self RestrictModeFlag
  provider = function(self)
    return self.icon
  end,
  hl = { fg = 'yellow', bold = true },
}

--- Status line layout
---@type HeirlineComponent
local StatusLine = {
  static = {
    mode_hl = MODE_HL,
  },
  ViMode,
  FileType,
  GitStatus,
  ScrollBar,
  CursorPos,
  DebugModeFlag,
  RestrictModeFlag,
  { provider = '%=' },
  Diagnostics,
  LSPInfo,
  BufInfo,
  Incline,
  RightCornerBlock,
}

return StatusLine
