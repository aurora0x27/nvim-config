--------------------------------------------------------------------------------
-- LuaCATS stubs for heirline components
--
-- This file contains no runtime code: it only feeds lua_ls. It is indexed as
-- part of the workspace, so components do not need to require it.
--------------------------------------------------------------------------------

---@module 'heirline'

---@alias HeirlineProvider
---| string
---| number
---| fun(self: HeirlineComponent): string|number|nil

---@alias HeirlineHl
---| HeirlineHighlight
---| string
---| fun(self: HeirlineComponent): HeirlineHighlight|string|nil

---@alias HeirlineUpdate
---| string
---| string[]
---| { [integer]: string, callback?: fun(self: HeirlineComponent, args: table), pattern?: string }
---| fun(self: HeirlineComponent): boolean

---@class HeirlineComponent
---@field condition? fun(self: HeirlineComponent): boolean
---@field init? fun(self: HeirlineComponent)
---@field provider? HeirlineProvider
---@field hl? HeirlineHl
---@field update? HeirlineUpdate
---@field on_click? HeirlineOnClick
---@field static? table<string, any>
---@field restrict? table<string, boolean>
---@field pick_child? integer[]
---@field flexible? integer
---@field fallthrough? boolean
---@field after? fun(self: HeirlineComponent)
---@field id? integer[]
---@field winnr? integer
---@field bufnr? integer
---@field is_active? boolean
---@field is_visible? boolean
---@field tabpage? integer
---@field tabnr? integer
---@field active_child? integer|false
---@field merged_hl? HeirlineHighlight
---@field [integer] HeirlineComponent
