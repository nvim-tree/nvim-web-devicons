---:checkhealth nvim-web-devicons
---Display the configuration, then all icons and their group highlighted, followed by the concrete definition

local devicons = require "nvim-web-devicons"

local M = {}

local namespace_health_id = vim.api.nvim_create_namespace "NvimWebDeviconsHealth"

---Report all icons sorted by name
---@param icons table<string, Icon> by filename, os or extension
---@param header string
local function report_icons(icons, header)
  local max_tag_len = 0
  local max_group_len = 0

  local rows = {}
  for tag, icon in pairs(icons) do
    if type(tag) == "string" and type(icon.name) == "string" and type(icon.icon) == "string" then
      local group = "DevIcon" .. icon.name
      table.insert(rows, { icon = icon.icon, tag = tag, group = group })
      max_tag_len = math.max(max_tag_len, #tag)
      max_group_len = math.max(max_group_len, #group)
    end
  end

  table.sort(rows, function(a, b)
    return a.group < b.group
  end)

  local fmt = string.format("%%s  %%-%ds  %%-%ds  %%s", max_tag_len, max_group_len)

  vim.health.start(header)
  for _, row in ipairs(rows) do
    -- concrete definition, the group does not exist when color_icons is disabled
    local ok, def = pcall(vim.fn.execute, "highlight " .. row.group)
    vim.health.info(fmt:format(row.icon, row.tag, row.group, ok and def:gsub(".*xxx *", "") or ""))
  end
end

---Highlight the reported icons.
---The report is written to the health buffer in one change, after check returns, hence wait for that change.
local function highlight_report()
  vim.api.nvim_buf_attach(vim.fn.bufnr "health://", false, {
    on_lines = function(_, bufnr, _, first, _, last)
      for i, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, first, last, false)) do
        local group = line:match "  (DevIcon%S+)"
        if group then
          -- skip the list marker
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
  vim.health.start "Configuration"

  -- calling setup here would cause a later call by the user to be ignored
  if not devicons.has_loaded() then
    vim.health.info "Plugin not initialised: run setup()"
    return
  end
  vim.health.info(vim.inspect(devicons._get_user_opts()))

  report_icons({ [""] = devicons.get_default_icon() }, "Default")
  local overrides = devicons._get_overrides()
  if next(overrides) then
    report_icons(overrides, "Overrides")
  end
  report_icons(devicons.get_icons_by_filename(), "By File Name")
  report_icons(devicons.get_icons_by_extension(), "By File Extension")
  report_icons(devicons.get_icons_by_operating_system(), "By Operating System")
  report_icons(devicons.get_icons_by_desktop_environment(), "By Desktop Environment")
  report_icons(devicons.get_icons_by_window_manager(), "By Window Manager")

  highlight_report()
end

return M
