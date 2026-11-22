--------------------------------------------------------------------------------
-- Remote clipboard support based on osc52
--
-- Credits:
--   Inspired by / originally from github.com/abel2333
--------------------------------------------------------------------------------

local M = {}

local LOG_TITLE = 'SSH Mode'
local log = require 'utils.logger'.new(LOG_TITLE)
local osc52 = require 'vim.ui.clipboard.osc52'

local on = false
local old_clipboard = vim.g.clipboard
local auto_enable = true

local CLIPBOARD_OSC52 = {
  name = 'OSC 52',
  copy = {
    ['+'] = osc52.copy '+',
    ['*'] = osc52.copy '*',
  },
  paste = {
    ['+'] = osc52.paste '+',
    ['*'] = osc52.paste '*',
  },
  cache_enabled = false,
}

local function switch_mode()
  if on then
    vim.g.clipboard = old_clipboard
    on = false
    log.info 'Clipboard ssh mode OFF'
  else
    old_clipboard = vim.g.clipboard
    vim.g.clipboard = CLIPBOARD_OSC52
    on = true
    log.info 'Clipboard ssh mode ON'
  end
  vim.g.loaded_clipboard_provider = nil
  vim.cmd [[ runtime autoload/provider/clipboard.vim ]]
end

local _initialized = false

M.setup = function()
  if _initialized then
    log.error 'Should not initialize module twice'
    return
  end

  vim.api.nvim_create_user_command('ClipboardSshModeSwitch', function()
    switch_mode()
  end, { desc = 'Enable or disable Clipboard Ssh Mode' })

  vim.api.nvim_create_user_command('ClipboardSshModeInfo', function()
    local message = 'Clipboard ssh mode ' .. (on and 'ON' or 'OFF')
    log.info(message)
  end, { desc = 'Check ssh mode status' })

  -- Automatically enable ssh mode
  if auto_enable and on == false and vim.fn.exists '$SSH_TTY' == 1 then
    switch_mode()
  end
  _initialized = true
end

return M
