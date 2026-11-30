--------------------------------------------------------------------------------
-- Language module
--
-- Resolve language capabilities and generate runtime-consumable language
-- configuration.
--
-- This module acts as a functional data pipeline between language capability
-- declarations and runtime subsystems. It does not directly configure LSP,
-- formatter, Treesitter, or language plugins. Instead, it aggregates language
-- metadata and produces derived datasets consumed by other modules.
--
--
-- Data flow:
--
--      CAPABILITY
--          |
--          | whitelist / blacklist
--          v
--      EnabledLangs
--          |
--          | lang_levels feature masks
--          v
--      Runtime artifacts
--
-- Generated artifacts include:
--
--   * LSP enable list
--   * Mason installation list
--   * Treesitter parser installation list
--   * Treesitter enabled language list
--   * Treesitter alias declarations
--   * Formatter mapping
--   * Language -> LSP mapping
--   * Language plugin activation list
--
--
-- Design model
--
-- The module treats language configuration as data transformation rather than
-- imperative setup.
--
-- Each transformation creates a derived view from the source schema instead of
-- mutating the original capability declaration. This keeps configuration
-- resolution predictable and idempotent.
--
-- CAPABILITY is the source of truth.
--
-- EnabledLangs is the selected language domain. Its membership is decided by
-- whitelist/blacklist; its feature tables are then updated by the levels masks.
--
-- Generated lists are runtime projections of EnabledLangs.
--
--
-- Language capability schema
--
-- A language declaration describes available capabilities:
--
--      LangSpec
--
-- Supported capabilities:
--
--   lsp:
--       Language server declaration.
--
--   formatter:
--       Formatter declaration(s).
--
--   treesitter:
--       Treesitter parser declaration.
--
--   ts_alias:
--       Treesitter language alias.
--
--   plugins:
--       Optional language-specific plugins.
--
--
-- Feature selection
--
-- Language selection and feature selection are separate stages, both controlled
-- through LangOpt:
--
--   whitelist:
--       Candidate language set. Empty selects no language; `all` selects every
--       capability; otherwise a comma-separated list.
--
--   blacklist:
--       Languages removed from the candidate set. Applied after whitelist;
--       `all` removes every language. A language present in both lists is
--       disabled.
--
--   levels:
--       Feature masks applied to the selected languages. `all:<mask>` applies
--       to every selected language.
--
--
-- `levels` values use the FeatStr DSL. See `lua/utils/featstr.lua`.
--
-- Available features: `lsp`, `fmt`, `ts`, `plg`.
--
--
-- Configuration priority
--
-- Language capability describes what is available.
--
-- LangOpt describes what should be enabled.
--
-- The final enabled state is determined by:
--
--      CAPABILITY
--          +
--      whitelist candidate set
--          -
--      blacklist exclusions
--          +
--      feature masks
--
-- Blacklist is applied last, so it wins conflicts. A language must be selected
-- by whitelist and not excluded by blacklist before levels can affect it.
-- Levels cannot add a language back into EnabledLangs.
--
-- Invalid references are reported through warnings and ignored where
-- possible.
--
--
-- Integration boundary
--
-- This module intentionally does not own subsystem initialization.
--
-- Consumers should query generated data:
--
--      Language state:
--          is_supported()
--          get_enabled_langs()
--          get_capabilities()
--
--      LSP module:
--          get_lsp_enable_list()
--          lsp_get_ft()
--
--      Formatter module:
--          get_formatter_map()
--
--      Treesitter module:
--          get_ts_install_list()
--          get_ts_enable_langs()
--          get_treesitter_alias_list()
--
--      Plugin loader:
--          get_lazy_enable_lists()
--
--      Profile export:
--          dump_opt()
--
--
-- Runtime behaviour
--
-- setup() performs all resolution steps and produces resolved runtime data.
--
-- After initialization:
--
--      CAPABILITY
--      EnabledLangs
--      generated lists
--
-- should be treated as read-only runtime metadata. The internal tables are not
-- copied on every query for performance.
--
-- The module exposes query functions rather than allowing arbitrary mutation.
--
--
-- Environment integration
--
-- Initialization options are string based to simplify interaction with profile
-- values and environment variables.
--
-- Example:
--
--      NVIM_LANG_WHITELIST="all"
--      NVIM_LANG_BLACKLIST="rust"
--      NVIM_LANG_LEVELS="cpp:none;lua:full;markdown:none,+ts"
--
-- can be passed directly into the profile layer and resolved here.
--
--
-- Design notes
--
-- Language configuration is intentionally separated from language tooling.
--
-- A language definition describes capabilities.
--
-- This module decides which capabilities participate in the current runtime.
--
-- This separation allows the same language schema to produce different editor
-- instances depending on profile and environment.
--------------------------------------------------------------------------------
local M = {}

