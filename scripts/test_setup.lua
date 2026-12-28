local devicons = require "nvim-web-devicons"

local function yaml_icon()
  return devicons.get_icon("foo.yaml", "yaml")
end

-- setup called without arguments first (e.g. by another plugin) must not
-- block a later setup call carrying user overrides
devicons.setup()
assert(yaml_icon() ~= "Y", "no override must be present before the user setup")

devicons.setup {
  override_by_extension = {
    yaml = { icon = "Y", color = "#123456", cterm_color = "25", name = "CustomYaml" },
  },
}
assert(yaml_icon() == "Y", "override from the second setup must be applied")

-- a further setup call without arguments must not drop previously applied overrides
devicons.setup()
assert(yaml_icon() == "Y", "override must survive a later setup without arguments")

-- a later setup replaces the override table for the same option and refreshes the icons
devicons.setup {
  override_by_extension = {
    json = { icon = "J", color = "#654321", cterm_color = "94", name = "CustomJson" },
  },
}
assert(devicons.get_icon("foo.json", "json") == "J", "new override must be applied")
assert(yaml_icon() ~= "Y", "replaced override table must no longer apply the yaml override")

print "setup re-initialisation tests passed"
