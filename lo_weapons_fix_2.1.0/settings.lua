local options = {
  "tank-cannon",
  "flamethrower",
  "throw",
  "magazines",
  "shotgun",
  "shells",
  "explosives",
  "grenades",
  "science",
}

for i, option in ipairs(options) do
  data:extend{{
    type = "bool-setting",
    name = "lo-weapons-" .. option,
    setting_type = "startup",
    default_value = true,
    order = tostring(i)
  }}
end
