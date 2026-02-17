Game.AddCommand('setallseedwater', 'e.g. setallseedwater 50', function (args)
   local pct = math.clamp(tonumber(args[1]) or 0, 0, 100) 
   local modifiedCount = 0
   
    for _, item in pairs(Item.ItemList) do
        -- debugPrint('Target: ' .. target.Name .. ' isItem: ' .. (target.GetType() == Item and 'true' or 'false'))

        local holdable = item and item.GetComponentString('Holdable')
        local planter = item and item.GetComponentString('Planter')

        if (planter == nil) then
            -- debugPrint('Target is not planter')
        elseif (holdable == nil) then
            -- debugPrint('Target is not holdable')
        elseif holdable and not holdable.IsAttached then
            -- debugPrint(target.Name .. ' is not attached')
        elseif cachedHasWall(sprinklerItem, item) then
            -- debugPrint('Wall in the way of ' .. target.Name)
        else
            for _, seed in ipairs(planter.GrowableSeeds) do
                if (seed == nil) then
                    -- debugPrint('seed is nil')
                elseif (seed.Decayed) then
                    -- debugPrint('seed is decayed')
                else
                    seed.Health = seed.MaxWater * pct * 0.01
                    modifiedCount = modifiedCount + 1
                end
            end
        end
    end

    debugPrint('Set ' .. modifiedCount .. ' seeds to ' .. pct .. '%')
end, nil, true)
