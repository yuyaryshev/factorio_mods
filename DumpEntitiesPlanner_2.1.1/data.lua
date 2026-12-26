local icon = "__DumpEntitiesPlanner__/graphics/icons/dump-entities-planner.png"
local function selection(color)
    return {border_color = color, mode = {"any-entity", "same-force"},
            cursor_box_type = "entity"}
end

data:extend({
    {
        type = "selection-tool", name = "dump-entities-planner", icon = icon, icon_size = 32,
        flags = {"only-in-cursor", "spawnable", "not-stackable"},
        subgroup = "tool", order = "c[automated-construction]-z", stack_size = 1,
        select = selection({0, 0.5, 1}), alt_select = selection({1, 0, 0})
    },
    {
        type = "shortcut", name = "dump-entities-planner", action = "spawn-item",
        small_icon = icon, small_icon_size = 32,
        item_to_spawn = "dump-entities-planner", icon = icon, icon_size = 32,
        localised_name = {"item-name.dump-entities-planner"}
    }
})
