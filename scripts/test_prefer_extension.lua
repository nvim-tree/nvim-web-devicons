local devicons = require "nvim-web-devicons"

devicons.setup {
  override_by_extension = {
    yaml = { icon = "Y", color = "#123456", cterm_color = "25", name = "CustomYaml" },
    ["test.ts"] = { icon = "T", color = "#654321", cterm_color = "94", name = "CustomTestTs" },
  },
  prefer_extension = vim.env.DEVICONS_PREFER_EXTENSION == "1",
}

local enabled = vim.env.DEVICONS_PREFER_EXTENSION == "1"
for _, strict in ipairs { false, true } do
  local filename = devicons.get_icon("pnpm-lock.yaml", nil, { strict = strict, prefer_extension = false })
  assert(filename ~= "Y", "filename priority remains the default")
  assert(devicons.get_icon("pnpm-lock.yaml", nil, { strict = strict }) == (enabled and "Y" or filename))
  local opts = { strict = strict, prefer_extension = true }
  assert(devicons.get_icon("pnpm-lock.yaml", nil, opts) == "Y", "inferred extension must take precedence")
  assert(devicons.get_icon("pnpm-lock.yaml", "yaml", opts) == "Y", "explicit extension must take precedence")
  assert(devicons.get_icon("PNPM-LOCK.YAML", "yaml", opts) == "Y")
  local icon, color, cterm = devicons.get_icon_colors("pnpm-lock.yaml", nil, opts)
  assert(icon == "Y" and color == "#123456" and tonumber(cterm) == 25)
  assert(devicons.get_icon("component.test.ts", nil, opts) == "T", "compound extension takes precedence")
  assert(devicons.get_icon("Dockerfile", nil, opts) == devicons.get_icon("Dockerfile", nil, { strict = strict }))
  assert(
    devicons.get_icon("Dockerfile.unrecognized", nil, { strict = strict, prefix = true, prefer_extension = true })
      == devicons.get_icon("Dockerfile", nil, { strict = strict })
  )
  assert(
    devicons.get_icon("unknown.unrecognized", nil, { strict = strict, default = true, prefer_extension = true })
      == devicons.get_default_icon().icon
  )
  assert(devicons.get_icon("unknown.unrecognized", nil, opts) == nil)
end

devicons.refresh()
assert(devicons.get_icon("pnpm-lock.yaml", "yaml", { prefer_extension = true }) == "Y")
assert(devicons.get_icon_by_filetype "lua" ~= nil)
print "extension precedence tests passed"
