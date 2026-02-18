local WATER_PER_SECOND = 100.0 -- Same as watering can
-- local tickcount = 0

function debugPrint(...)
    print(...)
end

Hook.Add('sprinkle', 'onSprinkle', function (effect, deltaTime, sprinklerItem, targets, worldPosition, element)
    -- tickcount = tickcount + 1
    -- debugPrint('Tick count: ' .. tickcount .. ' Seconds: ' .. math.floor(tickcount / 60) .. ' Time: ' .. os.date("%X") .. ' DeltaTime: ' .. deltaTime)

    if sprinklerItem.Submarine == nil then
        -- debugPrint('Sprinkler is not in a submarine')
        return
    end

    local holdable = sprinklerItem.GetComponentString('Holdable')
    if holdable == nil then
        -- debugPrint('Sprinkler is not holdable')
        return
    end

    if not holdable.IsAttached then
        -- debugPrint('Sprinkler is not attached')
        return
    end

    for _, target in pairs(targets) do
        -- debugPrint('Target: ' .. target.Name .. ' isItem: ' .. (target.GetType() == Item and 'true' or 'false'))

        local targetItem = target.GetType() == Item and target or nil
        local holdable = targetItem and targetItem.GetComponentString('Holdable')
        local planter = targetItem and targetItem.GetComponentString('Planter')

        if (planter == nil) then
            -- debugPrint('Target is not planter')
        elseif (holdable == nil) then
            -- debugPrint('Target is not holdable')
        elseif target.Submarine ~= sprinklerItem.Submarine then
            -- debugPrint(target.Name .. ' is not in same submarine')
        elseif holdable and not holdable.IsAttached then
            -- debugPrint(target.Name .. ' is not attached')
        elseif cachedHasWall(sprinklerItem, target) then
            -- debugPrint('Wall in the way of ' .. target.Name)
        else
            local waterAmount = WATER_PER_SECOND * deltaTime

            -- debugPrint('Seed count: ' .. 0)
            
            for _, seed in ipairs(planter.GrowableSeeds) do
                if (seed == nil) then
                    -- debugPrint('seed is nil')
                elseif (seed.Decayed) then
                    -- debugPrint('seed is decayed')
                else
                    -- if (seed.Health > seed.MaxWater * 0.9) then
                    --     debugPrint('will set water to 50% for testing')
                    --     seed.Health = seed.MaxWater * 0.5
                    -- end

                    -- debugPrint('deltaTime: ' .. deltaTime)
                    -- debugPrint('watering seed by:' .. waterAmount)
                    -- debugPrint('seed max water: ' .. seed.MaxWater)

                    -- debugPrint('old seed health: ' .. seed.Health)
                    seed.Health = math.min(seed.Health + waterAmount, seed.MaxWater)
                    -- debugPrint('new seed health: ' .. seed.Health)
                end
            end
        end
    end
end)

Hook.Add('signalReceived.plantsprinkler', function(signal, connection)
    local itemComponent = signal.source.GetComponentString('ItemComponent')

    if (connection.Name == 'set_state') then
        local newIsActive = signal.value ~= '0'
        itemComponent.IsActive = newIsActive
    elseif (connection.Name == 'toggle') then
        itemComponent.IsActive = not signal.source.IsActive
    end
end)

local hasWallCache = {}

function cachedHasWall(sprinklerItem, planterItem)
    if (sprinklerItem == nil or planterItem == nil) then
        return false
    end
    
    local cacheid = sprinklerItem.ID .. planterItem.ID
    local cached = hasWallCache[cacheid]

    if (
        cached ~= nil
        and sprinklerItem.SimPosition == cached.sprinklerPos
        and planterItem.SimPosition == cached.planterPos
    ) then
        return cached.hasWall
    else
        local wall = sprinklerItem.Submarine.PickBody(
            sprinklerItem.SimPosition, 
            planterItem.SimPosition, 
            nil, 
            Physics.CollisionWall
        ) or sprinklerItem.Submarine.PickBody(
            sprinklerItem.SimPosition, 
            planterItem.SimPosition, 
            nil, 
            Physics.CollisionItemBlocking
        )
        local hasWall = wall ~= nil

        hasWallCache[cacheid] = {
            sprinklerPos = sprinklerItem.SimPosition,
            planterPos = planterItem.SimPosition,
            hasWall = hasWall
        }

        return hasWall
    end
end

-- local sprinklerItems = {}

-- if (Game.RoundStarted) then
--     for _, item in ipairs(Item.ItemList) do
--         if (item.Name == "Plant Sprinkler") then
--             debugPrint('Found sprinkler: ' .. item.ID)
--             table.insert(sprinklerItems, item)
--         end
--     end
-- end

-- local lastPrintTime = os.time()
-- Hook.Add('think', 'debug_sprinkler', function()
--     local currentTime = os.time()
--     if (currentTime - lastPrintTime < 1) then
--         return
--     end
--     -- debugPrint('current time: ' .. currentTime)
--     lastPrintTime = currentTime
    
--     for _, item in ipairs(sprinklerItems) do
--         debugPrint('id: ' .. item.ID)
--         local powered = item.GetComponentString('Powered')
--         local itemComponent = item.GetComponentString('ItemComponent')

--         if (powered ~= nil) then
--             local voltage = powered.Voltage
--             debugPrint('voltage: ' .. voltage)
--         end

--         if (itemComponent ~= nil) then
--             local isactive = itemComponent.IsActive
--             debugPrint('isactive: ' .. tostring(isactive))
--         end
--     end
-- end)
