local icon = "__PowerIsolate__/graphics/icons/isolate-planner.png"
local function selection(color)
    return {border_color = color, mode = {"any-entity", "same-force"},
            entity_type_filters = {"electric-pole"}, cursor_box_type = "entity"}
end

data:extend({
    {type = "custom-input", name = "powerisolate-lock-electric-network", key_sequence = "L"},
    {
        type = "selection-tool", name = "isolate-planner", icon = icon, icon_size = 32,
        flags = {"only-in-cursor", "spawnable", "not-stackable"},
        subgroup = "tool", order = "c[automated-construction]-z", stack_size = 1,
        select = selection({0, 0.5, 1}), alt_select = selection({1, 0, 0})
    },
    {
        type = "shortcut", name = "isolate-planner", action = "spawn-item",
        small_icon = icon, small_icon_size = 32,
        item_to_spawn = "isolate-planner", icon = icon, icon_size = 32,
        localised_name = {"item-name.isolate-planner"}
    }
})
