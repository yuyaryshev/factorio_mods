local function change(name, amount, time, ingredients)
    local recipe = data.raw.recipe[name]
    if not recipe then return end
    local matched = false
    for _, product in ipairs(recipe.results or {}) do
        if product.name == name then
            product.amount = amount or product.amount * 2
            matched = true
        end
    end
    if not matched then return end
    recipe.energy_required = (recipe.energy_required or 0.5) * time
    recipe.ingredients = {}
    for _, pair in ipairs(ingredients) do
        table.insert(recipe.ingredients, {type = pair[1] == "water" and "fluid" or "item",
            name = pair[1], amount = pair[2]})
    end
end

if settings.startup["lo-weapons-magazines"].value then
    change("firearm-magazine", 5, 5, {{"iron-plate",1},{"coal",8}})
    change("piercing-rounds-magazine", 5, 5, {{"firearm-magazine",3},{"steel-plate",1},{"copper-plate",3}})
end

if settings.startup["lo-weapons-shotgun"].value then
    change("shotgun-shell", 200, 10, {{"copper-plate",1},{"iron-plate",1},{"coal",25}})
    change("piercing-shotgun-shell", 10, 10, {{"shotgun-shell",20},{"copper-plate",5},{"steel-plate",2}})
end

if settings.startup["lo-weapons-shells"].value then
    change("cannon-shell", 200, 10, {{"steel-plate",2},{"plastic-bar",10},{"explosives",10}})
    change("explosive-cannon-shell", 200, 10, {{"steel-plate",3},{"plastic-bar",10},{"explosives",20}})
end

if settings.startup["lo-weapons-explosives"].value then
    change("explosives", nil, 2, {{"sulfur",1},{"coal",3},{"water",20}})
end

if settings.startup["lo-weapons-grenades"].value then
    change("grenade", 5, 1, {{"iron-plate",1},{"coal",10}})
    change("cluster-grenade", 10, 1, {{"grenade",10},{"explosives",1},{"steel-plate",1}})
end

if settings.startup["lo-weapons-science"].value then
    for _, input in pairs(data.raw.recipe["military-science-pack"].ingredients) do
        if input.name == "gun-turret" then input.name, input.amount = "stone-wall", 2 end
        if input.name == "grenade" then input.amount = 5 end
    end
end



