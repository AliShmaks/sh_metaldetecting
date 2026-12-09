
local activeSearches = {}

local function Notify(src, message, notifyType)
    TriggerClientEvent('ox_lib:notify', src, {
        description = message,
        type = notifyType or 'inform'
    })
end

local function isAllowedGround(groundHash)
    for _, hash in ipairs(Config.AllowedGrounds) do
        if hash == groundHash then
            return true
        end
    end
    return false
end

local function isInsideSearchZone(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end

    local coords = GetEntityCoords(ped)
    return #(coords - Config.SearchZone.center) <= Config.SearchZone.radius
end
local function isNearShop(src, shopId)
    local shop = Config.Shop[shopId]
    if not shop then return false end

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end

    local coords = GetEntityCoords(ped)
    local shopCoords = vector3(shop.loc.x, shop.loc.y, shop.loc.z)

    return #(coords - shopCoords) <= 5.0
end

local function getRandomSearchDuration()
    local weights = Config.SearchDurationWeights
    return weights[math.random(1, #weights)]
end

-- Callbacks

lib.callback.register('sh_metaldetect:server:getLocations', function(source)
    return {
        shop = Config.Shop
    }
end)

lib.callback.register('sh_metaldetect:server:getSellPrices', function(source, shopId)
    if not isNearShop(source, shopId) then return nil end

    return Config.SellPrices
end)

-- Metal detector item

exports('metaldetector', function(event, item, inventory)
    if event ~= 'usingItem' or not item or item.name ~= 'metaldetector' then
        return
    end

    local src = inventory and inventory.id
    if not src or src <= 0 then return end

    if activeSearches[src] then
        Notify(src, 'You are already using a metal detector.', 'error')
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

-- Stop searching

RegisterNetEvent('sh_metaldetect:server:stop', function()
    local src = source

    activeSearches[src] = nil

    TriggerClientEvent('sh_metaldetect:client:stop', src)
end)

-- Give loot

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
        Notify(src, 'Inventory full! Could not add ' .. tostring(itemName), 'error')
    else
        Notify(src, 'You found ' .. tostring(itemName) .. '!', 'success')
    end

    activeSearches[src] = nil
end)

-- Sell items

-- Sell items

RegisterNetEvent('sh_metaldetect:server:sell', function(shopId, itemName)
    local src = source

    if not isNearShop(src, shopId) then return end

    local sellAll = itemName == 'all'

    if not sellAll and not Config.SellPrices[itemName] then return end

    local total, soldCount = 0, 0
    local removedItems = {}

    for name, price in pairs(Config.SellPrices) do
        if sellAll or name == itemName then
            local count = exports.ox_inventory:Search(src, 'count', name) or 0

            if count > 0 then
                local removed = exports.ox_inventory:RemoveItem(src, name, count)

                if removed then
                    removedItems[#removedItems + 1] = {
                        name = name,
                        count = count
                    }

                    total = total + (count * price)
                    soldCount = soldCount + count
                end
            end
        end
    end

    if soldCount == 0 then
        Notify(src, 'You do not have any items to sell.', 'error')
        return
    end

    local paid = exports.qbx_core:AddMoney(
        src,
        'cash',
        total,
        'metal-detector-sale'
    )

    if not paid then
        for _, item in ipairs(removedItems) do
            local restored = exports.ox_inventory:AddItem(src, item.name, item.count)

            if not restored then
                print(('[SH Metal Detecting] WARNING: Could not restore %s x%s to player %s after failed sale.')
                    :format(item.name, item.count, src))
            end
        end

        Notify(src, 'Payment failed. Your items have been returned where possible.', 'error')
        return
    end

    Notify(src, ('Sold %s items for $%s.'):format(soldCount, total), 'success')
end)

-- Buy metal detector

RegisterNetEvent('sh_metaldetect:server:buy', function(shopId, payType)
    local src = source

    if not isNearShop(src, shopId) then return end

    if payType ~= 'cash' and payType ~= 'bank' then return end

    local price = Config.PriceForDetector

    if not exports.qbx_core:RemoveMoney(src, payType, price, 'metal-detector-purchase') then
        Notify(src, 'You do not have enough money.', 'error')
        return
    end

    local added = exports.ox_inventory:AddItem(src, 'metaldetector', 1)

    if added then
        Notify(src, 'You bought a Metal Detector!', 'success')
    else
        exports.qbx_core:AddMoney(src, payType, price, 'metal-detector-refund')
        Notify(src, 'Failed to give item. Your money has been refunded.', 'error')
    end
end)

-- Cleanup

AddEventHandler('playerDropped', function()
    local src = source
    activeSearches[src] = nil
end)
