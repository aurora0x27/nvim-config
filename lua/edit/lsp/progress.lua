--------------------------------------------------------------------------------
-- LSP progress notifications
-- Tracks progress per-client and renders a single aggregated notify
--------------------------------------------------------------------------------

---@type table<number, {token:lsp.ProgressToken, msg:NvimMsgChunk[], done:boolean}[]>
local Progress = vim.defaulttable()
local Toast = require 'core.ui.toast'
local LOG_TITLE = 'LSP Progress'
local log = require 'utils.logger'.new(LOG_TITLE)

local LastChunksCache = {}

---@type table<integer, uv.uv_timer_t>
local UpdateTimer = {}

-- Spinner glyphs used while progress is active
local spinner =
  { '⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏' }

local get_hlid = vim.api.nvim_get_hl_id_by_name

local HLIDS = {
  msg_percentage = get_hlid 'Operator',
  msg_title = get_hlid 'Normal',
  msg_content = get_hlid 'Comment',
}

--------------------------------------------------------------------------------
-- Utility Functions
--------------------------------------------------------------------------------

---Return a consistent progress message for a single LSP progress value
---@param value {percentage?: number, title?: string, message?: string, kind: "begin"|"report"|"end"}
---@return NvimMsgChunk[]
local function build_msg(value)
  return {
    {
      0,
      ('%3d%% '):format(value.kind == 'end' and 100 or value.percentage or 100),
      HLIDS.msg_percentage,
    }, -- percentage
    {
      0,
      value.title or '',
      HLIDS.msg_title,
    }, -- title
    {
      0,
      value.message and (' %s'):format(value.message) or '',
      HLIDS.msg_content,
    }, -- message
  }
end

---Compute spinner icon based on current time and progress state
---@param client_id integer
---@return string
local function get_icon(client_id)
  if #Progress[client_id] == 0 then
    return ' '
  end
  local idx = math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1
  return spinner[idx]
end

---@param client_id integer
---@param client_name string
local function do_render(client_id, client_name)
  local msg = LastChunksCache[client_id]
  if not msg or #msg == 0 then
    return
  end

  local is_done = #Progress[client_id] == 0

  local timer = UpdateTimer[client_id]

  -- direct display, not using the bus at this moment
  Toast.notify(msg, {
    id = 'lsp_progress.' .. client_name,
    title = client_name,
    icon = get_icon(client_id),
    relayout = true,
  })

  if is_done then
    if timer then
      timer:stop()
      if not timer:is_closing() then
        timer:close()
      end
      UpdateTimer[client_id] = nil
    end
    LastChunksCache[client_id] = nil
  elseif timer then
    timer:stop()
    timer:start(
      100,
      0,
      vim.schedule_wrap(function()
        do_render(client_id, client_name)
      end)
    )
  end
end

--------------------------------------------------------------------------------
-- Handler
--------------------------------------------------------------------------------

---Process a single LspProgress event
---@param ev {data: {client_id: integer, params: lsp.ProgressParams}}
local function on_progress(ev)
  local client = vim.lsp.get_client_by_id(ev.data.client_id)
  --[[@as {percentage?: number, title?: string, message?: string, kind: "begin" | "report" | "end"}]]
  local value = ev.data.params.value
  if not client or type(value) ~= 'table' then
    return
  end

  local id = client.id
  local name = client.name

  local p = Progress[id]
  for i = 1, #p + 1 do
    if i == #p + 1 or p[i].token == ev.data.params.token then
      p[i] = {
        token = ev.data.params.token,
        msg = build_msg(value),
        done = value.kind == 'end',
      }
      break
    end
  end

  local msg = {} ---@type NvimMsgChunk[]
  Progress[id] = vim.tbl_filter(function(v)
    if #msg > 0 then
      table.insert(msg, require 'utils.render'.NEWLINE_TUPLE)
    end
    vim.list_extend(msg, v.msg)
    return not v.done
  end, p)

  if #msg == 0 then
    return
  end
  LastChunksCache[id] = msg

  do_render(id, name)

  if #Progress[id] > 0 then
    if not UpdateTimer[id] then
      local timer = assert(vim.uv.new_timer())
      UpdateTimer[id] = timer
      timer:start(
        100,
        0,
        vim.schedule_wrap(function()
          do_render(id, name)
        end)
      )
    end
  end
end

--------------------------------------------------------------------------------
-- Setup
--------------------------------------------------------------------------------

local M = {}

local AUG =
  vim.api.nvim_create_augroup('LspProgressAnimation', { clear = true })

local _initialized = false

function M.setup()
  if _initialized then
    log.error 'Should not initialize module twice'
    return
  end
  vim.api.nvim_create_autocmd('LspProgress', {
    group = AUG,
    callback = on_progress,
  })

  -- Clean the progress table when Lsp Detach
  vim.api.nvim_create_autocmd('LspDetach', {
    group = AUG,
    callback = function(ev)
      local id = ev.data.client_id
      Progress[id] = nil
      local timer = UpdateTimer[id]
      if timer and not timer:is_closing() then
        timer:close()
        UpdateTimer[id] = nil
      end
      LastChunksCache[id] = nil
    end,
  })
  _initialized = true
end

return M
