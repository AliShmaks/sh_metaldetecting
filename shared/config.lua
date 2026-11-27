Config = {}

Config.PriceForDetector = 500
Config.ShowDrawText = true

-- Weighted search duration in seconds: 7 seconds is the most common.
-- 5, 6, 7, 7, 7, 7, 8, 9, 10 = 7 seconds occurs 4/9 of the time.
Config.SearchDurationWeights = { 5, 6, 7, 7, 7, 7, 8, 9, 10 }

Config.RareChance = 30
Config.DigDuration = 8000

Config.SearchZone = {
    center = vector3(-1465.0, -1275.0, 3.0),
    radius = 60.0,
}

Config.AllowedGrounds = {
    1288448767, 1333033863, -1942898710, -1595148316,
    587194674, 509508168, -1286696947, 510490462,
    1144315879, -461750719, 2128369009, 951832588,
    -1885547121,
}

Config.Loot = {
    rare = {
        'goldchain',
        'rolex',
        'diamond_ring',
        '10kgoldchain',
    },
    common = {
        'metalscrap', 'metalscrap', 'metalscrap',
        'metalscrap', 'metalscrap', 'metalscrap',
        'metalscrap', 'goldchain', 'rolex',
    },
}

Config.SellPrices = {
    metalscrap = 25,
    goldchain = 500,
    rolex = 1200,
    diamond_ring = 1500,
    ['10kgoldchain'] = 2000,
}

Config.MinigameType = 'ox'
Config.Minigames = {
    ox = { 'easy', 'easy' },
}

Config.Shop = {
    [1] = {
        loc = vector4(-1113.45, -1689.03, 4.38, 150.53),
        ped = 'ig_priest',
        blip = { sprite = 617, color = 5, scale = 0.7, name = "SH Metal Detector Shop", enabled = true },
    },
}
