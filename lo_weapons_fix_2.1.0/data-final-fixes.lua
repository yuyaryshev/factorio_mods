local function attack(kind, name)
  local prototype = data.raw[kind][name]
  if not prototype then return end
  if kind == "gun" then return prototype.attack_parameters end
  local action = prototype.capsule_action
  return action and action.attack_parameters
end

if settings.startup["lo-weapons-tank-cannon"].value then
  local cannon = attack("gun", "tank-cannon")
  if cannon then cannon.cooldown, cannon.range = 20, 35 end
  for name, range in pairs({
    ["cannon-shell"] = 50, ["explosive-cannon-shell"] = 50,
    ["uranium-cannon-shell"] = 70, ["explosive-uranium-cannon-shell"] = 70
  }) do
    local shell = data.raw.ammo[name]
    local action = shell and shell.ammo_type and shell.ammo_type.action
    local delivery = action and action.action_delivery
    if delivery and delivery.type == "projectile" then delivery.max_range = range end
  end
end

if settings.startup["lo-weapons-flamethrower"].value then
  local flame = attack("gun", "tank-flamethrower")
  if flame then
    flame.min_range, flame.range = 0, 15
    flame.gun_barrel_length, flame.projectile_creation_distance = 0.3, 0.3
  end
end

if settings.startup["lo-weapons-throw"].value then
  local grenade = attack("capsule", "grenade")
  if grenade then grenade.cooldown, grenade.range = 20, 25 end
  local cluster = attack("capsule", "cluster-grenade")
  if cluster then cluster.cooldown, cluster.range = 40, 30 end
end
