--------------------------------------------------------------------------------
-- Input Method Auto Switch Module
--
-- Only work for fcitx5, require fcitx5-remote binary
--
-- Credits:
--   Inspired by https://github.com/www9song/fcitx5-nvim-zh
--------------------------------------------------------------------------------
local M = {}
local LOG_TITLE = 'Im Switch'
local log = require 'utils.logger'.new(LOG_TITLE)
local AUG = vim.api.nvim_create_augroup('ImAutoSwitch', { clear = true })

local fcitx5_state

local function get_fcitx5_state()
  return tonumber(vim.fn.system('fcitx5-remote'):match '%d')
end

local function register_autocmd()
  fcitx5_state = get_fcitx5_state()
  vim.api.nvim_create_autocmd('InsertLeave', {
    group = AUG,
    callback = function()
      fcitx5_state = get_fcitx5_state()
      if fcitx5_state == 2 then
        vim.fn.system 'fcitx5-remote -c'
      end
    end,
  })

  vim.api.nvim_create_autocmd('InsertEnter', {
    group = AUG,
    callback = function()
      if fcitx5_state == 2 then
        vim.fn.system 'fcitx5-remote -o'
      end
    end,
  })
end

local _initialized = false

function M.setup()
  if _initialized then
    log.error 'Should not initialize module twice'
    return
  end
  if vim.fn.executable 'fcitx5-remote' == 1 then
    register_autocmd()
  else
    if require 'utils.detect'.is_unix() then
      vim.schedule(function()
        log.warn('Cannot find `fcitx5-remote`')
      end)
    end
  end
  _initialized = true
end

return M
