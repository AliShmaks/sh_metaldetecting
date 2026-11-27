ps = exports.ps_lib:init()
ps.loadLangs('uwu')

local Scanner = require 'client.detector'
local Zones = require 'client.zones'
local Dig = require 'client.dig'

RegisterNetEvent('sh_metaldetect:client:start', function(searchTime)
    if IsPedInAnyVehicle(PlayerPedId(), false) then
        ps.notify(ps.lang('Fails.inVehicle'), 'error')
        TriggerServerEvent('sh_metaldetect:server:stop')
        return
    end

    if Scanner.IsActive() then
        ps.notify(ps.lang('Fails.alreadyDetecting'), 'error')
        TriggerServerEvent('sh_metaldetect:server:stop')
        return
    end

    searchTime = tonumber(searchTime) or 7
    searchTime = math.max(5, math.min(10, math.floor(searchTime)))

    Scanner.Spawn()
    local remaining = searchTime
    local foundGround = nil

    while remaining > 0 and Scanner.IsActive() do
        local allowed, ground = Zones.IsAllowedGround()
        Zones.ShowGroundStatus(allowed)

        if allowed then
            foundGround = ground
        end

        Wait(1000)
        remaining = remaining - 1

        if not Scanner.IsActive() or not Scanner.GetObject() or IsPedInAnyVehicle(PlayerPedId(), false) then
            Scanner.Destroy()
            TriggerServerEvent('sh_metaldetect:server:stop')
            return
        end
    end

    if not Scanner.IsActive() then return end

    if foundGround then
        PlaySound(-1, "Lose_1st", "GTAO_FM_Events_Soundset", 0, 0, 1)
        ps.notify(ps.lang('Success.foundSomething'), 'success')
        Wait(1000)
        Dig.Start(foundGround)
    else
        ps.notify(ps.lang('Fails.noFind'), 'error')
        Scanner.Destroy()
        TriggerServerEvent('sh_metaldetect:server:stop')
    end
end)

RegisterNetEvent('sh_metaldetect:client:stop', function()
    Scanner.Destroy()
    Zones.HideText()
end)