---@class ToolSpec
---@field name string
---@field bin? string
---@field source? "sys"|"mason"
---@field packname? string

---@class LangSpec
---@field ft? string|string[]
---@field lsp? ToolSpec
---@field formatter? ToolSpec|ToolSpec[]
---@field treesitter string|string[]|boolean
---@field ts_alias? string
---@field plugins? string|string[]

---@class LangOpt
---@field blacklist string languages removed from the whitelist candidate set
---@field whitelist string candidate languages; empty means none, `all` means every language
---@field levels string per-language feature masks

local LOG_TITLE = 'Lang'
local log = require 'utils.logger'.new(LOG_TITLE)
local err = log.error
local warn = log.warn

local FeatStr = require 'utils.featstr'

local Data = {
  ---@type table<string,LangFeatTbl>
  EnabledLangs = {},

  ---@type string[]
  MasonInstallList = {},

  ---@type string[]
  LspEnableList = {},

  ---@type string[]
  TSInstallList = {},

  ---@type string[]
  TSEnableLangs = {},

  ---@type {[1]: string, [2]: string}[]
  TSAliasList = {},

  ---@type table<string, boolean>
  LazyEnablePlugins = {},

  ---@type table<string,string[]>
  FormatterMap = {},

  ---@type table<string, string[]>
  LspLangMap = {},
}

