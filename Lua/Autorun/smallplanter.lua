function debugPrint(...)
    print(...)
end

Hook.Add('outputWaterLevelPercent', 'outputWaterLevelPercent', function (effect, deltaTime, planterItem, targets, worldPosition, element)
    -- debugPrint('outputWaterLevelPercent')
    local planter = planterItem and planterItem.GetComponentString('Planter')
    -- debugPrint('has planter: ' .. ((planter ~= nil) and 'yes' or 'no'))

    for _, seed in ipairs(planter.GrowableSeeds) do
        if (seed == nil) then
            -- debugPrint('seed is nil')
        elseif (seed.Decayed) then
            -- debugPrint('seed is decayed')
        else
            local pct = math.floor(seed.Health / seed.MaxWater * 100)
            -- debugPrint('seed health: ' .. seed.Health .. ' max water: ' .. seed.MaxWater .. ' pct: ' .. pct)
            planterItem.SendSignal(pct or 0, 'water_level_percent')
            break
        end
    end
end)
