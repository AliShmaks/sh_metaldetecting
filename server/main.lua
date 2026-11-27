ps = exports.ps_lib:init()
ps.loadLangs('uwu')

local activeSearches = {}


local function isAllowedGround(groundHash)
    for _, hash in ipairs(Config.AllowedGrounds) do
        if hash == groundHash then return true end
    end
    return false
end

local function isInsideSearchZone(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    local coords = GetEntityCoords(ped)
    return #(coords - Config.SearchZone.center) <= Config.SearchZone.radius
end

local function getRandomSearchDuration()
    local weights = Config.SearchDurationWeights
    return weights[math.random(1, #weights)]
end



ps.registerCallback('sh_metaldetect:server:getLocations', function(source)
    return { shop = Config.Shop }
end)

ps.registerCallback('sh_metaldetect:server:getSellPrices', function(source, shopId)
    if not Config.Shop[shopId] then return nil end
    if not ps.checkDistance(source, Config.Shop[shopId].loc, 5.0) then return nil end
    return Config.SellPrices
end)

exports('metaldetector', function(event, item, inventory)
    if event ~= 'usingItem' or not item or item.name ~= 'metaldetector' then return end

    local src = inventory and inventory.id
    if not src or src <= 0 then return end

    if activeSearches[src] then
        ps.notify(src, ps.lang('Fails.alreadyDetecting'), 'error')
        return
    end

   

    local duration = getRandomSearchDuration()
    activeSearches[src] = {
        startedAt = GetGameTimer(),
        duration = duration,
        rewarded = false,
    }

    TriggerClientEvent('sh_metaldetect:client:start', src, duration)
end)

RegisterNetEvent('sh_metaldetect:server:stop', function()
    local src = source
    activeSearches[src] = nil
    TriggerClientEvent('sh_metaldetect:client:stop', src)
end)

RegisterNetEvent('sh_metaldetect:server:loot', function(groundHash)
    local src = source
    local session = activeSearches[src]
    if not session or session.rewarded then return end

    local elapsed = (GetGameTimer() - session.startedAt) / 1000
    if elapsed < session.duration then return end
    if not isInsideSearchZone(src) then return end
    if not isAllowedGround(groundHash) then return end

    session.rewarded = true

    local lootPool
    if math.random(1, 100) <= Config.RareChance then
        lootPool = Config.Loot.rare
    else
        lootPool = Config.Loot.common
    end

    if type(lootPool) ~= 'table' or #lootPool == 0 then
        activeSearches[src] = nil
        return
    end

    local itemName = lootPool[math.random(1, #lootPool)]
    local added = exports.ox_inventory:AddItem(src, itemName, 2)

  if not added then
    ps.notify(src, 'Inventory full! Could not add ' .. tostring(itemName), 'error')
end

    activeSearches[src] = nil
end)

RegisterNetEvent('sh_metaldetect:server:sell', function(shopId, itemName)
    local src = source
    local shop = Config.Shop[shopId]
    if not shop or not ps.checkDistance(src, shop.loc, 5.0) then return end

    local sellAll = itemName == 'all'
    if not sellAll and not Config.SellPrices[itemName] then return end

    local total, soldCount = 0, 0
    for name, price in pairs(Config.SellPrices) do
        if sellAll or name == itemName then
            local count = exports.ox_inventory:Search(src, 'count', name) or 0
            if count > 0 then
                local removed = exports.ox_inventory:RemoveItem(src, name, count)
                if removed then
                    total = total + (count * price)
                    soldCount = soldCount + count
                end
            end
        end
    end

    if soldCount == 0 then
        ps.notify(src, ps.lang('Fails.noItems', tostring(itemName)), 'error')
        return
    end

    ps.addMoney(src, 'cash', total)
    ps.notify(src, ps.lang('Success.sold', soldCount, total), 'success')
end)

RegisterNetEvent('sh_metaldetect:server:buy', function(shopId, payType)
    local src = source
    local shop = Config.Shop[shopId]
    if not shop or not ps.checkDistance(src, shop.loc, 5.0) then return end
    if payType ~= 'cash' and payType ~= 'bank' then return end

    if not ps.removeMoney(src, payType, Config.PriceForDetector) then
        ps.notify(src, ps.lang('Fails.broke'), 'error')
        return
    end

    local added = exports.ox_inventory:AddItem(src, 'metaldetector', 1)
    if added then
        ps.notify(src, 'You bought a Metal Detector!', 'success')
    else
        ps.addMoney(src, payType, Config.PriceForDetector)
        ps.notify(src, 'Failed to give item - money refunded', 'error')
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    activeSearches[src] = nil

end)
