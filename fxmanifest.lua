fx_version 'cerulean'
game 'gta5'

name 'zenith_bridge'
author 'Zenith Scripts'
description 'Universal framework bridge — unified API for ESX, QBCore, Qbox, ox_core, and standalone'
version '1.0.0'

-- Shared scripts load first (framework detection, config, utils)
shared_scripts {
    'config.lua',
    'shared/init.lua',
    'shared/utils.lua',
    'shared/locale.lua',
}

-- Client-side: entry point loads the correct framework adapter + modules
client_scripts {
    'client/main.lua',
    'client/framework/*.lua',
    'client/modules/*.lua',
    'client/helpers/*.lua',
}

-- Server-side: entry point loads the correct framework adapter + modules
server_scripts {
server_script 'server/sv_bridge.lua'
    'server/main.lua',
    'server/framework/*.lua',
    'server/modules/*.lua',
}

-- Provide bridge version and name for other resources
provide 'zenith_bridge'

lua54 'yes'
use_experimental_fxv2_oal 'yes'
