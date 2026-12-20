local ESX = nil
local connectedPlayers = {}
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local function publish()
    TriggerClientEvent('A-Dev_scoreboard:updateConnectedPlayers', -1, connectedPlayers)
end

local function addPlayer(xPlayer)
    if not xPlayer or not xPlayer.source then return end
    local id = xPlayer.source
    connectedPlayers[id] = {
        id = id,
        name = xPlayer.name,
        ping = GetPlayerPing(id),
        job = xPlayer.job and xPlayer.job.name or nil,
        jobLabel = xPlayer.job and xPlayer.job.label or nil,
        gang = xPlayer.gang and xPlayer.gang.name or nil,
        gangLabel = xPlayer.gang and xPlayer.gang.label or nil
    }
end

ESX.RegisterServerCallback('A-Dev_scoreboard:getConnectedPlayers', function(source, cb)
    cb(connectedPlayers)
end)

AddEventHandler('esx:setJob', function(playerId, job)
    if connectedPlayers[playerId] and job then
        connectedPlayers[playerId].job = job.name
        connectedPlayers[playerId].jobLabel = job.label
        publish()
    end
end)

-- Custom ESX gang systems commonly emit this event; systems using a different
-- event or data structure must adapt it here.
AddEventHandler('esx:setGang', function(playerId, gang)
    if connectedPlayers[playerId] and gang then
        connectedPlayers[playerId].gang = gang.name
        connectedPlayers[playerId].gangLabel = gang.label
        publish()
    end
end)

AddEventHandler('esx:playerLoaded', function(playerId, xPlayer)
    addPlayer(xPlayer)
    publish()
end)

AddEventHandler('esx:playerDropped', function(playerId)
    connectedPlayers[playerId] = nil
    publish()
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    CreateThread(function()
        Wait(1000)
        for _, id in ipairs(ESX.GetPlayers()) do
            addPlayer(ESX.GetPlayerFromId(id))
        end
        publish()
    end)
end)

ESX.RegisterServerCallback('A-Dev_scoreboard:getInfo', function(source, cb)
    local admins = 0
    for _, id in ipairs(ESX.GetPlayers()) do
        local player = ESX.GetPlayerFromId(id)
        if player and (tonumber(player.permission_level) or 0) >= 1 then
            admins = admins + 1
        end
    end
    cb({admins = admins, players = #GetPlayers()})
end)
