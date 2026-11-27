CreateThread(function()
    local x, y, z = Config.SearchZone.center.x, Config.SearchZone.center.y, Config.SearchZone.center.z
    local radius = Config.SearchZone.radius

    local radiusBlip = AddBlipForRadius(x, y, z, radius)
    SetBlipColour(radiusBlip, 3)
    SetBlipAlpha(radiusBlip, 100)

    local centerBlip = AddBlipForCoord(x, y, z)
    SetBlipSprite(centerBlip, 587)
    SetBlipDisplay(centerBlip, 4)
    SetBlipScale(centerBlip, 0.8)
    SetBlipColour(centerBlip, 3)
    SetBlipAsShortRange(centerBlip, false)

    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString('Metal Detecting - Materials Beach')
    EndTextCommandSetBlipName(centerBlip)
end)