local CAPABILITY = require 'utils.datadir'.load_set(
  'core.lang.capability',
  err,
  function(set, k, v)
    ---@param ft string
    ---@param subtbl table
    local function process_ft(ft, subtbl)
      local ty = type(ft)
      if ty == 'string' then
        if set[ft] then
          warn(
            '[Lang]: CAPABILITY[%s] is filled before, origin value will be over written',
            ft
          )
        end
        set[ft] = subtbl
      elseif vim.islist(ft) then
        for _, single_ft in ipairs(ft) do
          local copy = vim.deepcopy(subtbl)

          copy.ft = single_ft

          if set[single_ft] then
            warn('[Lang]: CAPABILITY[%s] overwritten', single_ft)
          end

          set[single_ft] = copy
        end
      else
        err(
          '[Lang]: Item in file `%s` has a bad `ft` type, expected string or string[]',
          table.concat(k, '/')
        )
      end
    end

    if vim.islist(v) then
      for i, subtbl in ipairs(v) do
        local ft = subtbl.ft
        if ft then
          process_ft(ft, subtbl)
        else
          err(
            '[Lang]: Item %d in file `%s` does not have field `ft`',
            i,
            table.concat(k, '/')
          )
        end
      end
    else
      local key = v.ft or k[#k]
      process_ft(key, v)
    end
  end
)

---@alias LangFeats
---| 'lsp'
---| 'fmt'
---| 'ts'
---| 'plg'

---@alias LangFeatTbl table<LangFeats, boolean>

local LANG_FEAT_TBL_DEFAULT = { fmt = true, lsp = true, ts = true, plg = true }

local function parse_level(tbl, str)
  if not str or str == '' then
    return
  end

  -- 1. split lang: "c:ts;rust:+lsp" -> "c:ts", "rust:+lsp"
  for block in string.gmatch(str, '([^;]+)') do
    local lang, feats_str = block:match '([^:]+):(.+)'

    -- 2. split feat "ts,+lsp,-fmt" -> "ts", "+lsp", "-fmt"
    if lang and feats_str then
      lang = vim.trim(lang)
      local mask = FeatStr.parse(feats_str, LANG_FEAT_TBL_DEFAULT, function(msg)
        warn('[%s]: %s', lang, msg)
      end)
      if lang == 'all' then
        for _, feat in pairs(tbl) do
          for k, v in pairs(mask) do
            feat[k] = v
          end
        end
      elseif tbl[lang] then
        for k, v in pairs(mask) do
          tbl[lang][k] = v
        end
      else
        warn('Language `' .. lang .. '` is not enabled')
      end
    end
  end
end

local function generate_lists()
  local mason_set = {}
  local ts_set = {}
  local ts_alias_set = {}

  ---@param lang string
  ---@param spec LangSpec
  ---@param feat LangFeatTbl
  local function process_spec(lang, spec, feat)
    if feat.plg and spec.plugins then
      if type(spec.plugins) == 'string' then
        Data.LazyEnablePlugins[spec.plugins] = true
      elseif type(spec.plugins) == 'table' then
        ---@diagnostic disable:param-type-mismatch
        for _, i in ipairs(spec.plugins) do
          Data.LazyEnablePlugins[i] = true
        end
      else
        err('%s.plugins is %s, expected string', lang, type(spec.plugins))
      end
    end

    if feat.lsp and spec.lsp then
      local name = spec.lsp.name
      local install_name = spec.lsp.packname or spec.lsp.name
      if not Data.LspLangMap[name] then
        table.insert(Data.LspEnableList, name)
        Data.LspLangMap[name] = { lang }
      else
        table.insert(Data.LspLangMap[name], lang)
      end
      if spec.lsp.source ~= 'sys' then
        if not mason_set[install_name] then
          table.insert(Data.MasonInstallList, install_name)
          mason_set[install_name] = true
        end
      end
    end

    if feat.fmt and spec.formatter then
      local tbl = {}
      local function process_single_fmt_decl(decl)
        table.insert(tbl, decl.name)
        if decl.source ~= 'sys' then
          local install_name = decl.packname or decl.name
          if not mason_set[install_name] then
            table.insert(Data.MasonInstallList, install_name)
            mason_set[install_name] = true
          end
        end
      end
      if vim.islist(spec.formatter) then
        for _, decl in ipairs(spec.formatter) do
          process_single_fmt_decl(decl)
        end
      else
        process_single_fmt_decl(spec.formatter)
      end
      Data.FormatterMap[lang] = tbl
    end

    local function handle_ts(item)
      if type(item) ~= 'string' then
        err(
          'Unknown treesitter decl type: `%s`, expected string | table',
          type(item)
        )
        return
      end
      if not ts_set[item] then
        table.insert(Data.TSInstallList, item)
        ts_set[item] = true
      end
    end

    if feat.ts and type(spec.treesitter) ~= 'nil' then
      local ty = type(spec.treesitter)
      if ty == 'table' then
        table.insert(Data.TSEnableLangs, lang)
        for _, item in ipairs(spec.treesitter) do
          handle_ts(item)
        end
      elseif ty == 'boolean' then
        if spec.treesitter then
          table.insert(Data.TSEnableLangs, lang)
          handle_ts(lang)
        end
      elseif ty == 'string' then
        table.insert(Data.TSEnableLangs, lang)
        handle_ts(spec.treesitter)
      else
        err(
          'Unknown treesitter spec type: `%s`, expected string or boolean or string[]',
          ty
        )
      end
    end

    if feat.ts and type(spec.ts_alias) ~= 'nil' then
      local ty = type(spec.ts_alias)
      if ty == 'string' then
        local alias_to = spec.ts_alias
        if not ts_alias_set[lang] then
          table.insert(Data.TSAliasList, { lang, alias_to })
          ts_alias_set[lang] = alias_to
        else
          warn(
            'Duplicate ts_alias for `%s`: keeping `%s`, ignoring `%s`',
            lang,
            ts_alias_set[lang],
            alias_to
          )
        end
      else
        err('Unknown ts_alias type `%s`, expected string', ty)
      end
    end
  end

  for lang, feat in pairs(Data.EnabledLangs) do
    local spec = CAPABILITY[lang]
    if spec then
      process_spec(lang, spec, feat)
    else
      warn('Language `%s` is not in CAPABILITY', lang)
    end
  end
end

---@param s string
---@return table<string, boolean>
local function parse_to_set(s)
  local res = {}
  if s == '' or s == nil then
    return res
  end
  for item in string.gmatch(s, '([^,]+)') do
    local name = vim.trim(item)
    if name ~= 'all' and CAPABILITY[name] == nil then
      warn('Item `%s` is not in CAPABILITY', name)
    end
    res[name] = true
  end
  return res
end

local _initialized = false

---@param opt? LangOpt
function M.setup(opt)
  if _initialized then
    log.error 'Should not initialize module twice'
    return
  end
  opt = opt or {}
  local bl_s = opt.blacklist or ''
  local wl_s = opt.whitelist or ''
  local lvl_s = opt.levels or ''
  local all_lang_keys = vim.tbl_keys(CAPABILITY)
  local wl_set = parse_to_set(wl_s)
  local bl_set = parse_to_set(bl_s)
  for _, name in ipairs(all_lang_keys) do
    local in_wl = wl_set['all'] or wl_set[name]
    local in_bl = bl_set['all'] or bl_set[name]
    if in_wl and not in_bl then
      Data.EnabledLangs[name] = vim.deepcopy(LANG_FEAT_TBL_DEFAULT)
    end
  end
  parse_level(Data.EnabledLangs, lvl_s)
  generate_lists()
  _initialized = true
end

---@param lang string
---@param feat LangFeats
---@return boolean
function M.is_supported(lang, feat)
  local l = Data.EnabledLangs[lang]
  if not l then
    return false
  end
  return l[feat] == true
end

---@param name string
---@return boolean
local function is_plugin_enabled_impl(name)
  return Data.LazyEnablePlugins[name] == true
end

M.is_plugin_enabled = is_plugin_enabled_impl

function M.plugin_enable_predicate(name, spec)
  if is_plugin_enabled_impl(name) then
    spec.enabled = true
  end
end

function M.get_lazy_enable_lists()
  local sorted_pairs = require 'utils.tblx'.sorted_pairs
  local list = {}
  for name, _ in sorted_pairs(Data.LazyEnablePlugins) do
    table.insert(list, name)
  end
  return list
end

---@return string[]
function M.get_mason_install_list()
  return Data.MasonInstallList
end

---@return string[]
function M.get_ts_install_list()
  return Data.TSInstallList
end

---@return string[]
function M.get_ts_enable_langs()
  return Data.TSEnableLangs
end

---@return string[]
function M.get_lsp_enable_list()
  return Data.LspEnableList
end

---@return table<string,string[]>
function M.get_formatter_map()
  return Data.FormatterMap
end

function M.get_enabled_langs()
  return Data.EnabledLangs
end

function M.get_capabilities()
  return CAPABILITY
end

---@param lsp string
---@return string[] langs
function M.lsp_get_ft(lsp)
  return Data.LspLangMap[lsp] or {}
end

---@return {[1]: string, [2]: string}[]
function M.get_treesitter_alias_list()
  return Data.TSAliasList
end

---@param s string
---@return integer
local function count_feat_items(s)
  local n = 0
  for _ in s:gmatch '[^,]+' do
    n = n + 1
  end
  return n
end

---@param set table<string, any>
---@return string[]
local function sorted_keys(set)
  local keys = vim.tbl_keys(set)
  table.sort(keys)
  return keys
end

---@param explicit_all? boolean
---@return LangOpt
function M.dump_opt(explicit_all)
  local all_langs = sorted_keys(CAPABILITY)
  local langs = sorted_keys(Data.EnabledLangs)
  explicit_all = explicit_all == true

  local whitelist = ''
  local blacklist = ''

  if #langs > 0 then
    if #langs == #all_langs and not explicit_all then
      whitelist = 'all'
    else
      whitelist = table.concat(langs, ',')
    end
  end

  local mask_str = {}
  local groups = {}

  for _, lang in ipairs(langs) do
    local s = FeatStr.dump(LANG_FEAT_TBL_DEFAULT, Data.EnabledLangs[lang])
    mask_str[lang] = s

    local group = groups[s]
    if not group then
      group = { count = 0, cost = count_feat_items(s) }
      groups[s] = group
    end
    group.count = group.count + 1
  end

  local best_str
  local best_save = 0

  for s, group in pairs(groups) do
    local save = (group.count - 1) * group.cost
    if
      save > 0
      and (
        save > best_save
        or (save == best_save and (not best_str or s < best_str))
      )
    then
      best_str = s
      best_save = save
    end
  end

  local parts = {}

  if best_str then
    parts[#parts + 1] = 'all:' .. best_str
  end

  for _, lang in ipairs(langs) do
    local s = mask_str[lang]
    if s ~= best_str then
      parts[#parts + 1] = lang .. ':' .. s
    end
  end

  ---@type LangOpt
  return {
    blacklist = blacklist,
    whitelist = whitelist,
    levels = table.concat(parts, ';'),
  }
end

-- export as global
_G.Lang = M

return M
