--------------------------------------------------------------------------------
-- Show git status of current buffer
--------------------------------------------------------------------------------
local conditions = require 'heirline.conditions'

---@class GitStatus: HeirlineComponent
---@field status? { added?: integer, changed?: integer, removed?: integer, head?: string }

---@type GitStatus
local GitStatus = {
  condition = function()
    return conditions.is_git_repo() and vim.o.columns >= 100
  end,
  ---@param self GitStatus
  init = function(self)
    self.status = vim.b.gitsigns_status_dict or {}
  end,
  {
    ---@param self GitStatus
    provider = function(self)
      local count = self.status.added or 0
      return count > 0 and (' ' .. count .. ' ') or ''
    end,
    hl = { fg = 'green' },
  },
  {
    ---@param self GitStatus
    provider = function(self)
      local count = self.status.changed or 0
      return count > 0 and (' ' .. count .. ' ') or ''
    end,
    hl = { fg = 'yellow' },
  },
  {
    ---@param self GitStatus
    provider = function(self)
      local count = self.status.removed or 0
      return count > 0 and (' ' .. count .. ' ') or ''
    end,
    hl = { fg = 'red' },
  },
}

return GitStatus
