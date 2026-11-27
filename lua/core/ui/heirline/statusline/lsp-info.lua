--------------------------------------------------------------------------------
-- Hint attached lsp of current buffer
--------------------------------------------------------------------------------
local IconMisc = require 'assets.icons'.get('misc', true)
local IconLspActive = IconMisc.LspAvailable
local IconNoActiveLsp = IconMisc.NoActiveLsp

-- Lsp status
---@type HeirlineComponent
local LSPInfo = {
  provider = function()
    local clients = vim.lsp.get_clients { bufnr = 0 }
    if #clients ~= 0 then
      local names = {}
      for _, client in ipairs(clients) do
        table.insert(names, client.name)
      end
      return IconLspActive .. table.concat(names, ', ') .. ' '
    else
      return IconNoActiveLsp
    end
  end,
  hl = { fg = 'rosewater', bold = true },
  update = { 'LspAttach', 'LspDetach', 'BufEnter' },
}

return LSPInfo
