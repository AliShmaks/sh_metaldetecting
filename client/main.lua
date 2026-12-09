
local Scanner = require 'client.detector'
local Zones = require 'client.zones'
local Dig = require 'client.dig'

local function Notify(message, notifyType)
    lib.notify({
        description = message,
        type = notifyType or 'inform'
    })
end

RegisterNetEvent('sh_metaldetect:client:start', function(searchTime)
    if IsPedInAnyVehicle(PlayerPedId(), false) then
        Notify('You cannot use the metal detector inside a vehicle.', 'error')
        TriggerServerEvent('sh_metaldetect:server:stop')
        return
    end

    if Scanner.IsActive() then
        Notify('You are already using a metal detector.', 'error')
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
else
    foundGround = nil
end

        Wait(1000)
        remaining = remaining - 1

        if not Scanner.IsActive()
            or not Scanner.GetObject()
            or IsPedInAnyVehicle(PlayerPedId(), false) then

            Scanner.Destroy()
            TriggerServerEvent('sh_metaldetect:server:stop')
            return
        end
    end

    if not Scanner.IsActive() then return end

    if foundGround then
        PlaySound(-1, "Lose_1st", "GTAO_FM_Events_Soundset", 0, 0, 1)
        Notify('You found something!', 'success')

        Wait(1000)
        Dig.Start(foundGround)
    else
        Notify('You did not find anything.', 'error')
        Scanner.Destroy()
        TriggerServerEvent('sh_metaldetect:server:stop')
    end
end)

RegisterNetEvent('sh_metaldetect:client:stop', function()
    Scanner.Destroy()
    Zones.HideText()
end)
