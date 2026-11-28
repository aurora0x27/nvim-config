--------------------------------------------------------------------------------
-- TreeSitter and related
--------------------------------------------------------------------------------

local TSEnsureInstalled = Lang.get_ts_install_list()
local LOG_TITLE = 'TreeSitter'
local log = require 'utils.logger'.new(LOG_TITLE)

---@param args vim.api.keyset.create_autocmd.callback_args
local function safe_ts_start(args)
  local buf = args.buf
  local ft = vim.bo[buf].filetype
  if vim.b[buf].bigfile then
    return
  end

  if ft == '' then
    log.error 'Cannot start parser, ft not assigned'
    return
  end

  local ok, lang = pcall(vim.treesitter.language.get_lang, ft)
  if not ok or not lang then
    return
  end

  -- Perf: Some parsers (notably C/C++) have expensive startup cost.
  -- Starting them synchronously during FileType blocks the UI for ~100-200ms.
  -- Defer to the next event loop tick so the buffer opens responsively.
  vim.schedule(function()
    if
      not vim.api.nvim_buf_is_valid(buf)
      or not vim.api.nvim_buf_is_loaded(buf)
    then
      return
    end
    local ok1, e = pcall(vim.treesitter.start, buf, lang)
    if not ok1 then
      log.error('Cannot start parser for `%s`, because\n%s', lang, e)
      return
    end
    vim.bo[buf].indentexpr = [[v:lua.require'nvim-treesitter'.indentexpr()]]
  end)
end

--------------------------------------------------------------------------------
--- Parser installer
--------------------------------------------------------------------------------

---@type nvim-ts.parsers
local CustomedParsers = {
  yara = {
    install_info = {
      url = 'https://github.com/egibs/tree-sitter-yara',
      revision = 'eb3ede203275c38000177f72ec0f9965312806ef',
      queries = 'queries',
    },
    tier = 2,
  },
}

---@type LazyPluginSpec
local TreeSitter = {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  build = ':TSUpdate',
  event = { 'BufReadPre', 'VeryLazy' },
  opts = {
    install_dir = vim.fn.stdpath 'data' .. '/site',
  },
  init = function()
    local langs = Lang.get_ts_enable_langs()
    if #langs ~= 0 then
      vim.api.nvim_create_autocmd({ 'FileType' }, {
        pattern = langs,
        callback = safe_ts_start,
      })
    end
    vim.api.nvim_create_autocmd('User', {
      pattern = 'TSUpdate',
      callback = function()
        for lang, info in pairs(CustomedParsers) do
          require 'nvim-treesitter.parsers'[lang] = info
        end
      end,
    })
  end,
  config = function(_, opts)
    local TS = require 'nvim-treesitter'
    TS.setup(opts)
    TS.install(TSEnsureInstalled)
  end,
}

--------------------------------------------------------------------------------
-- Annotions the scope for current cursor pos context by treesitter
-- Implements sticky buffer
--------------------------------------------------------------------------------

local TreesitterContext = {
  'nvim-treesitter/nvim-treesitter-context',
  enabled = Profile.enable_sticky_buffer,
  event = { 'BufReadPost', 'BufNewFile' },
  opts = {
    multiwindow = true,
  },
}

return { TreeSitter, TreesitterContext }
