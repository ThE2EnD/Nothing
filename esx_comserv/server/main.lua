ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local Stuff = {}
local Jails = {}

TriggerEvent('es:addAdminCommand', 'cs', 2, function(source, args, user)
	if Stuff[source] == nil then 
		Stuff[source] = {
			Time = 0
		}
	end
	local xPlayer = ESX.GetPlayerFromId(source)
	local cPlayer = tostring(args[1])
	local zPlayer = ESX.GetPlayerFromId(cPlayer)
	Citizen.CreateThread(function() 
		if os.time() - Stuff[source].Time >= 60 then 
			if args[1] then
				if tonumber(args[2]) then
					if args[3] then
						if string.find(args[1], "steam:") == nil then
							cPlayer = tonumber(args[1])
							zPlayer = ESX.GetPlayerFromId(cPlayer)
							if tonumber(source) == tonumber(cPlayer) then
								TriggerClientEvent('chatMessage', source, "[Punishment]", {255, 0, 0}, " Shoma Nemitavanid Khodetan Ra Jail Bezanid.!")
								return
							end
							if GetPlayerName(cPlayer) then
								Stuff[source].Time = os.time()
								TriggerEvent('HR_Comserv:OnlineJail', xPlayer.source, zPlayer.source, tonumber(args[2]), args[3])
							else
								TriggerClientEvent('chatMessage', source, "[Punishment]", {255, 0, 0}, " Player Mored Nazar Online Nist.!")
							end
						else
							TriggerEvent('HR_Comserv:OfflineJail', args[1], tonumber(args[2]), xPlayer.source, args[3])
						end
					else
						TriggerClientEvent('chatMessage', source, "[Punishment]", {255, 0, 0}, " Shoma Dar Ghesmat Sevemom Dalil Ra Vared Nakardid.")
					end
				else
					TriggerClientEvent('chatMessage', source, "[Punishment]", {255, 0, 0}, " Shoma Dar Ghesmat Dovom Bayad Adad Vared Konid.")
				end
			else
				TriggerClientEvent('chatMessage', source, "[Punishment]", {255, 0, 0}, " Shoma Dar Ghesmat Aval SteamHex Ya ID Vared Nakardid.")
			end
		else
			TriggerClientEvent('chatMessage', source, "[Punishment]", {255, 0, 0}, " Shoma Dar Har 1 Daghighe 1 Nafar Ra Mitavanid Jail Bezanid")
		end
	end)
end, function(source, args, user)
	TriggerClientEvent('chat:addMessage', source, { args = { '^2[Punishment]', ' ^1Shoma Permission Kafi Nadarid!!.' } })
end, {help = "Khadamat Ejtemaei ", params = {{name = "ID / Steam", help = "Steam Hex Or ID"}, {name = "Tedad", help = "Meghdar Khadamat"}, {name = "Dalil", help = "Reason"}}})

AddEventHandler('HR_Comserv:OfflineJail', function(SteamHex, Actions, xAdmin, Reason) 
	local Action = tonumber(Actions)
	local xPlayer = ESX.GetPlayerFromId(xAdmin)
	if xPlayer.identifier == SteamHex then 
		TriggerClientEvent('chatMessage', xAdmin, "[Punishment]", {255, 0, 0}, " Shoma Nemitavanid Khodetan Ra Jail Bezanid.!")
		return
	end
	Citizen.CreateThread(function() 
		MySQL.Async.fetchAll('SELECT playerName FROM users WHERE identifier = @identifier',
		{
			['@identifier'] = SteamHex

		}, function(data)
			if data[1] then
				MySQL.Async.execute('UPDATE users SET comserv = @comserv WHERE identifier = @identifier', 
				{
					['@comserv']    = Action,
					['@identifier'] = SteamHex
				})
				TriggerClientEvent('chat:addMessage', -1, {
					template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(255, 131, 0, 0.4); border-radius: 3px;"><i class="fas fa-exclamation-triangle"></i> ^1[Offline Punishment]<br>  {1}</div>',
					args = { GetPlayerName(xAdmin), '^1' .. data[1].playerName .. '^0 Be Dalile ^2'.. Reason .. ' ^0 Be ^2'.. Actions ..' ^0Khadamat Ejtemaei Admin Jail Shod!' }
				})
				Stuff[xAdmin].Time = os.time()
				SendLog(xAdmin, data[1].playerName, Reason, Actions)
			else
				TriggerClientEvent('chatMessage', xAdmin, "[Punishment]", {255, 0, 0}, " Steam Vared Shode Sahih Nist.")
			end
		end)
	end)
end)

AddEventHandler('HR_Comserv:OnlineJail', function(AdminID, Target, Actions, Reason)
	local Action = tonumber(Actions)
	local xPlayer = ESX.GetPlayerFromId(Target) 
	Jails[Target] = {
		Number = Actions
	}
	TriggerClientEvent('HR_Comserv:TimeToFingerYourSelf', xPlayer.source, Action)
	TriggerClientEvent('chat:addMessage', -1, {
		template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(255, 131, 0, 0.4); border-radius: 3px;"><i class="fas fa-exclamation-triangle"></i> [Punishment]<br>  {1}</div>',
		args = { GetPlayerName(xPlayer.source), '^1' .. GetPlayerName(xPlayer.source) .. '^0 Be Dalile ^2'.. Reason .. ' ^0 Be ^2'.. Actions ..' ^0Khadamat Ejtemaei Admin Jail Shod!' }
	})
	SendLog(AdminID, GetPlayerName(xPlayer.source), Reason, Actions)
end)

AddEventHandler('playerDropped', function()
	if Jails[source] ~= nil  then
		if Jails[source].Number == 0 then
			Jails[source] = nil
			return
		end
	else
		return
	end
	Database(ESX.GetPlayerFromId(source).identifier, Jails[source].Number)
	Jails[source] = nil
end)

function Database(xP, num)
	MySQL.Async.execute('UPDATE users SET comserv = @comserv WHERE identifier = @identifier', 
	{
		['@comserv']    = num,
		['@identifier'] = xP
	})
end

RegisterServerEvent('HR_Comserv:MyActionIsDone')
AddEventHandler('HR_Comserv:MyActionIsDone', function()
	local jail = Jails[source]
	if jail and (tonumber(jail.Number) or 0) > 0 then
		jail.Number = tonumber(jail.Number) - 1
	end
end)

function Table(id, Numb)
	Jails[id] = { 
		Number = tonumber(Numb) or 0
	}
end

ESX.RegisterServerCallback('HR_Comserv:CanYouReleaseMe', function(source, cb)
	if Jails[source] and tonumber(Jails[source].Number) == 0 then
		cb(true)
	else
		cb(false)
	end
end)

ESX.RegisterServerCallback('HR_Comserv:IsInComServ', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)
	Citizen.CreateThread(function()
		MySQL.Async.fetchAll('SELECT comserv FROM users WHERE identifier = @identifier',
		{
			['@identifier'] = xPlayer.identifier

		}, function(data)
			if data[1].comserv > 0 then
				cb(tonumber(data[1].comserv))
				Table(tonumber(source), data[1].comserv)
			elseif data[1].comserv == 0 then
				cb(false)
			end
		end)
	end)
end)

-- Avoid sending player information to the original hard-coded webhook.
-- Add your own trusted logging integration here if needed.
function SendLog(source, target, reason, amount)
    print(('[Comserv] Admin %s assigned %s tasks to %s (%s)'):format(tostring(source), tostring(amount), tostring(target), tostring(reason)))
end
