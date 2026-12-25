fx_version 'bodacious'
game 'gta5'

description 'New Gang System By DrLeak'
author 'DrLeak'
version '1.0.0'

server_scripts {
	'@mysql-async/lib/MySQL.lua',
	'server/classes/addonaccount.lua',
	'server/main.lua'
}

dependencies {
	'mysql-async',
	'ghmattimysql',
    'essentialmode',
	'esx_datastore',
	'esx_addoninventory'
}