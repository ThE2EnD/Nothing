fx_version 'bodacious'
game 'gta5'

description 'Gang XP System By ESX'
author 'ESX'

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'config.lua',
    'server/main.lua',
    'server/robbery.lua'
}

client_scripts {
    'config.lua',
    'client/main.lua'
}

dependencies {
    'mysql-async',
    'essentialmode'
}

ui_page 'ui/ui.html'

files {
    'ui/ui.html',
    'ui/fonts/ChaletComprimeCologneSixty.ttf',
    'ui/css/app.css',
    'ui/js/class.xpm.js',
    'ui/js/class.paginator.js',
    'ui/js/class.leaderboard.js',
    'ui/js/app.js'
}
                                                           
                                                           