local Zones = {}
local currentText = ''

function Zones.InsideSearchZone()
    local coords = GetEntityCoords(PlayerPedId())
    return #(coords - Config.SearchZone.center) <= Config.SearchZone.radius
end

function Zones.GroundHash()
    local coords = GetEntityCoords(PlayerPedId())
    local handle = StartShapeTestCapsule(
        coords.x, coords.y, coords.z + 4,
        coords.x, coords.y, coords.z - 2.0,
        1, 1, PlayerPedId(), 7
    )
    local _, _, _, _, hash = GetShapeTestResultEx(handle)
    return hash
end

function Zones.IsAllowedGround()
    local hash = Zones.GroundHash()
    local allowed = false
    for _, v in ipairs(Config.AllowedGrounds) do
        if v == hash then allowed = true break end
    end
    if not Zones.InsideSearchZone() then allowed = false end
    return allowed, hash
end

function Zones.HideText()
    ps.hideText()
    currentText = ''
end

function Zones.ShowGroundStatus(allowed)
    if not Config.ShowDrawText then return end
    local msg = allowed and ps.lang('DrawText.success') or ps.lang('DrawText.fail')
    if msg ~= currentText then
        currentText = msg
        ps.drawText(msg)
    end
end

return Zones