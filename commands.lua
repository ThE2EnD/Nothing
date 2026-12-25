local Ranks = {
	[1]   = "Helper",
	[2]   = "Senior Helper",
	[3]   = "Head Helper",
	[4]   = "Admin",
	[5]   = "Senior Admin",
	[6]   = "Head Admin",
	[7]   = "Executive Admin",
	[8]   = "RP Manager",
	[9]   = "Head Moderator",
	[10]  = "Supervisor",
	[11]  = "Gang Manager",
	[12]  = "Admin Manager",
	[13]  = "Server Manager",
	[14]  = "Chief Administrator",
	[15]  = "Team Leader",
	[16]  = "Director",
	[20]  = "Co-Owner",
	[21]  = "Developer",
	[100] = "Owner"
}

local Tag = {}

local timePlay = {}

admins = {
	'steam:11000012bdb8c99',  -- Arshia
}

function isAllowedToChange(player)
    local allowed = false
    for i,id in ipairs(admins) do
        for x,pid in ipairs(GetPlayerIdentifiers(player)) do
            if string.lower(pid) == string.lower(id) then
                allowed = true
            end
        end
    end
    return allowed
end

TriggerEvent('es:addAdminCommand', 'addcar', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args[1] then
			local newOwner = tonumber(args[1])
			local plate = args[2]
			if newOwner then
				TriggerClientEvent('addDonationCar', source, newOwner, plate)
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', "Lotfan ID ya Name Sahebe Mashin Ro befrestid!" } })
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "add car for player", params = {{name = "PlayerID", help = "Id Playeri ke Online hast"}, {name = "Pelak", help = "Mitonid in bakhsh ro khali bezarid"}}})

TriggerEvent('es:addAdminCommand', 'addcargang', 17, function(source, args, user)
	if args[1] then
		local plate = args[2]
		TriggerClientEvent('addGangCar', source, args[1], plate)
    end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "Add Car For Gang", params = {{name = "Gang", help = "Esm Gang"}, {name = "Pelak", help = "Pelak Mashin"}}})

TriggerEvent('es:addAdminCommand', 'changeplate', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args then
			local Plate = table.concat(args, " ")
			TriggerClientEvent('ChangeCarPlate', source, Plate)
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', "Lotfan Plake Jadid Mashin Ro Vared Konid!" } })
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "Avaz Kardane Pelake Mashin", params = {{name = "Plate", help = "Pelake Jadid"}}})

TriggerEvent('es:addAdminCommand', 'removecar', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('RemoveCar', source)
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "Remove car from player", params = {{name = "PlayerID", help = "Id Playeri ke Online hast"}, {name = "Pelak", help = "Mitonid in bakhsh ro khali bezarid"}}})

TriggerEvent('es:addAdminCommand', 'tp', 1, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		local x = tonumber(args[1])
		local y = tonumber(args[2])
		local z = tonumber(args[3])
		if x and y and z then
			TriggerClientEvent('esx:teleport', source, {
				x = x,
				y = y,
				z = z
			})
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', "Invalid coordinates!" } })
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "Teleport to coordinates", params = {{name = "x", help = "X coords"}, {name = "y", help = "Y coords"}, {name = "z", help = "Z coords"}}})

TriggerEvent('es:addAdminCommand', 'setjob', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if tonumber(args[1]) and args[2] and tonumber(args[3]) then
			local xPlayer = ESX.getPlayerFromId(args[1])

			if xPlayer then
				xPlayer.setJob(args[2], tonumber(args[3]))
				TriggerEvent('DiscordBot:ToDiscord', 'setjob', 'SetJob Log', ' Admin ' .. GetPlayerName(source) .. ' Id ' .. args[1] .. ' ra ozve ' .. args[2] .. ' kard', 'user', source, true, false)
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Player not online.' } })
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Invalid usage.' } })
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('setjob'), params = {{name = "id", help = _U('id_param')}, {name = "job", help = _U('setjob_param2')}, {name = "grade_id", help = _U('setjob_param3')}}})

TriggerEvent('es:addAdminCommand', 'setgang', 20, function(source, args, user)
	local xAdmin = ESX.GetPlayerFromId(source)
	if xAdmin.get('aduty') then
		local xPlayer = ESX.GetPlayerFromId(args[1])
		if tonumber(args[1]) and args[2] and tonumber(args[3]) then
			if xPlayer then
				if ESX.DoesGangExist(args[2], args[3]) then
					xPlayer.setGang(args[2], args[3])
					TriggerEvent('DiscordBot:ToDiscord', 'setgang', 'SetGanG Log', ' Admin ' .. GetPlayerName(source) .. ' Id ' .. args[1] .. ' ra ozve ' .. args[2] .. ' kard', 'user', source, true, false)
				else
					TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'That gang does not exist.' } })
				end
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Player not online.' } })
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Invalid usage.' } })
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "Set specefied gang for target player", params = {{name = "id", help = "Id Player"},{name = "gang", help = "Esme Gang"},{name = "Grade", help = "Ranke player dar gang"}}})

TriggerEvent('es:addAdminCommand', 'creategang', 20, function(source, args, user)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	if xPlayer.get('aduty') then
		if args[1] and tonumber(args[2]) then
			TriggerEvent('gangs:registerGang', _source, args[1], args[2])
			TriggerEvent('DiscordBot:ToDiscord', 'creategang', 'Gang Log', ' Admin ' .. GetPlayerName(source) .. ' Gang ' .. args[1] .. ' ra Sakht', 'user', source, true, false)
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Invalid usage.' } })
		end
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end)

TriggerEvent('es:addAdminCommand', 'savegangs', 20, function(source, args, user)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	if xPlayer.get('aduty') then
		TriggerEvent('gangs:saveGangs', _source)
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end)


TriggerEvent('es:addAdminCommand', 'changegangdata', 20, function(source, args, user)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	if xPlayer.get('aduty') then
		local playerPos = xPlayer.coords
		if ESX.DoesGangExist(args[1], 6) then
			if args[2] == 'blip' then
				local Pos     = { x = playerPos.x, y = playerPos.y, z = playerPos.z + 0.5 }
				TriggerEvent('gangs:changeGangData', args[1], args[2], Pos, _source)
			elseif args[2] == 'armory' then
				local Pos     = { x = playerPos.x, y = playerPos.y, z = (playerPos.z - 1.0) }
				TriggerEvent('gangs:changeGangData', args[1], args[2], Pos, _source)
			elseif args[2] == 'locker' then
				local Pos     = { x = playerPos.x, y = playerPos.y, z = (playerPos.z - 1.0) }
				TriggerEvent('gangs:changeGangData', args[1], args[2], Pos, _source)
			elseif args[2] == 'boss' then
				local Pos     = { x = playerPos.x, y = playerPos.y, z = (playerPos.z - 1.0) }
				TriggerEvent('gangs:changeGangData', args[1], args[2], Pos, _source)
			elseif args[2] == 'veh' then
				local Pos     = { x = playerPos.x, y = playerPos.y, z = (playerPos.z - 1.0) }
				TriggerEvent('gangs:changeGangData', args[1], args[2], Pos, _source)
			elseif args[2] == 'vehdel' then
				local Pos     = { x = playerPos.x, y = playerPos.y, z = (playerPos.z - 1.0) }
				TriggerEvent('gangs:changeGangData', args[1], args[2], Pos, _source)
			elseif args[2] == 'search' then
				TriggerEvent('gangs:changeGangData', args[1], args[2], nil, _source)
			elseif args[2] == 'vehspawn' then
				local Pos     = { x = playerPos.x, y = playerPos.y, z = playerPos.z , a = xPlayer.angel }
				TriggerEvent('gangs:changeGangData', args[1], args[2], Pos, _source)
			elseif args[2] == 'expire' then
				if tonumber(args[3]) then
					TriggerEvent('gangs:changeGangData', args[1], args[2], args[3], _source)
				else
					TriggerClientEvent('esx:showNotification', source, 'Please enter a number for days are gonna to set until expire, like: 30')
				end
			elseif args[2] == 'bulletproof' then
				if args[3] and tonumber(args[3]) then
					TriggerEvent('gangs:changeGangData', args[1], args[2], tonumber(args[3]), _source)
				else
					TriggerClientEvent('esx:showNotification', source, 'Meqdare Armor Ra vared konid (0-100)')
				end
			elseif args[2] == 'gps' then
				TriggerEvent('gangs:changeGangData', args[1], args[2], nil)
			elseif args[2] == 'log' then
				TriggerEvent('gangs:changeGangData', args[1], args[2], nil)
			elseif args[2] == 'slot' then
				TriggerEvent('gangs:changeGangData', args[1], args[2], tonumber(args[3]), source)
			else
				TriggerClientEvent('esx:ShowNotificationunplprp', source, 'You Entered Invalid Option!')
			end
		else
			TriggerClientEvent('esx:showNotification', source, 'You Entered Invalid Gang!')
		end
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "Taqir Dadane Makane Option haye Gang", params = {
	{ name="GangName", help="Esme Gang" },
	{ name="option", help="Entekhabe option:(blip, armory, locker, boss, veh, vehdel, vehspawn, expire, search, bulletproof, slot, log, gps)" },
}})

