function refuel(train, threshold)
    for _, group in pairs(train.locomotives) do
        for _, loco in pairs(group) do
            local fuel = loco.get_fuel_inventory()
            if fuel and #fuel > 0 then
                local stacks = 0
                for _, item in pairs(fuel.get_contents()) do
                    stacks = stacks + item.count / prototypes.item[item.name].stack_size
                end
                if stacks / #fuel < threshold then
                    addScheduleNext(train, "Refuel")
                    return
                end
            end
        end
    end
end
