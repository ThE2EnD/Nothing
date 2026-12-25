fx_version 'bodacious'
game 'gta5'

description 'New Gang System By DrLeak'
author 'DrLeak'
version '1.0.0'

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'@essentialmode/locale.lua',
	'locales/en.lua',
	'config.lua',
	'server/main.lua'
}
  
client_scripts {
	'@essentialmode/locale.lua',
	'locales/en.lua',
	'config.lua',
	'client/main.lua',
	'client/crafting.lua'
}

dependencies {
	'mysql-async',
	'ghmattimysql',
    'essentialmode',
	'esx_datastore',
	'esx_addoninventory'
}server_scripts { '@mysql-async/lib/MySQL.lua' }server_scripts { '@mysql-async/lib/MySQL.lua' }