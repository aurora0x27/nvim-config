--------------------------------------------------------------------------------
--- Feature String (FeatStr) DSL
---
--- FeatStr is a tiny declarative language used to enable or disable named
--- features. It is primarily intended for command-line flags and configuration
--- overrides.
---
--- Grammar:
---
---     featstr := item ("," item)*
---
---     item :=
---         NAME        -- enable feature
---       | "+" NAME    -- explicitly enable feature
---       | "-" NAME    -- disable feature
---       | "full"      -- set every feature true
---       | "none"      -- set every feature false
---       | "reset"     -- discard preceding items
---
--- Example:
---
---     lsp,ts,-plg
---     none,+lsp,+ts
---     full,-fmt,-plg
---
--- `none,+lsp,+ts` produces:
---
---     {
---         lsp = true,
---         fmt = false,
---         ts = true,
---         plg = false,
---     }
---
--- parse() returns a sparse patch: features not mentioned are absent and
--- inherit the caller's base table.
--------------------------------------------------------------------------------
local M = {}

---@alias FeatstrOnErrorCb fun(msg: string)

--- Feat string parser
---
--- String: `+foo,-bar,baz` means enable foo,baz and disable bar.
--- `full` sets every feature true, `none` sets every feature false,
--- `reset` discards the current patch.
---
---@param feat_s string feat string
---@param defaults table<string, boolean> schema table; its keys define valid names
---@param on_error? FeatstrOnErrorCb
---@return table masked result sparse patch
function M.parse(feat_s, defaults, on_error)
  local mask = {}
  local keys = vim.tbl_keys(defaults)
  on_error = on_error or function(_) end
  for feat_item in string.gmatch(feat_s, '([^,]+)') do
    feat_item = vim.trim(feat_item)
    local first_char = feat_item:sub(1, 1)
    if feat_item == 'full' then
      for _, k in ipairs(keys) do
        mask[k] = true
      end
    elseif feat_item == 'none' then
      for _, k in ipairs(keys) do
        mask[k] = false
      end
    elseif feat_item == 'reset' then
      mask = {}
    else
      local feat_name = (first_char == '+' or first_char == '-')
          and feat_item:sub(2)
        or feat_item
      if type(defaults[feat_name]) == 'nil' then
        on_error(string.format('Unknown feature: %s', feat_name))
      else
        if first_char == '+' then
          mask[feat_name] = true
        elseif first_char == '-' then
          mask[feat_name] = false
        else
          mask[feat_name] = true
        end
      end
    end
  end
  return mask
end

--- Dump a feature mask as a minimal absolute featstr.
---
--- `defaults` defines the feature universe. Keys missing from `mask` fall back
--- to `defaults[key]`, so a sparse patch and a full mask produce the same
--- result.
---
--- The returned string is independent of any base state: it never emits
--- `reset`. `full`/`none` are chosen by comparing the number of true and false
--- features, and override items are sorted lexicographically.
---
---@param defaults table<string, boolean>
---@param mask table<string, boolean>
---@return string
function M.dump(defaults, mask)
  local keys = {}
  for k in pairs(defaults) do
    keys[#keys + 1] = k
  end
  table.sort(keys)

  if #keys == 0 then
    return ''
  end

  local true_keys = {}
  local false_keys = {}

  for _, k in ipairs(keys) do
    local v = mask[k]
    if v == nil then
      v = defaults[k]
    end

    if v then
      true_keys[#true_keys + 1] = k
    else
      false_keys[#false_keys + 1] = k
    end
  end

  if #false_keys == 0 then
    return 'full'
  end

  if #true_keys == 0 then
    return 'none'
  end

  local parts = {}

  -- `none,+a,+b` has 1 + T items; `full,-c,-d` has 1 + F items.
  -- Pick the smaller one. On a tie, prefer `none`: it keeps features
  -- added to the schema later at false.
  if #true_keys <= #false_keys then
    parts[1] = 'none'
    for _, k in ipairs(true_keys) do
      parts[#parts + 1] = '+' .. k
    end
  else
    parts[1] = 'full'
    for _, k in ipairs(false_keys) do
      parts[#parts + 1] = '-' .. k
    end
  end

  return table.concat(parts, ',')
end

return M