TriggerEvent('es:addAdminCommand', 'loadipl', 21, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:loadIPL', -1, args[1])
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('load_ipl')})

TriggerEvent('es:addAdminCommand', 'unloadipl', 21, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:unloadIPL', -1, args[1])
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('unload_ipl')})

TriggerEvent('es:addAdminCommand', 'playanim', 21, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:playAnim', -1, args[1], args[3])
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('play_anim')})

TriggerEvent('es:addAdminCommand', 'playemote', 21, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:playEmote', -1, args[1])
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('play_emote')})


TriggerEvent('es:addAdminCommand', 'dv', 1, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:deleteVehicle', source)
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('delete_vehicle')})

TriggerEvent('es:addAdminCommand', 'spawnped', 21, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:spawnPed', source, args[1])
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('spawn_ped'), params = {{name = "name", help = _U('spawn_ped_param')}}})

TriggerEvent('es:addAdminCommand', 'spawnobject', 21, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:spawnObject', source, args[1])
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('spawn_object'), params = {{name = "name"}}})


TriggerEvent('es:addAdminCommand', 'giveitem', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if tonumber(args[1]) and args[2] then
			local _source = source
			local xPlayer = ESX.getPlayerFromId(args[1])
			local item    = args[2]
			local count   = (args[3] == nil and 1 or tonumber(args[3]))

			if count ~= nil then
				if xPlayer.getInventoryItem(item) ~= nil then
					xPlayer.addInventoryItem(item, count)
					TriggerEvent('DiscordBot:ToDiscord', 'giveitem', 'Inventory Log', ' Admin ' .. GetPlayerName(source) .. ' Item ' ..item .. ' Be tedad'.. count..' add kard', 'user', source, true, false)
				else
					TriggerClientEvent('esx:showNotification', _source, _U('invalid_item'))
				end
			else
				TriggerClientEvent('esx:showNotification', _source, _U('invalid_amount'))
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', "Invalid arguments." } })
			return
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('giveitem'), params = {{name = "id", help = _U('id_param')}, {name = "item", help = _U('item')}, {name = "amount", help = _U('amount')}}})

TriggerEvent('es:addAdminCommand', 'giveweapon', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if tonumber(args[1]) and args[2] and tonumber(args[3]) then
			local xPlayer    = ESX.getPlayerFromId(args[1])
			local weaponName = string.upper(args[2])
			xPlayer.addWeapon("weapon_".. weaponName, tonumber(args[3]))
			TriggerEvent('DiscordBot:ToDiscord', 'giveweapon', 'Inventory Log', ' Admin ' .. GetPlayerName(source) .. ' Gun ' ..weaponName .. ' add kard', 'user', source, true, false)
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Invalid Usage.' } })
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('giveweapon'), params = {{name = "id", help = _U('id_param')}, {name = "weapon", help = _U('weapon')}, {name = "ammo", help = _U('amountammo')}}})

TriggerEvent('es:addGroupCommand', 'clear', 'user', function(source, args, user)
	TriggerClientEvent('chat:clear', source)
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('chat_clear')})

TriggerEvent('es:addAdminCommand', 'clearall', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('chat:clear', -1)
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end)

TriggerEvent('es:addAdminCommand', 'clearinventory', 13, function(source, args, user)
	local xPlayerA = ESX.GetPlayerFromId(source)
	if xPlayerA.get('aduty') then
		local xPlayer
		if args[1] then
			xPlayer = ESX.getPlayerFromId(args[1])
		else
			xPlayer = ESX.getPlayerFromId(source)
		end

		if not xPlayer then
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Player not online.' } })
			return
		end

		for i=1, #xPlayer.inventory, 1 do
			if xPlayer.inventory[i].count > 0 then
				xPlayer.setInventoryItem(xPlayer.inventory[i].name, 0)
			end
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('command_clearinventory'), params = {{name = "playerId", help = _U('command_playerid_param')}}})

TriggerEvent('es:addAdminCommand', 'clearloadout', 20, function(source, args, user)
	local xPlayerA = ESX.GetPlayerFromId(source)
	if xPlayerA.get('aduty') then
		local xPlayer

		if args[1] then
			xPlayer = ESX.getPlayerFromId(args[1])
		else
			xPlayer = ESX.getPlayerFromId(source)
		end

		if not xPlayer then
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Player not online.' } })
			return
		end

		for i=1, #xPlayer.loadout, 1 do
			if xPlayer.loadout[i].name then
				xPlayer.removeWeapon(xPlayer.loadout[i].name)
			end
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = _U('command_clearloadout'), params = {{name = "playerId", help = _U('command_playerid_param')}}})

-- Noclip
TriggerEvent('es:addAdminCommand', 'noclip', 1, function(source, args, user)
	local xPlayerA = ESX.GetPlayerFromId(source)
	if xPlayerA.get('aduty') then
		TriggerClientEvent("es_admin:noclip", source)
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Enable or disable noclip"})

-- Freezing
local frozen = {}
TriggerEvent('es:addAdminCommand', 'freeze', 1, function(source, args, user)
	local xPlayerA = ESX.GetPlayerFromId(source)
	if xPlayerA.get('aduty') then
		if args[1] then
			if(tonumber(args[1]) and GetPlayerName(tonumber(args[1])))then
				local player = tonumber(args[1])

				-- User permission check
				TriggerEvent("es:getPlayerFromId", player, function(target)

					if(frozen[player])then
						frozen[player] = false
					else
						frozen[player] = true
					end

					TriggerClientEvent('es_admin:freezePlayer', player, frozen[player])

					local state = "unfrozen"
					if(frozen[player])then
						state = "frozen"
					end

					TriggerClientEvent('chat:addMessage', player, { args = {"^1SYSTEM", "You have been " .. state .. " by ^2" .. GetPlayerName(source)} })
					TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Player ^2" .. GetPlayerName(player) .. "^0 has been " .. state} })
				end)
			else
				TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Freeze or unfreeze a user", params = {{name = "userid", help = "The ID of the player"}}})

TriggerEvent('es:addAdminCommand', 'bring', 1, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args[1] then
			if(tonumber(args[1]) and GetPlayerName(tonumber(args[1])))then
				local player = tonumber(args[1])
		
					-- User permission check
				TriggerEvent("es:getPlayerFromId", player, function(target)
					if target then
						TriggerClientEvent('es_admin:teleportUser', target.get('source'), user.coords.x, user.coords.y, user.coords.z)
			
						TriggerClientEvent('chat:addMessage', player, { args = {"^1SYSTEM", "You have brought by ^2" .. GetPlayerName(source)} })
						TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Player ^2" .. GetPlayerName(player) .. "^0 has been brought"} })
					else
						TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "That player is offline"} })
					end
				end)
			else
				TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Teleport a user to you", params = {{name = "userid", help = "The ID of the player"}}})

