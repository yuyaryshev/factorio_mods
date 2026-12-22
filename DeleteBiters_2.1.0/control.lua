local function clear_biters()
  if not settings.global["delete-biters-enabled"].value then return end
  for _, surface in pairs(game.surfaces) do
    for _, unit in pairs(surface.find_entities_filtered{force = "enemy", type = "unit"}) do
      if unit.valid then unit.destroy() end
    end
  end
end

script.on_nth_tick(5 * 60, clear_biters)
