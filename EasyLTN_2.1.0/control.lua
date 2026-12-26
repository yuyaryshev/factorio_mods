local settings_clean_inserters
local settings_auto_refuel
local settings_clear_liquids
local settings_cargo_filters
local settings_trash_stations
local settings_main_switch
local settings_block_stations

function lo_dbg_print(msg)
	game.players[1].print(msg)
end


function dbg_str(state)
if state == defines.train_state.on_the_path            then return 'on_the_path' end
if state == defines.train_state.path_lost              then return 'path_lost' end
if state == defines.train_state.no_schedule            then return 'no_schedule' end
if state == defines.train_state.no_path                then return 'no_path' end
if state == defines.train_state.arrive_signal          then return 'arrive_signal' end
if state == defines.train_state.wait_signal            then return 'wait_signal' end
if state == defines.train_state.arrive_station         then return 'arrive_station' end
if state == defines.train_state.wait_station           then return 'wait_station' end
if state == defines.train_state.manual_control_stop    then return 'manual_control_stop' end
if state == defines.train_state.manual_control         then return 'manual_control' end
return 'nil'
end

function fluidsTotal(train)
	local summ = 0
	for k,v in pairs(train.get_fluid_contents()) do
	 	summ = summ + v
	end	
	return summ
end

function itemsTotal(train)
	local summ = 0
	for k,v in pairs(train.get_contents()) do
        summ = summ + v.count
	end	
	return summ
end

function IsLTNDepot(stationName)
	return stationName == "Depo"
end

function LTNDepotIsNext(train)
  if #train.schedule.records > 0 and train.schedule.current ~= nil then 
	if train.schedule.current < #train.schedule.records then
	  return IsLTNDepot(train.schedule.records[train.schedule.current+1].station)
	elseif train.schedule.current == #train.schedule.records then
	  return IsLTNDepot(train.schedule.records[1].station)
	end
  end
  return false
end

function LTNDepotIsCurrent(train)
	return 
			#train.schedule.records > 0 
		and train.schedule.current ~= nil 
		and IsLTNDepot(train.schedule.records[train.schedule.current].station)
end

function hasSchedule(train, stationName)
if train.schedule == nil then
	return false
end

local i
	for i = 1, #train.schedule.records do
		if train.schedule.records[i].station == stationName then
			return true
		end
	end
return false
end

function isLTNTrain(train)
	return hasSchedule(train,'Depo')
end

function currentStation(train)
	if #train.schedule.records == 0 then
		return nil
	end
	
	return train.schedule.records[train.schedule.current].station
end

function nextStation(train)
	if #train.schedule.records == 0 then
		return nil
	elseif #train.schedule.records == 1 then
		return train.schedule.records[1]
	end

	local n = train.schedule.current + 1
	if n >= #train.schedule.records then
		n = 1
	end
	return train.schedule.records[n].station
end

function prevStation(train)
	if #train.schedule.records == 0 then
		return nil
	elseif #train.schedule.records == 1 then
		return train.schedule.records[1]
	end

	local n = train.schedule.current - 1
	if n <= 0 then
		n = #train.schedule.records
	end
	return train.schedule.records[n].station
end

function basicScheduleRecord(stationName)
	return {station = stationName,	wait_conditions = {{type = "inactivity", compare_type = "and", ticks = 120 }}}
end


function addScheduleNext(train, new_record)
	if type(new_record) == "string" then
		new_record = basicScheduleRecord(new_record)
	end

	
	if not hasSchedule(train, new_record.station) then
		local new_schedule = 
			{
			current = train.schedule.current
			,records = {}
			}
			
		for i = 1, #train.schedule.records do
			table.insert(new_schedule.records, train.schedule.records[i])
			if train.schedule.current ~= nil and train.schedule.current == i then
				table.insert(new_schedule.records, new_record)
				----lo_dbg_print('Adding train station '..new_record.station)
			end
		end
		train.schedule = new_schedule
	end
end

function getDistance2(a,b)
	local x = a.position.x-b.position.x
	local y = a.position.y-b.position.y
	return x*x+y*y
end

function addScheduleCurrent(train, new_record)
	if type(new_record) == "string" then
		new_record = basicScheduleRecord(new_record)
	end

	
	if not hasSchedule(train, new_record.station) then
		local new_schedule = 
			{
			current = train.schedule.current
			,records = {}
			}
			
		for i = 1, #train.schedule.records do
			if train.schedule.current ~= nil and train.schedule.current == i then
				table.insert(new_schedule.records, new_record)
				----lo_dbg_print('Adding train station '..new_record.station)
			end
			table.insert(new_schedule.records, train.schedule.records[i])
		end
		train.schedule = new_schedule
	end
