local Scanner = require 'client.detector'
local Zones = require 'client.zones'

local Dig = {}

local DIG_ANIM_DICT = "amb@world_human_gardener_plant@male@base"
local DIG_ANIM_NAME = "base"

function Dig.Start(groundHash)
    Zones.HideText()

    if not minigame() then
        Scanner.Destroy()
        TriggerServerEvent('sh_metaldetect:server:stop')
        return false
    end

    Scanner.DestroyForDig()
    Wait(50)

    local ped = PlayerPedId()
    RequestAnimDict(DIG_ANIM_DICT)
    while not HasAnimDictLoaded(DIG_ANIM_DICT) do Wait(10) end
    TaskPlayAnim(ped, DIG_ANIM_DICT, DIG_ANIM_NAME, 8.0, -8.0, -1, 1, 0.0, false, false, false)

    Wait(500)
    Wait(Config.DigDuration)

    ClearPedTasksImmediately(ped)
    Wait(50)

    TriggerServerEvent('sh_metaldetect:server:loot', groundHash)
    TriggerServerEvent('sh_metaldetect:server:stop')
    Zones.HideText()
    return true
end

return Dig