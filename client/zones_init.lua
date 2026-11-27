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
    local locations = ps.callback('sh_metaldetect:server:getLocations')

    if not locations then
        return
    end

    for id, shop in pairs(locations.shop or {}) do
        drawBlip(shop.blip, shop.loc)

        ps.requestModel(shop.ped)
        local ped = CreatePed(4, shop.ped, shop.loc.x, shop.loc.y, shop.loc.z - 1.0, shop.loc.w, false, true)
        SetEntityInvincible(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        FreezeEntityPosition(ped, true)
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_STAND_IMPATIENT", 0, true)

        exports.ox_target:addLocalEntity(ped, {
            {
                name = 'sh_buy_detector',
                label = ps.lang('Targets.shops.targ1.label', Config.PriceForDetector),
                icon = ps.lang('Targets.shops.targ1.icon'),
                onSelect = function()
                    local choice = ps.input(ps.lang('Targets.shops.targ1.input.header'), {
                        { type = 'select', options = {
                            { label = ps.lang('Info.cash'), value = 'cash' },
                            { label = ps.lang('Info.bank'), value = 'bank' },
                        }, title = ps.lang('Targets.shops.targ1.input.title'), required = true },
                    })
                    if not choice or not choice[1] then return end
                    TriggerServerEvent('sh_metaldetect:server:buy', id, choice[1])
                end
            },
            {
                name = 'sh_sell_loot',
                label = ps.lang('Targets.shops.targ2.label'),
                icon = ps.lang('Targets.shops.targ2.icon'),
                onSelect = function()
                    local sell = ps.callback('sh_metaldetect:server:getSellPrices', id)
                    if not sell then return end
                    local menu = {
                        {
                            title = ps.lang('Targets.shops.targ2.sellAll'),
                            onSelect = function()
                                TriggerServerEvent('sh_metaldetect:server:sell', id, 'all')
                            end
                        }
                    }
                    for item, price in pairs(sell) do
                        if ps.hasItem(item) then
                            menu[#menu + 1] = {
                                title = ps.getLabel(item),
                                description = ps.lang('Targets.shops.targ2.menuDescription', price),
                                icon = ps.getImage(item),
                                onSelect = function()
                                    TriggerServerEvent('sh_metaldetect:server:sell', id, item)
                                end
                            }
                        end
                    end
                    ps.menu(ps.lang('Targets.shops.targ2.header'), ps.lang('Targets.shops.targ2.header'), menu)
                end
            }
        })
    end
end)