end

function blockTrainAndStation(train)
	train.manual_mode = true
	local station = train.station or prevStation(train)
	--lo_dbg_print('Blocked train='..train.id..', fluidsTotal(train)='..fluidsTotal(train)..', itemsTotal(train)='..itemsTotal(train)..', station='..(station and station.name or 'nil'))
	
	local firstLoco = train.front_stock
    local px = firstLoco.position.x
    local py = firstLoco.position.y
    local searchArea = {
            {
                px - 15,
                py - 15
            },
            {
                px + 15,
                py + 15
            }
        }
		
	if not station then
		local stations = firstLoco.surface.find_entities_filtered{area=searchArea, type = "train-stop"}
		for _, entity in ipairs(stations) do
			--lo_dbg_print('Blocked train='..train.id..' - near station '..entity.backer_name..'!')
		end
	end
	
	if not prototypes.entity["switchbutton"] then return end
	local blockers0 = firstLoco.surface.find_entities_filtered{area=searchArea, type = "constant-combinator", name="switchbutton"}
	if #blockers0 <= 0 then 
		--lo_dbg_print('Blocked train='..train.id..' - no blocker found on station!')
		return 
	end
	
	-- Filter entities, keep only relevant switches
	local blockers = {}	
	for _, entity in ipairs(blockers0) do
        local control = entity.get_control_behavior()
        for _, section in pairs(control and control.sections or {}) do
            for _, filter in pairs(section.filters) do
                if filter.value and filter.value.name == "easyltn-block" then
                    blockers[#blockers+1] = entity
                    break
                end
            end
        end
    end
    local blocker = blockers[1]
    if not blocker then return end
	if #blockers > 1 then
		local blocker_d2 = 100000000
		for _, entity in ipairs(blockers) do
			local d2 = getDistance2(entity, firstLoco)
			if blocker_d2 > d2 then
				blocker_d2 = d2
				blocker = entity
			end
		end
	end
	
	local control = blocker.get_or_create_control_behavior()
	control.enabled = false
end

function printSchedule(train)
local i
	for i = 1, #train.schedule.records do
		if train.schedule.current ~= nil and train.schedule.current == i then
			--lo_dbg_print('sch => '..serpent.line(train.schedule.records[i].station))
		else
			--lo_dbg_print('sch    '..serpent.line(train.schedule.records[i].station))
		end
	end
end


function load_settings(event)
	settings_main_switch 		= settings.global["easy_ltn"].value or false
	settings_clean_inserters 	= settings.global["easy_ltn-clear-inserters"].value or false
	settings_auto_refuel		= settings.global["easy_ltn-auto-refuel"].value/100.0 or 0.0			-- double, percent
	settings_clear_liquids		= settings.global["easy_ltn-clear-liquids"].value or 0.0				-- double, max amount to clear
	settings_cargo_filters		= settings.global["easy_ltn-cargo-filters"].value or false			
	settings_trash_stations		= settings.global["easy_ltn-trash-station"].value or false
	settings_block_stations 	= settings.global["easy_ltn-block-stations"].value or false
end

require('trainInsertersPutBack')
require('setCargoFilters')
require('refuel')

load_settings()

script.on_event(defines.events.on_runtime_mod_setting_changed, load_settings)

function on_train_changed_state_func(event)
    local train = event.train
    if not settings_main_switch or not train.valid or not isLTNTrain(train) then return end

    if event.old_state == defines.train_state.wait_station then
        if settings_clean_inserters and next(train.get_contents()) then
            trainInsertersPutBack(train)
        end
        -- A fluid-only train has no item stacks, even with a full tank.
        local fluids = fluidsTotal(train)
        if fluids > 0 and fluids < settings_clear_liquids then
            train.clear_fluids_inside()
            fluids = 0
        end
        if LTNDepotIsCurrent(train) and fluids + itemsTotal(train) > 0.1 then
            if settings_block_stations then
                blockTrainAndStation(train)
            elseif settings_trash_stations then
                addScheduleCurrent(train, "Cleaner")
            end
        end
    elseif train.state == defines.train_state.wait_station then
        if settings_cargo_filters then setCargoFiltersOld(train) end
        if settings_auto_refuel > 0 then refuel(train, settings_auto_refuel) end
    end
end

script.on_event(defines.events.on_train_changed_state, function(event) 
	local status, err = pcall(on_train_changed_state_func, event)
	if not status then
		log("EasyLTN: " .. tostring(err))
	end
end)
