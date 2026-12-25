
local Table 		= {}
local PlayerData    = {}
local Loaded		= false
local gangs			= {
	'Cartel'
}
ESX                 = nil

Citizen.CreateThread(function()
	while ESX == nil do
	TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
		Citizen.Wait(1)
	end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	PlayerData 	= xPlayer

	while ESX.GetPlayerData() == nil do
		Citizen.Wait(10)
	end
	Loaded = true
end)

RegisterNetEvent('esx_status:setLastStats')
AddEventHandler('esx_status:setLastStats', function()
	Loaded = true
	for i=1,#gangs do
		if PlayerData.gang.name == gangs[i] then
			TriggerServerEvent('gang_tracker:AddToTable')
		end
	end
end)

RegisterNetEvent('esx:setGang')
AddEventHandler('esx:setGang', function(gang)
	for i=1,#gangs do
		if PlayerData.gang.name == gangs[i] then
			TriggerServerEvent('gang_tracker:RemoveFromTable', PlayerData.gang.name)
		end
	end

	PlayerData.gang = gang

	for _, player in ipairs(GetActivePlayers()) do

		local ped = GetPlayerPed(player)
		
		RemoveBlip(GetBlipFromEntity(ped))

	end
	
	Table = {}

	for i=1,#gangs do
		if PlayerData.gang.name == gangs[i] then
			TriggerServerEvent('gang_tracker:AddToTable')
		end
	end
end)

RegisterNetEvent('gang_tracker:InsertBlip')
AddEventHandler('gang_tracker:InsertBlip', function(gang, Users)
	if PlayerData.gang.name == gang then
		local source = GetPlayerServerId(PlayerId())
		Users[source] = nil
		for k,v in pairs(Users) do

			local PlayerId 		= GetPlayerFromServerId(k)
			local playerPed 	= GetPlayerPed(PlayerId)
			local new_blip 		= AddBlipForEntity(playerPed)

			BeginTextCommandSetBlipName("STRING")
			AddTextComponentString(string.gsub(v, "_", " "))
			EndTextCommandSetBlipName(new_blip)
			SetBlipColour(new_blip, 37)
			SetBlipCategory(new_blip, 2)
			SetBlipScale(new_blip, 1.0)
			Table[k] = new_blip
		end
	end
end)

RegisterNetEvent('gang_tracker:AddPlayerBlip')
AddEventHandler('gang_tracker:AddPlayerBlip', function(society, name, player)
	if not Loaded then return end
	if PlayerData.gang.name == society then
		if Table[player] then return end
		if GetPlayerServerId(PlayerId()) == player then return end

		local PlayerId 		= GetPlayerFromServerId(player)
		local playerPed 	= GetPlayerPed(PlayerId)
		local new_blip 		= AddBlipForEntity(playerPed)

		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString(string.gsub(name, "_", " "))
		EndTextCommandSetBlipName(new_blip)
		SetBlipColour(new_blip, 37)
		SetBlipCategory(new_blip, 2)
		SetBlipScale(new_blip, 1.0)
		Table[player] = new_blip

	end
end)

RegisterNetEvent('gang_tracker:RemovePlayerBlip')
AddEventHandler('gang_tracker:RemovePlayerBlip', function(gang, player)
	if not Loaded then return end
	if PlayerData.gang.name == gang then

		if Table[player] then
			RemoveBlip(Table[player])
			Table[player] = nil
		end

	end
end)

