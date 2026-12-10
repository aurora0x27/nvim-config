--------------------------------------------------------------------------------
-- Indent line
--------------------------------------------------------------------------------

---@type LazyPluginSpec
local IndentLine = {
  'saghen/blink.indent',
  ---@module 'blink.indent'
  event = { 'BufReadPost', 'BufNewFile' },
  ---@type blink.indent.Config
  opts = {
    dedent_scoped_filetypes = { include_defaults = true },
    blocked = {
      -- default: 'terminal', 'quickfix', 'nofile', 'prompt'
      buftypes = { include_defaults = true },
      -- default: 'lspinfo', 'packer', 'checkhealth', 'help', 'man', 'gitcommit', 'dashboard', ''
      filetypes = { include_defaults = true, 'yuck', 'scheme', 'lisp', 'elisp' },
    },
    static = {
      enabled = true,
      char = '│',
    },
    scope = {
      enabled = true,
      char = '│',
      highlights = {
        'BlinkIndentOrange',
        'BlinkIndentViolet',
        'BlinkIndentBlue',
        'BlinkIndentRed',
        'BlinkIndentCyan',
        'BlinkIndentYellow',
        'BlinkIndentGreen',
      },
    },
  },
}

return IndentLine