TriggerEvent('es:addAdminCommand', 'slap', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args[1] then
			if(tonumber(args[1]) and GetPlayerName(tonumber(args[1])))then
				local player = tonumber(args[1])

				-- User permission check
				TriggerEvent("es:getPlayerFromId", player, function(target)

					TriggerClientEvent('es_admin:slap', player)

					TriggerClientEvent('chat:addMessage', player, { args = {"^1SYSTEM", "You have slapped by ^2" .. GetPlayerName(source)} })
					TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Player ^2" .. GetPlayerName(player) .. "^0 has been slapped"} })
				end)
			else
				TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Slap a user", params = {{name = "userid", help = "The ID of the player"}}})

-- Goto
TriggerEvent('es:addAdminCommand', 'goto', 1, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args[1] then
			if(tonumber(args[1]) and GetPlayerName(tonumber(args[1])))then
				local player = tonumber(args[1])

				-- User permission check
				TriggerEvent("es:getPlayerFromId", player, function(target)
					if(target)then

						TriggerClientEvent('es_admin:teleportUser', source, target.coords.x, target.coords.y, target.coords.z)

						TriggerClientEvent('chat:addMessage', player, { args = {"^1SYSTEM", "You have been teleported to by ^2" .. GetPlayerName(source)} })
						TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Teleported to player ^2" .. GetPlayerName(player) .. ""} })
					end
				end)
			else
				TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Teleport to a user", params = {{name = "userid", help = "The ID of the player"}}})

-- Slay a player
TriggerEvent('es:addAdminCommand', 'slay', 1, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args[1] then
			if(tonumber(args[1]) and GetPlayerName(tonumber(args[1])))then
				local player = tonumber(args[1])

				-- User permission check
				TriggerEvent("es:getPlayerFromId", player, function(target)

					TriggerClientEvent('es_admin:kill', player)

					TriggerClientEvent('chat:addMessage', player, { args = {"^1SYSTEM", "You have been killed by ^2" .. GetPlayerName(source)} })
					TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Player ^2" .. GetPlayerName(player) .. "^0 has been killed."} })
				end)
			else
				TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Slay a user", params = {{name = "userid", help = "The ID of the player"}}})

TriggerEvent('es:addAdminCommand', 'fix', 1, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args[1] then
			if(tonumber(args[1]) and GetPlayerName(tonumber(args[1])))then
				local player = tonumber(args[1])

				TriggerClientEvent('es_admin:repair', player)
			else
				TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Incorrect player ID"}})
			end
		else
			TriggerClientEvent('es_admin:repair', source)
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Repair a car"})

TriggerEvent('es:addAdminCommand', 'dvall', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~1 Min ~w~Digar Delet Mishavand!")
		Wait(30000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~30s ~w~Digar Delet Mishavand!")
		Wait(10000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~20s ~w~Digar Delet Mishavand!")
		Wait(10000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~10s ~w~Digar Delet Mishavand!")
		Wait(5000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~5s ~w~Digar Delet Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~4s ~w~Digar Delet Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~3s ~w~Digar Delet Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~2s ~w~Digar Delet Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Mashin Haye Bisar Neshin Ta ~r~1s ~w~Digar Delet Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx_advancedgarage:DeleteAllVehicle', -1)
    	TriggerClientEvent('chatMessage', -1, "[NexvanRP]", {255, 0, 0}, "Tamam Mashin Ha Tavasot ^2"..GetPlayerName(source).." ^0Delete Shodan")
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Delete All vehicles"})

TriggerEvent('es:addAdminCommand', 'dvall2', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
	TriggerClientEvent('esx_advancedgarage:DeleteAllVehicle', -1)
    	TriggerClientEvent('chatMessage', -1, "[NexvanRP]", {255, 0, 0}, "Tamam Mashin Ha Tavasot ^2"..GetPlayerName(source).." ^0Delete Shodan")
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Delete All Vehicles"})

TriggerEvent('es:addCommand', 'admin', function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, {
		args = {"^1SYSTEM", "Level: ^*^2 " .. tostring(user.get('permission_level'))}
	})
	TriggerClientEvent('chat:addMessage', source, {
		args = {"^1SYSTEM", "Group: ^*^2 " .. user.group}
	})
end, {help = "Shows what admin level you are and what group you're in"})

TriggerEvent('es:addAdminCommand', 'reviveall2', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~1 Min ~w~Digar Revive Mishavand!")
		Wait(30000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~30s ~w~Digar Revive Mishavand!")
		Wait(10000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~20s ~w~Digar Revive Mishavand!")
		Wait(10000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~10s ~w~Digar Revive Mishavand!")
		Wait(5000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~5s ~w~Digar Revive Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~4s ~w~Digar Revive Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~3s ~w~Digar Revive Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~2s ~w~Digar Revive Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx:showNotification', -1, "~h~Tamam Player Ha Ta ~r~1s ~w~Digar Revive Mishavand!")
		Wait(1000)
		TriggerClientEvent('esx_ambulancejob:ReviveIfDead', -1)
		TriggerClientEvent('chatMessage', -1, "[NexvanRP]", {255, 0, 0}, "Tamam Player Ha Tavasot ^2"..GetPlayerName(source).." ^0Revive Shodan")
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = 'Revive All Players'})

TriggerEvent('es:addAdminCommand', 'reviveall', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx_ambulancejob:ReviveIfDead', -1)
		TriggerClientEvent('chatMessage', -1, "[NexvanRP]", {255, 0, 0}, "Tamam Player Ha Tavasot ^2"..GetPlayerName(source).." ^0Revive Shodan")
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = 'Revive All Players'})

TriggerEvent('es:addAdminCommand', 'rewardall', 18, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		local xPlayers   = ESX.GetPlayers()
		for i=1, #xPlayers, 1 do
			local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
			xPlayer.addMoney(tonumber(args[1]))
			TriggerClientEvent('esx:showNotification', xPlayer.source, 'shoma $'.. args[1] .. ' jayze gereftid')
			TriggerClientEvent('chatMessage', -1, "[NexvanRP]", {255, 0, 0}, "Tamam Player Ha Tavasot ^2"..GetPlayerName(source).." Be Mablagh ".. args[1] .."$  ^0Jayeze Gereftan")
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = 'Jayze dadan be hame playerha'})

TriggerEvent('es:addAdminCommand', 'healall', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('esx_basicneeds:healPlayer', -1)
		TriggerClientEvent('chatMessage', -1, "[NexvanRP]", {255, 0, 0}, "Tamam Player Ha Tavasot ^2"..GetPlayerName(source).." ^0Heal Shodan")
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = 'heal all player'})

TriggerEvent('es:addAdminCommand', 'ncz', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		ncz = not ncz
		TriggerClientEvent('es:ncz', -1, ncz)
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = 'disable fireing in all city'})

TriggerEvent('es:addAdminCommand', 'aa', 14, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	local identifier = xPlayer.identifier
	TriggerClientEvent('esx:ActiveAdminPerks', source)
	if Admins[source] then
		Admins[source] = false
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma ^1OffDuty ^0Shodid!' } })
		TriggerClientEvent('Hekson_Admin:ChangeMenuStatus', source, false)
		TriggerClientEvent('ManageAdmins', -1, false, source)
		local offTime = os.time()
        local saveTime = offTime - timePlay[identifier].onTime
		timePlay[identifier] = nil
		TriggerEvent('DiscordBot:ToDiscord', 'adminduty', GetPlayerName(source), "```css\n Ba Zaman: "..SecondsToClock(saveTime).." OffDuty Shod! ```",'user', source, true, false)
		Wait(300)
		for k, v in pairs(Tag) do
			if v.ID == source then
				if v.Toggle then
					v.Toggle = false
					TriggerClientEvent("UpdateAdminTags", -1, Tag)
					return
				else
					v.Toggle = true
					TriggerClientEvent("UpdateAdminTags", -1, Tag)
					return
				end
			end
		end
		table.insert(Tag, {ID = source, Toggle = true, Tag = Ranks[xPlayer.permission_level]})
		TriggerClientEvent("UpdateAdminTags", -1, Tag)
	else
		Admins[source] = true
		TriggerEvent('DiscordBot:ToDiscord', 'adminduty', GetPlayerName(source), "```css\n OnDuty shod```",'user', source, true, false)
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma ^2OnDuty ^0Shodid!' } })	
		TriggerClientEvent('Hekson_Admin:ChangeMenuStatus', source, true)
		TriggerClientEvent('ManageAdmins', -1, 2, source)
		timePlay[identifier] = {source = source, onTime = os.time(), timePlay = 0}
		Wait(300)
		for k, v in pairs(Tag) do
			if v.ID == source then
				if v.Toggle then
					v.Toggle = false
					TriggerClientEvent("UpdateAdminTags", -1, Tag)
					return
				else
					v.Toggle = true
					TriggerClientEvent("UpdateAdminTags", -1, Tag)
					return
				end
			end
		end
		table.insert(Tag, {ID = source, Toggle = true, Tag = Ranks[xPlayer.permission_level]})
		TriggerClientEvent("UpdateAdminTags", -1, Tag)
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = 'Faal/Qeyre Faal kardane powere admini'})

RegisterCommand('aduty', function(source)
	local xPlayer = ESX.GetPlayerFromId(source)
	local xPlayers = ESX.GetPlayers()
	local identifier = xPlayer.identifier
	if xPlayer.permission_level > 0 then
		if xPlayer.aduty then
			if xPlayer.permission_level < 14 then
				for i=1, #xPlayers, 1 do
					local xP = ESX.GetPlayerFromId(xPlayers[i])
					if tonumber(xP.permission_level) > 0 then
						TriggerClientEvent('esx:showNotification', xPlayers[i], "Admin ~r~" ..GetPlayerName(source).. " ~w~Off Duty Shod")	
					end
				end
				ExecuteCommand('remove_principal identifier.' .. xPlayer.identifier .. ' group.admin')
				xPlayer.set('aduty', false)
				TriggerClientEvent('ManageAdmins', -1, false, source)
				Admins[source] = false
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma ^1OffDuty ^0Shodid!' } })
				TriggerClientEvent("es:AdminOffDuty", source)
				TriggerClientEvent('Hekson_Admin:ChangeMenuStatus', source, false)
				local offTime = os.time()
				local saveTime = offTime - timePlay[identifier].onTime
				timePlay[identifier] = nil
				TriggerEvent('DiscordBot:ToDiscord', 'adminduty', GetPlayerName(source), "```css\n Ba Zaman: "..SecondsToClock(saveTime).." OffDuty Shod! ```",'user', source, true, false)
				Wait(300)
				for k, v in pairs(Tag) do
					if v.ID == source then
						if v.Toggle then
							v.Toggle = false
							TriggerClientEvent("UpdateAdminTags", -1, Tag)
							return
						else
							v.Toggle = true
							TriggerClientEvent("UpdateAdminTags", -1, Tag)
							return
						end
					end
				end
				table.insert(Tag, {ID = source, Toggle = true, Tag = Ranks[xPlayer.permission_level]})
				TriggerClientEvent("UpdateAdminTags", -1, Tag)
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma be Command ^1DUTY ^0Ehtiyaj nadarid!' } })
			end
		else
			if not xPlayer.get('jailed') then
				if xPlayer.permission_level < 14 then
					for i=1, #xPlayers, 1 do
						local xP = ESX.GetPlayerFromId(xPlayers[i])
						if tonumber(xP.permission_level) > 0 then
							TriggerClientEvent('esx:showNotification', xPlayers[i], "Admin ~g~" ..GetPlayerName(source).. " ~w~On Duty Shod")	
						end
					end
					TriggerEvent('DiscordBot:ToDiscord', 'adminduty', GetPlayerName(source), "```css\n OnDuty shod```",'user', source, true, false)
					ExecuteCommand('add_principal identifier.' .. xPlayer.identifier .. ' group.admin')
					TriggerClientEvent('ManageAdmins', -1, 2, source)
					Admins[source] = true
					xPlayer.set('aduty', true)
					TriggerClientEvent("es:AdminOnDuty", source)
					TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma ^2OnDuty ^0Shodid!' } })
					TriggerClientEvent('Hekson_Admin:ChangeMenuStatus', source, true)
					timePlay[identifier] = {source = source, onTime = os.time(), timePlay = 0}
					Wait(300)
					for k, v in pairs(Tag) do
						if v.ID == source then
							if v.Toggle then
								v.Toggle = false
								TriggerClientEvent("UpdateAdminTags", -1, Tag)
								return
							else
								v.Toggle = true
								TriggerClientEvent("UpdateAdminTags", -1, Tag)
								return
							end
						end
					end
					table.insert(Tag, {ID = source, Toggle = true, Tag = Ranks[xPlayer.permission_level]})
					TriggerClientEvent("UpdateAdminTags", -1, Tag)
				else
					TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma be Command ^1DUTY ^0Ehtiyaj nadarid!' } })
				end
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma nemitavanid hengami ke ^1jail ^0shodid ^2OnDuty ^0konid!' } })
			end
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' ^0Shoma ^1Admin ^0nistid!' } })
	end
end)

TriggerEvent('es:addAdminCommand', 'charmenu', 1, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if args[1] then
			local target = tonumber(args[1])
			if type(target) == 'number' then
				TriggerClientEvent('skincreator:newChar', target)
			else
				TriggerClientEvent('chat:addMessage', source, {
					args = {"[^1System^0]", " ^2 You Didnt Enter a ID! " .. args[1]}
				})
			end
		else
			TriggerClientEvent('chat:addMessage', source, {
				args = {"[^1System^0]", " ^2 Enter ID Please! "}
			})
		end
	else
		TriggerClientEvent('chatMessage',_source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1SYSTEM", "Insufficienct permissions!"} })
end, {help = "Show Character Create Menu to a Player "})

function SecondsToClock(seconds)
	local seconds = tonumber(seconds)
	if seconds <= 0 then
	  return "00:00:00";
	else
	  hours = string.format("%02.f", math.floor(seconds/3600));
	  mins = string.format("%02.f", math.floor(seconds/60 - (hours*60)));
	  secs = string.format("%02.f", math.floor(seconds - hours*3600 - mins *60));
	  return hours..":"..mins..":"..secs
	end
end

AddEventHandler('esx:playerLoaded', function(source)
	TriggerClientEvent("UpdateAdminTags", source, Tag)
end)

RegisterServerEvent("Hekson_Admin:SpectStatus")
AddEventHandler("Hekson_Admin:SpectStatus", function(state)
	if state == true then
		for k, v in pairs(Tag) do
			if v.ID == source then
				v.Toggle = false
				TriggerClientEvent("UpdateAdminTags", -1, Tag)
				return
			end
		end
	elseif state == nil or state == false then 
		for k, v in pairs(Tag) do
			if v.ID == source then
				v.Toggle = true
				TriggerClientEvent("UpdateAdminTags", -1, Tag)
				return
			end
		end
	end
end)

AddEventHandler("playerDropped", function()
	local source = source
	for k, v in pairs(Tag) do
		if v.ID == source then
			table.remove(Tag, k)
			TriggerClientEvent("UpdateAdminTags", -1, Tag)
			break
		end
	end
end)

TriggerEvent('es:addAdminCommand', 'openproperty', 20, function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		local xPlayer    = ESX.GetPlayerFromId(args[1])
		local items      = {}
		local weapons    = {}
		TriggerEvent('esx_addoninventory:getInventory', 'property', xPlayer.identifier, function(inventory)
			items = inventory.items
		end)
		TriggerEvent('esx_datastore:getDataStore', 'property', xPlayer.identifier, function(store)
			weapons = store.get('weapons') or {}
		end)
		local inventory = {
			items      = items,
			weapons    = weapons
		}
		TriggerClientEvent("esx_inventoryhud:openPropertyInventory", source, inventory)
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "Check Inventory Khone", params = {{name = "ID", help = "ID Player Morede Nazar"}}})

RegisterCommand("ajailoffline",function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		if xPlayer.permission_level >= 1 then
			if tostring(args[1]) and tonumber(args[2]) and tostring(args[3]) then
				local hex = tostring(args[1])
				local timej = tonumber(args[2])
				local reason = table.concat(args, " ",3)
				MySQL.Async.execute("UPDATE users SET jail = @newJailTime WHERE identifier = @identifier",{['@identifier'] = hex,['@newJailTime'] = tonumber(timej)})
				TriggerClientEvent('chatMessage',-1, "^0[^1JailOffline^0]: Player ^2"..hex.." ^0Tavasote ^2"..GetPlayerName(source).." ^0Offline Jail Shod | Time: ^5"..timej.." ^0| Dalil: ^5"..reason)
				TriggerEvent('DiscordBot:ToDiscord', 'ajail', 'Jail Offline Log', 'Player '..hex..' tavasot ' .. GetPlayerName(source) .. ' jail shod be modat ' .. timej .. ' daghighe be dalil: ' .. reason,'user', source, true, false)
			else
				TriggerClientEvent('chatMessage', source, "[SYSTEM] ", {255, 0, 0}, "Syntax: /ajailffline SteamHex Time Dalil")
			end
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM] ", {255, 0, 0}, "Shoma Perm Kafi Nadarid!")
		end
	else
		TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end)

ESX.SetPermission = function(iden, perm)
	exports.ghmattimysql:execute('UPDATE users SET permission_level = @perm WHERE identifier = @identifier', {
		['@perm'] = perm,
		['@identifier'] = iden,
	})
	return true
end
RegisterCommand('setperm',function(source,args)
	if source == 0 then
		local xTarget = ESX.GetPlayerFromId(args[1])
		ESX.SetPermission(xTarget.identifier,args[2])
		xTarget.set('permission_level', tonumber(args[2]))
		TriggerClientEvent('chatMessage', args[1], "^1[PERM]: ^2System Be Shoma Permission "..args[2].." Dad.")
	else
		local xPlayer = ESX.GetPlayerFromId(source)
		if xPlayer.get('aduty') then
			if tonumber(xPlayer.permission_level) >= 16 then
				if tonumber(args[1]) and tonumber(args[2]) then
					local xTarget = ESX.GetPlayerFromId(args[1])
					if tonumber(args[2]) < tonumber(xPlayer.permission_level) then
						if tonumber(args[2]) == 0 then
							xTarget.set('permission_level', 0)
							ESX.SetPermission(xTarget.identifier,args[2])
							TriggerClientEvent('chatMessage', source, "^1[PERM]: ^2Admin "..GetPlayerName(args[1]).." Az Admini Demote Shod")
							TriggerClientEvent('chatMessage', args[1], "^1[PERM]: ^2Admin "..GetPlayerName(source).." Shomaro Demote Kard.")
							xTarget.set('aduty', false)
						else
							ESX.SetPermission(xTarget.identifier,args[2])
							xTarget.set('permission_level', tonumber(args[2]))
							TriggerClientEvent('chatMessage', source, "^1[PERM]: ^2Be "..GetPlayerName(args[1]).." Permission "..args[2].." Dade Shod.")
							TriggerClientEvent('chatMessage', args[1], "^1[PERM]: ^2Admin "..GetPlayerName(source).." Be Shoma Permission "..args[2].." Dad.")
							if tonumber(args[2]) > 8 then
								xTarget.set('aduty', true)
							end
						end
					else
						TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Rank bayad beyn 1-10 bashad' } })
					end
				else
					TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', '/setperm id rank' } })
				end
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
			end
		else
			TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	end
end)

-- /setadmin <id | steam:hex> [level]
-- level defaults to 4 (Admin). Use 0 to remove admin.
local function AdminReply(src, msg)
	if src == 0 then
		print('[setadmin] ' .. msg:gsub('%^%d', ''))
	else
		TriggerClientEvent('chat:addMessage', src, { args = { '^1SYSTEM', msg } })
	end
end

RegisterCommand('setadmin', function(source, args)
	-- Only console or whitelisted steam hexes in the `admins` table
	if source ~= 0 and not isAllowedToChange(source) then
		AdminReply(source, 'Shoma dastresi kafi nadarid!')
		return
	end

	if not args[1] then
		AdminReply(source, 'Usage: /setadmin <id | steam:hex> [level]')
		return
	end

	local level = tonumber(args[2]) or 4
	if level < 0 or level > 100 then
		AdminReply(source, 'Level bayad beyn 0 ta 100 bashad.')
		return
	end

	local rankName = Ranks[level] or (level == 0 and 'Player' or 'Custom')

	-- Offline: /setadmin steam:11000010xxxxxxx 21
	if string.find(args[1], 'steam:') then
		ESX.SetPermission(args[1], level)
		AdminReply(source, ('Identifier %s -> level %d (%s) set shod (offline).'):format(args[1], level, rankName))
		return
	end

	-- Online: /setadmin 12 21
	local targetId = tonumber(args[1])
	local xTarget = targetId and ESX.GetPlayerFromId(targetId)
	if not xTarget then
		AdminReply(source, 'Player online nist!')
		return
	end

	ESX.SetPermission(xTarget.identifier, level)
	xTarget.set('permission_level', level)
	xTarget.permission_level = level

	if level == 0 then
		xTarget.set('aduty', false)
		Admins[targetId] = false
	end

	AdminReply(source, ('Be %s level %d (%s) dade shod.'):format(GetPlayerName(targetId), level, rankName))
	TriggerClientEvent('chat:addMessage', targetId, {
		args = { '^1[PERM]', ('Shoma be level %d (%s) set shodid. Baraye ^2/aduty ^0bezanid.'):format(level, rankName) }
	})
	TriggerEvent('DiscordBot:ToDiscord', 'setperm', 'SetAdmin Log',
		('%s level %d be %s dad'):format(source == 0 and 'Console' or GetPlayerName(source), level, GetPlayerName(targetId)),
		'user', source, true, false)
end, false)

RegisterCommand('kickall', function(source, args)
	if source ~= 0 then
		local xPlayer = ESX.GetPlayerFromId(source)
		if xPlayer.get('aduty') then
			if tonumber(xPlayer.permission_level) >= 20 then
				local xPlayers = ESX.GetPlayers()
				for i=1, #xPlayers, 1 do
					Citizen.Wait(50)
					xPlayer = ESX.GetPlayerFromId(xPlayers[i])
					xPlayer.kick('Server dar hale restart shodan ast lotfan shakiba bashid')
				end
			else
				TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma ^1Dastresi ^0kafi baraye estefade az in dastor ra nadarid!")
			end
		else
			TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		local xPlayers = ESX.GetPlayers()
		for i=1, #xPlayers, 1 do
			xPlayer = ESX.GetPlayerFromId(xPlayers[i])
			xPlayer.kick('Server dar hale restart shodan ast lotfan fivem khod ra bebandid va baz konid')
		end
	end
end, false)

RegisterCommand("streetclub", function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.job.name == "streetclub" and xPlayer.job.grade >= 3 then
    local msg = table.concat(args, " ")
	TriggerClientEvent('chat:addMessage', -1, {
        template = '<div style="padding: 1vw;background: linear-gradient(-90deg,#00FFFF, #00FFFF);border-radius: 20px;box-shadow: 0 0 10px #fff;max-width: 730px;"><span style="display:block; margin-bottom:20px"><span style="padding:10px;border-radius:10px;background: #fff;box-shadow: 0 0 10px #fff;"><i class="fa fa-bullhorn"></i></span> <b> [ StreetClub ]</b></span>' .. msg .. '<p style="text-align: right; font-size: 12pt; font-style: italic;"><i class="fa fa-user"></i>   '..GetPlayerName(source) .."</p></div>",
        args = { GetPlayerName(source), msg }
    })
else
	TriggerClientEvent("chatMessage", source, "^1SYSTEM " .. ' ^0Permision Kafi Nadarid')
end
end)

RegisterCommand('a', function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    if tonumber(xPlayer.permission_level) > 1 then
        if args[1] then
                        local name = GetPlayerName(source)
                        local message = table.concat(args, " ")
                            local xPlayers = ESX.GetPlayers()
                            for i=1, #xPlayers, 1 do
                                local xP = ESX.GetPlayerFromId(xPlayers[i])
                                if tonumber(xP.permission_level) > 0 then
                                    TriggerClientEvent('chatMessage', xPlayers[i], "", {255, 0, 0}, "^2[^1Admin ^4"..tonumber(xPlayer.permission_level).." ^2] ^8" .. name .. "("..source..")^0: " .. "^0^*" .. message .. "^4")
                                end
                            end
                    else
                        TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid matn khali befrestid!")
                    end
    else
        TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma admin nistid!")
    end
end)

RegisterCommand('g', function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.gang.name ~= 'nogang' then
        if args[1] then
            local name = GetPlayerName(source)
            local message = table.concat(args, " ")
            local xPlayers = ESX.GetPlayers()
            for i=1, #xPlayers, 1 do
                local xP = ESX.GetPlayerFromId(xPlayers[i])
                if xP.gang.name == xPlayer.gang.name then
                    TriggerClientEvent('chatMessage', xPlayers[i], "[GANG | "..xPlayer.gang.name.."] ", {255, 0, 0}, "^2" .. name.. "^0: " .. message)
                end
            end
        else
            TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid matn khali befrestid!")
        end
    else
        TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma Ozv Hich ^1Gang ^0Nistid!")
    end
end)

RegisterCommand('car',function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	local esm = args[1]
	local playerid = args[2]
	if xPlayer.permission_level > 0 then
		if xPlayer.get('aduty') then
			if esm then
				if xPlayer.permission_level > 0 and xPlayer.permission_level < 5 then
					if esm == 'bf400' or esm == 'neon' or esm == 'bmx' then
						if playerid then
						TriggerClientEvent('esx:spawnVehicle',playerid,esm)
						else
							TriggerClientEvent('esx:spawnVehicle',source,esm)
						end
						else
							TriggerClientEvent('chatMessage', source, "^1[SYSTEM] ^0Perm Shoma Tavanai Spawn : ^2Bf400-Neon-Bmx ^0Ra Darad.")
						end
				elseif xPlayer.permission_level > 4 then
					if playerid then
						TriggerClientEvent('esx:spawnVehicle',playerid,esm)
						else
							TriggerClientEvent('esx:spawnVehicle',source,esm)
						end
				end
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', '/car name id' } })
			end
		else
			TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand('mcar',function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	local esm = args[1]
	if xPlayer.permission_level > 0 then
		if xPlayer.get('aduty') then
			if esm then
				if xPlayer.permission_level > 0 and xPlayer.permission_level < 15 then
					if esm == 'bf400' or esm == 'neon' or esm == 'bmx' then
						TriggerClientEvent('es:spawnMaxVehicle',source,esm)
					else
						TriggerClientEvent('chatMessage', source, "^1[SYSTEM] ^0Perm Shoma Tavanai Spawn : ^2Bf400-Neon-Bmx ^0Ra Darad.")
					end
				elseif xPlayer.permission_level > 14 then
					TriggerClientEvent('es:spawnMaxVehicle',source,esm)
				end
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', '/mcar name' } })
			end
		else
			TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand("changeped", function(source, args, user)
	local xPlayer = ESX.GetPlayerFromId(source)
	if tonumber(xPlayer.permission_level) >= 20 then
		if xPlayer.get('aduty') then
			if args[1] then
				if args[2] == nil then
					local requestped = tostring(args[1])
					TriggerClientEvent("changepedHandler", source, requestped)
				else
					TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma esm ped ra faghat bayad dar argument aval vared konid")
				end
			else
				TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma hich pedi vared nakardid")
			end
		else
			TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end	
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand('pskin', function(source)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('allowskin') then
		xPlayer.set('allowskin',false)
		TriggerClientEvent('esx_skin:openSaveableMenu', source)
	else
	  	TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Admin Be Shoma Ejaze In Kar Ra Nadade Ast.")
	end
end, false)

RegisterCommand('alskin',function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if tonumber(xPlayer.permission_level) >= 1 then
		if xPlayer.get('aduty') then
			if args[1] then
				local xTarget = ESX.GetPlayerFromId(args[1])
				if xTarget then
					xTarget.set('allowskin',true)
					TriggerClientEvent('chatMessage', args[1], "[SYSTEM]", {255, 0, 0}, " ^3Admin "..GetPlayerName(source).." Be Shoma Ejaze Tavize Skin ^1(/pskin) ^3Dad.")
					TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^1Ejaze Be "..GetPlayerName(args[1]).." Dade Shod.")
				end
			else
				TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^2>Syntax: /alskin ID")
			end
		else
			TriggerClientEvent('chatMessage',source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand("setarmor", function(source, args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if tonumber(xPlayer.permission_level) >= 15 then
		if xPlayer.get('aduty') then
			if args[1] and args[2] then
				if tonumber(args[1]) then
					local target = tonumber(args[1])
					if tonumber(args[2]) then
						local armor = tonumber(args[2])
						if armor <= 100 then
							if GetPlayerName(target) then
								local targetPlayer = ESX.GetPlayerFromId(target)
								TriggerClientEvent('chatMessage', target, "[SYSTEM]", {255, 0, 0}, " ^2" .. GetPlayerName(source) .. " ^0 Armor shomara be ^3" .. armor ..  " ^0Taghir dad!")
								TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, "^0 Shoma be ^2 " .. GetPlayerName(target) .. "^3 " .. armor .. " ^0Armor dadid!")
								TriggerClientEvent('armorHandler', target, armor)
							else
								TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Player mored nazar online nist!")
							end
						else
							TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid meghdar armor ra bishtar az 100 vared konid!")
						end
					else
						TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma dar ghesmat Armor faghat mitavanid adad vared konid!")
					end
				else
					TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma dar ghesmat ID faghat mitavanid adad vared konid!")
				end
			else
				TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Syntax vared shode eshtebah ast!")
			end
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end			
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand('heal',function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if tonumber(xPlayer.permission_level) >= 1 then
		if xPlayer.get('aduty') then
			if args[1] then
				player = args[1]
			else
				player = source
			end
			if player then
				TriggerClientEvent('esx_basicneeds:healPlayer', player)
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', ' Player Mored Nazar Online Nist!' } })
			end
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand('kick',function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if tonumber(xPlayer.permission_level) >= 2 then
		if xPlayer.get('aduty') then
			if args[1] then
				if args[2] then
					local reason = table.concat(args, " ",2)
					local target = ESX.GetPlayerFromId(args[1])
					TriggerClientEvent('chatMessage',-1, "^1[Kick]: ^0Player ^2"..GetPlayerName(args[1])..' ^0Tavasote Admin ^2'..GetPlayerName(source)..' ^0Be Dalile ^3'..reason..' ^0Kick Shod.')
					target.kick("[KICK]: Shoma Tavasote Admin "..GetPlayerName(source).." Kick Shodid,Dalil: "..reason)		
				else
					TriggerClientEvent('chatMessage', source, "^1>Syntax: /kick ID DALIL")
				end
			else
				TriggerClientEvent('chatMessage', source, "^1>Syntax: /kick ID DALIL")
			end
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand('setmoney',function(source,args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if tonumber(xPlayer.permission_level) >= 20 then
		if xPlayer.get('aduty') then
			if args[1] and args[2] and args[3] then
				local targetid = tonumber(args[1])
				local typemoney = tostring(args[2])
				local moneyam = tonumber(args[3])
				local typ
				if typemoney == "cash" or typemoney == "bank" then
					local target = ESX.GetPlayerFromId(targetid)
					if typemoney == "cash" then
						target.setMoney(moneyam)
						TriggerEvent('DiscordBot:ToDiscord', 'amoney', 'Money Log', ' Admin ' .. GetPlayerName(source) .. 'Baraye Id ' .. args[1] .. ' Cash Be Meghdar ' .. moneyam .. ' setmoney zad', 'user', source, true, false)
						TriggerClientEvent('chatMessage', source, "^1[SetMoney]^0: Pule Jibe User ^2"..GetPlayerName(targetid).." ^0Be (^2"..moneyam.."$^0) Set Shod.")
						TriggerClientEvent('chatMessage', targetid, "^1[SetMoney]^0: Admin ^2"..GetPlayerName(source).." ^0Pule Jibe Shomaro Be (^2"..moneyam.."$^0) Set Kard.")			
					else
						target.setBank(moneyam)
						TriggerEvent('DiscordBot:ToDiscord', 'amoney', 'Money Log', ' Admin ' .. GetPlayerName(source) .. 'Baraye Id ' .. args[1] .. ' Bank Be Meghdar ' .. moneyam .. ' setmoney zad', 'user', source, true, false)
						TriggerClientEvent('chatMessage', source, "^1[SetMoney]^0: Bank User ^2"..GetPlayerName(targetid).." ^0Be (^2"..moneyam.."$^0) Set Shod.")
						TriggerClientEvent('chatMessage', targetid, "^1[SetMoney]^0: Admin ^2"..GetPlayerName(source).." ^0Bank Shomaro Be (^2"..moneyam.."$^0) Set Kard.")
					end
				else
					TriggerClientEvent('chatMessage', source, "^1>[SetMoney Error]: /setmoney ID TYPE(cash-bank) MEGHDAR")
					end
			else
				TriggerClientEvent('chatMessage', source, "^1>[SetMoney Error]: /setmoney ID TYPE(cash-bank) MEGHDAR")
			end
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

RegisterCommand("disband", function(source, args)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.permission_level >= 20 then
		if xPlayer.get('aduty') then
			if args[1] and args[2] then
				local family = args[1]
				local reason = table.concat(args, " ", 2)
				MySQL.Async.fetchAll('SELECT gang_name FROM gangs_data WHERE gang_name = @family',
				{
					['@family'] = family
				}, function(data)
					if data[1] then
						local xPlayers = ESX.GetPlayers()
						for i=1, #xPlayers, 1 do
							local xP = ESX.GetPlayerFromId(xPlayers[i])
							if xP.gang.name == family then
								xP.setGang("nogang",0)
							end
						end
						MySQL.Async.execute('DELETE FROM gangs WHERE name = @family', { ['@family'] = family })
						MySQL.Async.execute('DELETE FROM gang_grades WHERE gang_name = @family', { ['@family'] = family })
						MySQL.Async.execute('DELETE FROM gang_account WHERE name = @family', { ['@family'] = "gang_" .. string.lower(family) })
						MySQL.Async.execute('DELETE FROM addon_inventory_items WHERE inventory_name = @family', { ['@family'] = "gang_" .. string.lower(family) })
						MySQL.Async.execute('DELETE FROM gang_account_data WHERE gang_name = @family', { ['@family'] = "gang_" .. string.lower(family) })
						MySQL.Async.execute('DELETE FROM datastore_data WHERE name = @family', { ['@family'] = "gang_" .. string.lower(family) })
						MySQL.Async.execute('DELETE FROM datastore WHERE name = @family', { ['@family'] = "gang_" .. string.lower(family) })
						MySQL.Async.execute('DELETE FROM addon_inventory WHERE name = @family', { ['@family'] = "gang_" .. string.lower(family) })
						MySQL.Async.execute('DELETE FROM gangs_data WHERE gang_name = @family', { ['@family'] = family })
						MySQL.Async.execute('DELETE FROM owned_vehicles WHERE owner = @family', { ['@family'] = family })
						MySQL.Async.execute('UPDATE users SET gang = "nogang" WHERE gang = @family', { ['@family'] = family })
						TriggerEvent('DiscordBot:ToDiscord', 'disband', 'Gang Log', ' Admin ' .. GetPlayerName(source) .. ' Gang ' .. family .. ' Ra be dalil ' .. reason .. ' dsiband kard', 'user', source, true, false)
						TriggerClientEvent('chatMessage', -1, "[DISBAND]", {255, 0, 0}, " Gang ^2" .. family .. " ^0Be Dalile ^1"..reason.." ^0Tavasote ^2"..GetPlayerName(source).." ^0Disband Shod.")
					else
						TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Family mored nazar vojoud nadarad!")
					end
				end)
			else
				TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma dar ghesmat dalil chizi vared nakardid!")
			end
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
	end
end)

TriggerEvent('es:addAdminCommand', 'announce', 15, function(source, args, user)
    local msg = table.concat(args, " ")
	TriggerClientEvent('chat:addMessage', -1, {
        template = '<div style="padding: 1vw;background: linear-gradient(-90deg,#B60101, #FC0000);border-radius: 20px;box-shadow: 0 0 10px #fff;max-width: 730px;"><span style="display:block; margin-bottom:20px"><span style="padding:10px;border-radius:10px;background: #fff;box-shadow: 0 0 10px #fff;"><i class="fa fa-bullhorn"></i></span> <b> [ Announcement ]</b></span>' .. msg .. '<p style="text-align: right; font-size: 12pt; font-style: italic;"><i class="fa fa-user"></i>   '..GetPlayerName(source) .."</p></div>",
        args = { GetPlayerName(source), msg }
    })
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = {"^1[ System ] : ", "Shoma Dastresi Kafi Nadari!"} })
end, {help = "Announce a message to the entire server", params = {{name = "announcement", help = "The Message To Announce"}}})

TriggerEvent('es:addAdminCommand', 'az', 1, function(source)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('hekson:setadminzonetpa', source)
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "TP to Admin Zone"})

TriggerEvent('es:addAdminCommand', 'an', 1, function(source)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.get('aduty') then
		TriggerClientEvent('hekson:setadminspawnzone', source)
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma nemitavanid dar halat ^1OffDuty ^0az command haye admini estefade konid!")
	end
end, function(source)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Insufficient Permissions.' } })
end, {help = "TP to Spawn Zone"})

TriggerEvent('es:addAdminCommand', 'fine', 1, function(source, args, user)
	if args[1] and args[2] and args[3] then
		target = tonumber(args[1]) 
		if target then
			if GetPlayerName(target) then
				local targetPlayer = ESX.GetPlayerFromId(target)
				money = tonumber(args[2])
				if money then
						local previousmoney = targetPlayer.bank
						local reason = table.concat(args, " ",3)
						
						targetPlayer.removeBank(money)
						TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', " ^0Shoma az^1 " .. GetPlayerName(target) .. " ^0Mablagh ^2" .. money .. "$ ^0kam kardid!" } })
						TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', " ^0Pool ghadimi ^3" .. GetPlayerName(target) .. " ^1" .. previousmoney .. "$^0 Pool jadid ^2" .. targetPlayer.bank .. "$" } })
						TriggerEvent('DiscordBot:ToDiscord', 'fine', 'Fine Log', GetPlayerName(source), "```css\n" .. GetPlayerName(target) .. " Be Elate " .. reason .. " Be Mablaqe $" .. ESX.Math.GroupDigits(money) .. " Jarime shod\n```",'user', source, true, false)

						TriggerClientEvent('chat:addMessage', -1, {
							template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(255, 131, 0, 0.4); border-radius: 3px;"><i class="fas fa-exclamation-triangle"></i> Punishment<br>  {1}</div>',
							args = { GetPlayerName(source), " ^1" .. GetPlayerName(target) .. "^0 Be Elate ^1^*" .. reason .. "^r^0 Be Mablaqe ^2$" .. ESX.Math.GroupDigits(money) .. "^0 Jarime shod" }
						})
				else
					TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', " ^0Shoma dar ghesmat fine faghat mitavanid adad vared konid!" } })
				end
			else
				TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', " ^0Player mored nazar online nist!" } })
			end
		else
			TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', " ^0Shoma dar ghesmat ID faghat mitavanid adad vared konid!" } })
		end
	else
		TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', " ^0Syntax vared shode eshtebah ast!" } })
	end
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^1SYSTEM', 'Perm Kafi Nadarid' } })
end, {help = "Kam Kardane Pool az Player", params = {{name = "PlayerID", help = "Id Playeri ke Online hast"}, {name = "Price", help = "Mablaqe Jarime"}, {name = "Reason", help = "Dalil Jarime"}}})

RegisterCommand("openinventory", function(source, args, rawCommand)
    local sourceXPlayer = ESX.GetPlayerFromId(source)
    if sourceXPlayer.permission_level >= 20 then
        local target = tonumber(args[1])
        local targetXPlayer = ESX.GetPlayerFromId(target)
        if targetXPlayer ~= nil then
            TriggerClientEvent("esx_inventoryhud:openOtherInventory", source, target, targetXPlayer.name)
        else
            TriggerClientEvent("chatMessage", source, "^1SYSTEM" .. ' ^0Id Vared Shode Eshtebah Ast!')
        end
    else
        TriggerClientEvent("chatMessage", source, "^1SYSTEM " .. ' ^0Permision Kafi Nadarid')
    end
end)

RegisterCommand("sc", function(source, args)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.permission_level >= 1 then
        local target = tonumber(args[1])
        local targetXPlayer = ESX.GetPlayerFromId(target)
        if targetXPlayer ~= nil then
            TriggerClientEvent("Hekson:TakeScreenPlayer", target)
        else
            TriggerClientEvent("chatMessage", source, "^1SYSTEM" .. ' ^0Id Vared Shode Eshtebah Ast!')
        end
    else
        TriggerClientEvent("chatMessage", source, "^1SYSTEM " .. ' ^0Permision Kafi Nadarid')
    end
end)

RegisterCommand("resetaccount", function(source, args)
	local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.permission_level >= 20 then
        if args[1] then
            if args[2] then
				if string.find(args[1], "steam:") == nil then
					local cPlayer = tonumber(args[1])
					local zPlayer = ESX.GetPlayerFromId(cPlayer)
					local hex = zPlayer.identifier
				else
                	local hex = args[1]
				end
                local reason = table.concat(args, " ", 2)

                MySQL.Async.fetchAll('SELECT * FROM users WHERE identifier = @identifier', {
                    ['@identifier'] = hex

                }, function(data)
                    if data[1] then
                        CK({
                        	identifier = data[1].identifier,
                            name = data[1].playerName
                        }, source, reason)
                    else
                        TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}," ^0Player mored nazar vojoud nadarad!")
                    end
                end)
            else
                TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0},
                    " ^0Shoma dar ghesmat dalil chizi vared nakardid!")
            end
        else
            TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}," ^0Shoma dar ghesmat steam hex/id chizi vared nakardid!")
        end
    else
        TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}," ^0Shoma dastresi kafi baraye esfade az in dastor ra nadarid!")
    end
end, false)

function CK(target, iniator, reason)
    local xPlayer = ESX.GetPlayerFromIdentifier(target.identifier)
    if xPlayer then
        DropPlayer(xPlayer.source, "Shoma character kill shodid, lotfan dobare join dahid!")
    end

    MySQL.Async.execute('DELETE FROM addon_account_data WHERE owner = @identifier', {
        ['@identifier'] = target.identifier
    })
    MySQL.Async.execute('DELETE FROM addon_inventory_items WHERE owner = @identifier', {
        ['@identifier'] = target.identifier
    })
    MySQL.Async.execute('DELETE FROM billing WHERE identifier = @identifier', {
        ['@identifier'] = target.identifier
    })
    MySQL.Async.execute('DELETE FROM billing WHERE sender = @identifier', {
        ['@identifier'] = target.identifier
    })
    MySQL.Async.execute('DELETE FROM datastore_data WHERE owner = @identifier', {
        ['@identifier'] = target.identifier
    })
    MySQL.Async.execute('DELETE FROM owned_properties WHERE owner = @identifier', {
        ['@identifier'] = target.identifier
    })
    MySQL.Async.execute('DELETE FROM owned_vehicles WHERE owner = @identifier', {
        ['@identifier'] = target.identifier
    })
    MySQL.Async.execute(
        'UPDATE users SET bank = 0, money = 0, job = "nojob", job_grade = 0, inventory = "[]", loadout = "[]", position = NULL, skin = NULL WHERE identifier = @identifier',
        {
            ['@identifier'] = target.identifier
        })

    TriggerEvent('DiscordBot:ToDiscord', 'resetacc', 'ResetAccount Log', (GetPlayerName(iniator) or iniator) .." accounte " .. target.name .. " ra reset kard be dalil: " .. reason, 'user', true, iniator or 1, false)
    if tonumber(iniator) then
        TriggerClientEvent('chatMessage', iniator, "[SYSTEM]", {255, 0, 0}," ^0Account ^1" .. target.name .. " ^0ba ^2movafaghiat ^0reset shod, Dalil: " .. reason)
    end
    TriggerClientEvent('chatMessage', -1, "[SYSTEM]", {255, 0, 0}," ^0Account ^2" .. target.name .. " ^0be dalil ^1" .. reason .. " ^0reset shod!")
end

RegisterCommand("object", function(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer.permission_level >= 1 then
		if xPlayer.get("aduty") then
			TriggerClientEvent("Hekson_Object:openMenu", source)
		else
			TriggerClientEvent("chatMessage", source, "^1SYSTEM" .. ' ^0Shoma Onduty Nistid!')
		end
    else
        TriggerClientEvent("chatMessage", source, "^1SYSTEM " .. ' ^0Permision Kafi Nadarid')
    end
end)

-- =====================================================
-- /gangs  and  /factions   (permission level 8+ only)
-- =====================================================
local ListMinLevel = 8   -- RP Manager and above

-- Leave empty to list every job in the `jobs` table.
-- Or fill it to show only some, e.g. { 'police', 'ambulance', 'mechanic' }
local FactionJobs = {}

local ListIgnoreJobs = { unemployed = true, nojob = true }

local function ListReply(src, msg)
	if src == 0 then
		print((msg:gsub('%^%d', '')))
	else
		TriggerClientEvent('chat:addMessage', src, { color = { 255, 170, 0 }, multiline = true, args = { '^1SYSTEM', msg } })
	end
end

local function ListCanUse(src)
	if src == 0 then return true end
	local xPlayer = ESX.GetPlayerFromId(src)
	if not xPlayer then return false end
	if tonumber(xPlayer.permission_level) >= ListMinLevel then
		return true
	end
	ListReply(src, '^1Shoma dastresi kafi baraye in dastor nadarid!')
	return false
end

local function ListSend(src, title, lines)
	if #lines == 0 then
		ListReply(src, '^3' .. title .. ': hichi peida nashod.')
		return
	end
	ListReply(src, '^2===== ' .. title .. ' (' .. #lines .. ') =====')
	for i = 1, #lines, 10 do
		ListReply(src, table.concat(lines, '\n', i, math.min(i + 9, #lines)))
	end
end

RegisterCommand('gangs', function(source)
	if not ListCanUse(source) then return end

	-- online members per gang
	local online = {}
	for _, id in ipairs(ESX.GetPlayers()) do
		local xP = ESX.GetPlayerFromId(id)
		if xP and xP.gang and xP.gang.name then
			online[xP.gang.name] = (online[xP.gang.name] or 0) + 1
		end
	end

	-- total members per gang (from users table)
	exports.ghmattimysql:execute('SELECT gang, COUNT(*) AS total FROM users GROUP BY gang', {}, function(counts)
		local total = {}
		for _, c in ipairs(counts or {}) do
			if c.gang then total[c.gang] = c.total end
		end

		exports.ghmattimysql:execute('SELECT * FROM gangs', {}, function(rows)
			rows = rows or {}
			table.sort(rows, function(a, b) return tostring(a.name) < tostring(b.name) end)
			local lines = {}
			for _, r in ipairs(rows) do
				if r.name ~= 'nogang' then
					lines[#lines + 1] = string.format('%s (%s) - Online: %d | Members: %d',
						r.label or r.name, r.name, online[r.name] or 0, total[r.name] or 0)
				end
			end
			ListSend(source, 'GANGS', lines)
		end)
	end)
end, false)

RegisterCommand('factions', function(source)
	if not ListCanUse(source) then return end

	local online = {}
	for _, id in ipairs(ESX.GetPlayers()) do
		local xP = ESX.GetPlayerFromId(id)
		if xP and xP.job and xP.job.name then
			online[xP.job.name] = (online[xP.job.name] or 0) + 1
		end
	end

	local allowed = nil
	if #FactionJobs > 0 then
		allowed = {}
		for _, j in ipairs(FactionJobs) do allowed[j:lower()] = true end
	end

	exports.ghmattimysql:execute('SELECT * FROM jobs', {}, function(rows)
		rows = rows or {}
		table.sort(rows, function(a, b) return tostring(a.name) < tostring(b.name) end)
		local lines = {}
		for _, r in ipairs(rows) do
			if not ListIgnoreJobs[r.name] and (not allowed or allowed[tostring(r.name):lower()]) then
				lines[#lines + 1] = string.format('%s (%s) - Online: %d', r.label or r.name, r.name, online[r.name] or 0)
			end
		end
		ListSend(source, 'FACTIONS', lines)
	end)
end, false)