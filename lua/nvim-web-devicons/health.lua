---:checkhealth nvim-web-devicons
---Display the configuration, then all icons and their group highlighted, followed by the concrete definition

local devicons = require "nvim-web-devicons"

local M = {}

local namespace_health_id = vim.api.nvim_create_namespace "NvimWebDeviconsHealth"

-- names of the options reported, overrides are reported as icons
local OPTIONS = { "blend", "color_icons", "default", "prefer_extension", "prefix", "strict", "variant" }

---@class (exact) IconDisplay for :checkhealth
---@field tag string filename, os or extension
---@field name string name without prefix
---@field icon string icon itself
---@field group string|nil :hi group name
---@field def string|nil :hi concrete definition
---@field private __index IconDisplay? TODO migrate to classic
local IconDisplay = {}

---@param o IconDisplay
---@return IconDisplay|nil
function IconDisplay:new(o)
  if type(o.tag) ~= "string" or type(o.name) ~= "string" or type(o.icon) ~= "string" then
    return nil
  end

  setmetatable(o, self)
  self.__index = self

  o.group = "DevIcon" .. o.name
  o.tag = o.tag or ""

  -- concrete definition
  local ok, res = pcall(vim.api.nvim_cmd, { cmd = "highlight", args = { o.group } }, { output = true })
  if ok and type(res) == "string" then
    o.def = res:gsub(".*xxx *", "")
  else
    o.def = ""
  end

  return o
end

---Report the icon
---@param max_tag_len number longest tag length
---@param max_group_len number longest group length
---@return string text reported
function IconDisplay:report(max_tag_len, max_group_len)
  local fmt = string.format("%%s  %%-%d.%ds  %%-%d.%ds  %%s", max_tag_len, max_tag_len, max_group_len, max_group_len)
  local text = string.format(fmt, self.icon, self.tag, self.group, self.def)

  vim.health.info(text)

  return text
end

---Report all icons sorted by name
---@param icons table
---@param header string
---@param groups table<string, string> highlight group by reported text, added to
local function report_icons(icons, header, groups)
  local max_tag_len = 0
  local max_group_len = 0

  local displays = {}
  ---@cast displays IconDisplay[]

  -- build all icon displays
  for tag, icon in pairs(icons) do
    local display = IconDisplay:new { tag = tag, name = icon.name, icon = icon.icon }
    if display then
      table.insert(displays, display)
      max_tag_len = math.max(max_tag_len, #display.tag)
      max_group_len = math.max(max_group_len, #display.group)
    end
  end

  -- sort by name
  table.sort(displays, function(a, b)
    return a.name < b.name
  end)

  vim.health.start(header)
  for _, display in ipairs(displays) do
    groups[display:report(max_tag_len, max_group_len)] = display.group
  end
end

---Report the options in effect, including those not set
---@param opts table
local function report_configuration(opts)
  vim.health.start "Configuration"

  -- calling setup here would cause a later call by the user to be ignored
  if not devicons.has_loaded() then
    vim.health.info 'Icons are not highlighted until require("nvim-web-devicons").setup() is called'
  end

  for _, name in ipairs(OPTIONS) do
    vim.health.info(string.format("%s: %s", name, vim.inspect(opts[name])))
  end
end

---Highlight the reported icons.
---The report is written to the health buffer in one change, after check returns, hence wait for that change.
---@param groups table<string, string> highlight group by reported text
local function highlight_report(groups)
  vim.api.nvim_buf_attach(vim.fn.bufnr "health://", false, {
    on_lines = function(_, bufnr, _, first, _, last)
      for i, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, first, last, false)) do
        -- reported text is prefixed with a list marker
        local group = groups[line:sub(3)]
        if group then
          vim.api.nvim_buf_set_extmark(bufnr, namespace_health_id, first + i - 1, 2, {
            end_col = #line,
            hl_group = group,
          })
        end
      end

      -- detach
      return true
    end,
  })
end

---Report the configuration and each set of icons: icon, <tag>, group, concrete highlight definition
function M.check()
  local groups = {}
  local opts = devicons._get_opts()

  report_configuration(opts)

  report_icons({ [""] = devicons.get_default_icon() }, "Default", groups)
  if next(opts.override) then
    report_icons(opts.override, "Overrides", groups)
  end
  report_icons(devicons.get_icons_by_filename(), "By File Name", groups)
  report_icons(devicons.get_icons_by_extension(), "By File Extension", groups)
  report_icons(devicons.get_icons_by_operating_system(), "By Operating System", groups)
  report_icons(devicons.get_icons_by_desktop_environment(), "By Desktop Environment", groups)
  report_icons(devicons.get_icons_by_window_manager(), "By Window Manager", groups)

  highlight_report(groups)
end

return M
