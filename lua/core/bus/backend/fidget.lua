--------------------------------------------------------------------------------
-- Toast notifier backend (fidget like)
--------------------------------------------------------------------------------
local M = {}

local sprintf = string.format

local TITLE_OF_LEVEL = {
  [vim.log.levels.TRACE] = 'Trace',
  [vim.log.levels.DEBUG] = 'Debug',
  [vim.log.levels.INFO] = 'Info',
  [vim.log.levels.WARN] = 'Warn',
  [vim.log.levels.ERROR] = 'Error',
}

---@param msg Message
---@return string
local function get_title(msg)
  return TITLE_OF_LEVEL[msg.level]
end

local MODE_OF_TAG = {
  ['msg.show.progress'] = 'append',
  ['msg.show.lua_print'] = 'append',
  ['msg.show.echo'] = 'append',
  ['msg.show.echomsg'] = 'replace',
  ['msg.show.undo'] = 'replace',
  ['msg.show.list_cmd'] = 'replace',
}

---@param msg Message
---@return 'append'|'replace'
local function get_mode(msg)
  return MODE_OF_TAG[msg.tag] or 'replace'
end

---@param msg Message
local function handler(msg)
  local toast = require 'core.ui.toast'
  if msg.tag == 'msg.clear' then
    toast.dismiss_all { anchor = 'SE' }
    return false
  end

  if msg.tag == 'msg.show.search_count' then
    local chunk = msg.content and msg.content[1]
    local str = chunk and chunk[2] and vim.trim(chunk[2]) or ''
    local forward = vim.v.searchforward == 1
    local count = string.match(str, '%[[^%]]+%]') or '[?:?]'
    toast.notify(
      sprintf('Searching %s %s', forward and 'forward' or 'backward', count),
      {
        id = msg.tag,
        title = 'In-buffer Search',
        mode = 'replace',
        level = msg.level,
        timeout = 1000,
      }
    )
    return false
  end

  local is_system_msg = vim.startswith(msg.tag, 'msg.show.')

  ---@type ToastNotifyOpts
  local opts = {
    id = msg.tag,
    title = is_system_msg and 'Messages' or get_title(msg),
    mode = get_mode(msg),
    level = msg.level,
  }

  toast.notify(msg.content, opts)
  return false
end

function M.setup()
  Bus.register_subscriber('fidget', {
    exact = {
      'msg.clear',
      'msg.show.undo',
      'msg.show.echo',
      'msg.show.echomsg',
      'msg.show.unknown',
      'msg.show.progress',
      'msg.show.list_cmd',
      'msg.show.lua_print',
      'msg.show.search_count',
    },
  }, vim.log.levels.TRACE, handler)
end

return M
