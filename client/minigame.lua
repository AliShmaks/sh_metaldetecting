function minigame()
    if Config.MinigameType == 'none' then
        return true
    end

    if Config.MinigameType == 'ox' then
        return lib.skillCheck(Config.Minigames.ox, { '1', '2', '3', '4' })
    end

    print('^1[SH Metal Detector] Unsupported minigame type: ' .. tostring(Config.MinigameType) .. '^7')
    return false
end
