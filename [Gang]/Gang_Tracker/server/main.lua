local Table	= {
	['Cartel'] = {}
}
ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

RegisterServerEvent('esx:playerDropped')
AddEventHandler('esx:playerDropped', function(source, xPlayer)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if xPlayer and Table[xPlayer.gang.name] then
		TriggerClientEvent('gang_tracker:RemovePlayerBlip', -1, xPlayer.gang.name, _source)
		Table[xPlayer.gang.name][_source] = nil
	end

	if Table.Cartel[source] then
		TriggerClientEvent('job_tracker:RemovePlayerBlip', -1, 'Cartel', source)
		Table.Cartel[_source] = nil
	--[[elseif Table.Bang[source] then
		TriggerClientEvent('job_tracker:RemovePlayerBlip', -1, 'Bang', source)
		Table.Bang[_source] = nil
	elseif Table.Ballas[source] then
		TriggerClientEvent('job_tracker:RemovePlayerBlip', -1, 'Ballas', source)
		Table.Ballas[_source] = nil
	elseif Table.SnialoaCartel[source] then
		TriggerClientEvent('job_tracker:RemovePlayerBlip', -1, 'SnialoaCartel', source)
		Table.SnialoaCartel[_source] = nil
	elseif Table.Mafia[source] then
		TriggerClientEvent('job_tracker:RemovePlayerBlip', -1, 'Mafia', source)
		Table.Mafia[_source] = nil
	elseif Table.alpha[source] then
		TriggerClientEvent('job_tracker:RemovePlayerBlip', -1, 'Phantom', source)
		Table.alpha[_source] = nil
	elseif Table.Cartel[source] then
		TriggerClientEvent('job_tracker:RemovePlayerBlip', -1, 'VIKINGS', source)
		Table.Cartel[_source] = nil--]]
	end
end)

RegisterServerEvent('gang_tracker:AddToTable')
AddEventHandler('gang_tracker:AddToTable', function()
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)

	if not Table[xPlayer.gang.name] then
		return
	end
	
	Table[xPlayer.gang.name][_source] = xPlayer.name

	TriggerClientEvent('gang_tracker:InsertBlip', _source, xPlayer.gang.name, Table[xPlayer.gang.name])

	TriggerClientEvent('gang_tracker:AddPlayerBlip', -1, xPlayer.gang.name, xPlayer.name, _source)

end)

RegisterServerEvent('gang_tracker:RemoveFromTable')
AddEventHandler('gang_tracker:RemoveFromTable', function(gang)
	local _source = source

	Table[gang][_source] = nil 

	TriggerClientEvent('gang_tracker:RemovePlayerBlip', -1, gang, _source)

end)


