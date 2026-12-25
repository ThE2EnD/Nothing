ESX = nil
gangs = {}
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

RegisterNetEvent('gangprop:forceBlip')
AddEventHandler('gangprop:forceBlip', function()
	TriggerClientEvent('gangprop:updateBlip', -1)
end)

ESX.RegisterServerCallback('gangprop:getOnlinePlayers', function(source, cb)
	local xPlayers = ESX.GetPlayers()
	local players  = {}

	for i=1, #xPlayers, 1 do
		local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
		table.insert(players, {
			source     = xPlayer.source,
			identifier = xPlayer.identifier,
			name       = xPlayer.name,
			gang        = xPlayer.gang
		})
	end

	cb(players)
end)

RegisterServerEvent('gangprop:giveWeapon')
AddEventHandler('gangprop:giveWeapon', function(weapon, ammo)
    local xPlayer = ESX.GetPlayerFromId(source)
    xPlayer.addWeapon(weapon, ammo)
end)

RegisterServerEvent("gangprop:setArmor")
AddEventHandler("gangprop:setArmor", function()

  local xPlayer = ESX.GetPlayerFromId(source)
  
  if xPlayer.money >= 8000 then

    xPlayer.removeMoney(8000)
    TriggerClientEvent('setArmorHandler', source)
    TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma ba movafaghiat armor poshidid!")

  else
    TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma pol kafi baraye kharid jelighe zed golule nadarid gheymat jelighe ^8000$ ^0ast!")
  end

end)

ESX.RegisterServerCallback('gangprop:carAvalible', function(source, cb, plate)
  exports.ghmattimysql:scalar('SELECT `stored` FROM `owned_vehicles` WHERE plate = @plate', {
    ['@plate']  = plate
  }, function(stored)
      cb(stored)
  end)
end)

ESX.RegisterServerCallback('gangprop:getCars', function(source, cb)
	local ownedCars = {}
  local xPlayer = ESX.GetPlayerFromId(source)

  MySQL.Async.fetchAll('SELECT * FROM `owned_vehicles` WHERE LOWER(owner) = @gang AND type = \'car\' AND @stored = @stored', {
    ['@player']  = xPlayer.identifier,
    ['@gang']    = string.lower(xPlayer.gang.name),
    ['@stored']  = true
  }, function(data)
    for _,v in pairs(data) do
      local vehicle = json.decode(v.vehicle)
      table.insert(ownedCars, {vehicle = vehicle, stored = v.stored, plate = v.plate})
    end
    cb(ownedCars)
  end)
end)

ESX.RegisterServerCallback('gangprop:getPlayerInventory', function(source, cb)

        local xPlayer = ESX.GetPlayerFromId(source)
        local items   = xPlayer.inventory

         cb({
            items = items,
            dirty_money = xPlayer.dirty_money
        })

 end)

 ESX.RegisterServerCallback('Bernard:getBlips', function(source, cb)
	MySQL.Async.fetchAll('SELECT blip, expire_time FROM `gangs_data` WHERE blip IS NOT NULL AND `expire_time` > NOW()', {}, function(data)
    cb(data)
  end)
end)

ESX.RegisterServerCallback('esx_best:getBlips', function(source, cb)
	MySQL.Async.fetchAll('SELECT blip, expire_time FROM `gangs_data` WHERE blip IS NOT NULL AND `expire_time` > NOW()', {}, function(data)
    cb(data)
  end)
end)