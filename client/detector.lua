local Scanner = {}
local activeScanner = nil
local isScanning = false

local DETECTOR_MODEL = `bostra_detector`
local HOLD_ANIM_DICT = "mini@golfai"
local HOLD_ANIM_NAME = "wood_idle_a"
local HOLD_BONE = 57005
local ATTACH_OFFSETS = {
    x = 0.710, y = 0.080, z = 0.320,
    rx = 5.0, ry = -123.0, rz = 60.0,
}

function Scanner.IsActive()
    return isScanning
end

function Scanner.GetObject()
    return activeScanner
end

function Scanner.Spawn()
    local ped = PlayerPedId()

    RequestAnimDict(HOLD_ANIM_DICT)
    while not HasAnimDictLoaded(HOLD_ANIM_DICT) do Wait(10) end

    RequestModel(DETECTOR_MODEL)
    while not HasModelLoaded(DETECTOR_MODEL) do Wait(10) end

    local coords = GetEntityCoords(ped, true)
    activeScanner = CreateObject(DETECTOR_MODEL, coords.x, coords.y, coords.z, true, true, false)

    local bone = GetPedBoneIndex(ped, HOLD_BONE)
    local o = ATTACH_OFFSETS
    AttachEntityToEntity(activeScanner, ped, bone, o.x, o.y, o.z, o.rx, o.ry, o.rz, true, true, false, true, 1, true)

    TaskPlayAnim(ped, HOLD_ANIM_DICT, HOLD_ANIM_NAME, 8.0, -8.0, -1, 49, 0.0, false, false, false)
    Wait(100)

    isScanning = true
end

function Scanner.Destroy()
    if activeScanner and DoesEntityExist(activeScanner) then
        DetachEntity(activeScanner, true, true)
        DeleteObject(activeScanner)
    end
    activeScanner = nil
    isScanning = false
    local ped = PlayerPedId()
    if IsEntityPlayingAnim(ped, HOLD_ANIM_DICT, HOLD_ANIM_NAME, 3) then
        StopAnimTask(ped, HOLD_ANIM_DICT, HOLD_ANIM_NAME, 1.0)
    end
end

function Scanner.DestroyForDig()
    if activeScanner and DoesEntityExist(activeScanner) then
        DetachEntity(activeScanner, true, true)
        DeleteObject(activeScanner)
    end
    activeScanner = nil
    ClearPedTasksImmediately(PlayerPedId())
end

return Scanner