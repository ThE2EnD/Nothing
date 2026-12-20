local ESX = nil

local function getESX()
    if not ESX then TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end) end
    return ESX
end

local function hasPhone(player)
    if not player or not player.getInventoryItem then return false end
    local item = player.getInventoryItem(Config.PhoneItem or 'phone')
    return item and (tonumber(item.count) or 0) > 0 or false
end

RegisterNetEvent('Cx_streetlabel:spawned')
AddEventHandler('Cx_streetlabel:spawned', function()
    local playerId = source
    if not Config.RequirePhone then
        TriggerClientEvent('Cx_streetlabel:addGPS', playerId)
        return
    end
    CreateThread(function()
        -- A normal playerSpawned may arrive before ESX has created the player.
        for _ = 1, 20 do
            local framework = getESX()
            local player = framework and framework.GetPlayerFromId(playerId)
            if player then
                TriggerClientEvent(hasPhone(player) and 'Cx_streetlabel:addGPS' or 'Cx_streetlabel:removeGPS', playerId)
                return
            end
            Wait(500)
        end
    end)
end)

local function itemName(item)
    return type(item) == 'table' and item.name or item
end

AddEventHandler('esx:onAddInventoryItem', function(playerId, item, count)
    if Config.RequirePhone and itemName(item) == (Config.PhoneItem or 'phone') then
        local amount = tonumber(count) or (type(item) == 'table' and tonumber(item.count))
        if not amount or amount > 0 then TriggerClientEvent('Cx_streetlabel:addGPS', playerId) end
    end
end)

AddEventHandler('esx:onRemoveInventoryItem', function(playerId, item, count)
    if not Config.RequirePhone or itemName(item) ~= (Config.PhoneItem or 'phone') then return end
    local amount = tonumber(count) or (type(item) == 'table' and tonumber(item.count))
    if amount == nil then
        local framework = getESX()
        local player = framework and framework.GetPlayerFromId(playerId)
        if not player then return end
        if not hasPhone(player) then TriggerClientEvent('Cx_streetlabel:removeGPS', playerId) end
    elseif amount <= 0 then
        TriggerClientEvent('Cx_streetlabel:removeGPS', playerId)
    end
end)
