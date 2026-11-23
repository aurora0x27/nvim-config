--------------------------------------------------------------------------------
-- Formatter
--------------------------------------------------------------------------------

local bind = require 'utils.fnx'.bind
local thunk = require 'utils.fnx'.thunk

local do_format =
  bind(thunk('conform', 'format'), { async = true, lsp_format = 'fallback' })

---@type LazyPluginSpec
local CodeFormatter = {
  'stevearc/conform.nvim',
  lazy = true,
  cmd = { 'Format', 'ConformInfo' },
  ---@module "conform"
  ---@type conform.setupOpts
  opts = {
    formatters_by_ft = Lang.get_formatter_map(),
    formatters = {
      prettier = {
        prepend_args = {
          '--ignore-path',
          require 'utils.detect'.is_unix() and '/dev/null' or 'NUL',
        },
      },
      ['clang-format'] = {
        command = Profile.clang_format_path,
      },
    },
  },
  config = function(_, opts)
    require 'conform'.setup(opts)
    vim.api.nvim_create_user_command(
      'Format',
      do_format,
      { desc = 'Format Current Buffer' }
    )
  end,
  keys = {
    {
      '<leader>lf',
      do_format,
      mode = 'n',
      desc = '[F]ormat Current Buffer',
      noremap = true,
      silent = true,
    },
  },
}

return CodeFormatter
