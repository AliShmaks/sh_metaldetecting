
local function drawBlip(data, coords)
    if not data or not data.enabled then return end

    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, data.sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, data.scale)
    SetBlipAsShortRange(blip, true)
    SetBlipColour(blip, data.color)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(data.name)
    EndTextCommandSetBlipName(blip)
end

CreateThread(function()
    local locations = lib.callback.await(
        'sh_metaldetect:server:getLocations',
        false
    )

    if not locations then return end

    for id, shop in pairs(locations.shop or {}) do
        drawBlip(shop.blip, shop.loc)

        lib.requestModel(shop.ped)

        local ped = CreatePed(
            4,
            shop.ped,
            shop.loc.x,
            shop.loc.y,
            shop.loc.z - 1.0,
            shop.loc.w,
            false,
            true
        )

        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        FreezeEntityPosition(ped, true)

        TaskStartScenarioInPlace(
            ped,
            "WORLD_HUMAN_STAND_IMPATIENT",
            0,
            true
        )

        SetModelAsNoLongerNeeded(shop.ped)

        exports.ox_target:addLocalEntity(ped, {
            {
                name = 'sh_buy_detector',
                label = ('Buy Metal Detector ($%s)'):format(Config.PriceForDetector),
                icon = 'fa-solid fa-cart-shopping',

                onSelect = function()
                    local choice = lib.inputDialog('Buy Metal Detector', {
                        {
                            type = 'select',
                            label = 'Payment Method',
                            options = {
                                { label = 'Cash', value = 'cash' },
                                { label = 'Bank', value = 'bank' },
                            },
                            required = true
                        }
                    })

                    if not choice or not choice[1] then return end

                    TriggerServerEvent('sh_metaldetect:server:buy', id, choice[1])
                end
            },
            {
                name = 'sh_sell_loot',
                label = 'Sell Collected Items',
                icon = 'fa-solid fa-sack-dollar',

                onSelect = function()
                    local sell = lib.callback.await(
                        'sh_metaldetect:server:getSellPrices',
                        false,
                        id
                    )

                    if not sell then return end

                    local menu = {
                        {
                            title = 'Sell All Items',
                            icon = 'fa-solid fa-money-bill-transfer',
                            onSelect = function()
                                TriggerServerEvent('sh_metaldetect:server:sell', id, 'all')
                            end
                        }
                    }

                    for item, price in pairs(sell) do
                        local count = exports.ox_inventory:Search('count', item) or 0

                        if count > 0 then
                            local itemData = exports.ox_inventory:Items(item)
                            local itemLabel = itemData and itemData.label or item

                            menu[#menu + 1] = {
                                title = itemLabel,
                                description = ('Owned: %s | Price: $%s each'):format(count, price),
                                icon = 'fa-solid fa-gem',
                                onSelect = function()
                                    TriggerServerEvent('sh_metaldetect:server:sell', id, item)
                                end
                            }
                        end
                    end

                    local menuId = 'sh_metaldetect_sell_' .. tostring(id)

                    lib.registerContext({
                        id = menuId,
                        title = 'Metal Detector Shop',
                        options = menu
                    })

                    lib.showContext(menuId)
                end
            }
        })
    end
end)
