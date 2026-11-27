--------------------------------------------------------------------------------
-- Hint diagnostic info of current buffer
--------------------------------------------------------------------------------
local conditions = require 'heirline.conditions'
local UI = require 'assets.icons'.get('diagnostics', true)
local Icons = {
  Error = UI.Error,
  Warn = UI.Warning,
  Info = UI.Information,
  Hint = UI.Hint,
}

local Diagnostics = {
  condition = conditions.has_diagnostics,
  init = function(self)
    local diags = vim.diagnostic.get(0)
    local S = vim.diagnostic.severity
    local counts = {}
    for _, i in pairs(S) do
      counts[i] = 0
    end
    for _, diag in ipairs(diags) do
      local s = diag.severity
      counts[s] = counts[s] + 1
    end
    self.error = counts[S.ERROR]
    self.warning = counts[S.WARN]
    self.hint = counts[S.HINT]
    self.info = counts[S.INFO]
  end,
  {
    provider = function(self)
      return self.error > 0 and (Icons.Error .. self.error .. ' ') or ''
    end,
    hl = { fg = 'red' },
  },
  {
    provider = function(self)
      return self.warning > 0 and (Icons.Warn .. self.warning .. ' ') or ''
    end,
    hl = { fg = 'yellow' },
  },
  {
    provider = function(self)
      return self.info > 0 and (Icons.Info .. self.info .. ' ') or ''
    end,
    hl = { fg = 'sky' },
  },
  {
    provider = function(self)
      return self.hint > 0 and (Icons.Hint .. self.hint .. ' ') or ''
    end,
    hl = { fg = 'teal' },
  },
  update = { 'DiagnosticChanged', 'BufEnter' },
}

return Diagnostics
