fx_version 'cerulean'
game 'gta5'

author 'HoRam'
description 'Community service'
version '1.2.0'

client_scripts {
    'settings/cl_settings.lua',
    'client/main.lua'
}
server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server/main.lua'
}
