local ids = defines.wire_connector_id

local function cut_boundary(pole, inside)
    local copper = pole.get_wire_connector(ids.pole_copper, false)
    if not copper then return end
    for _, link in pairs(copper.real_connections) do
        local other = link.target.owner
        if other.type == "electric-pole" and not inside(other) then
            copper.disconnect_from(link.target, defines.wire_origin.player)
        end
    end
end

script.on_event(defines.events.on_player_selected_area, function(event)
    if event.item ~= "isolate-planner" then return end
    local selected = {}
    for _, pole in pairs(event.entities) do selected[pole.unit_number] = true end
    for _, pole in pairs(event.entities) do
        cut_boundary(pole, function(other) return selected[other.unit_number] end)
    end
end)

script.on_event(defines.events.on_player_alt_selected_area, function(event)
    if event.item ~= "isolate-planner" then return end
    for _, pole in pairs(event.entities) do
        for _, id in pairs({ids.circuit_red, ids.circuit_green}) do
            local connector = pole.get_wire_connector(id, false)
            if connector then connector.disconnect_all(defines.wire_origin.player) end
        end
    end
end)

script.on_event("powerisolate-lock-electric-network", function(event)
    storage.locks = storage.locks or {}
    local player = game.get_player(event.player_index)
    local pole = player.selected
    if storage.locks[player.index] then
        storage.locks[player.index] = nil
        player.print("Unlocked electric network.")
    elseif pole and pole.type == "electric-pole" and pole.force == player.force then
        -- Track pole IDs: the network ID changes when a new pole joins two grids.
        local members = {[pole.unit_number] = true}
        local queue = {pole}
        while #queue > 0 do
            local current = table.remove(queue)
            local connector = current.get_wire_connector(ids.pole_copper, false)
            for _, link in pairs(connector and connector.real_connections or {}) do
                local other = link.target.owner
                if other.type == "electric-pole" and not members[other.unit_number] then
                    members[other.unit_number] = true
                    queue[#queue + 1] = other
                end
            end
        end
        storage.locks[player.index] = members
        player.print("Locked electric network.")
    else
        player.print("Select an electric pole to lock its network.")
    end
end)

script.on_event(defines.events.on_built_entity, function(event)
    local members = storage.locks and storage.locks[event.player_index]
    if not members then return end
    local pole = event.entity
    local connector = pole.get_wire_connector(ids.pole_copper, false)
    for _, link in pairs(connector and connector.real_connections or {}) do
        if members[link.target.owner.unit_number] then
            members[pole.unit_number] = true
            cut_boundary(pole, function(other) return members[other.unit_number] end)
            return
        end
    end
end, {{filter = "type", type = "electric-pole"}})

script.on_event(defines.events.on_player_removed, function(event)
    if storage.locks then storage.locks[event.player_index] = nil end
end)
