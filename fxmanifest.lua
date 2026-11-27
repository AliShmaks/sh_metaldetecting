fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'sh_metaldetecting'
author 'SHARARAH'
description 'SH Metal Detector - standalone search, digging, loot and shop system'
version '1.1.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'client/blips.lua',
    'client/detector.lua',
    'client/dig.lua',
    'client/zones.lua',
    'client/main.lua',
    'client/zones_init.lua',
    'client/minigame.lua',
}

server_scripts {
    'server/main.lua',
}

files {
    'locales/uwu.lua',
    'stream/bostra_detector.ydr',
    'stream/bostra_detector.ytyp',
    'images/metaldetector.png',
}

data_file 'DLC_ITYP_REQUEST' 'stream/bostra_detector.ytyp'

dependencies {
    'ox_lib',
    'ox_inventory',
    'ox_target',
    'ps_lib',
}
