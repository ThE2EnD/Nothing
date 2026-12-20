local ESX = nil
local visible = false
local lastFetch = 0
local jobs = {ems = 0, police = 0, mechanic = 0, weazel = 0, sheriff = 0, taxi = 0}

local function updatePlayerTable(players)
    local counts = {ems = 0, police = 0, mechanic = 0, weazel = 0, sheriff = 0, taxi = 0}
    for _, player in pairs(players or {}) do
        local job = player.job == 'ambulance' and 'ems' or player.job
        if job and counts[job] ~= nil then
            counts[job] = counts[job] + 1
        end
    end
    jobs = counts
    SendNUIMessage({type = 'updatePlayerJobs', jobs = jobs, requirements = Config.PoliceRequirements})
end

local function refresh()
    if not ESX then return end
    lastFetch = GetGameTimer()
    ESX.TriggerServerCallback('A-Dev_scoreboard:getInfo', function(data)
        if data then SendNUIMessage({type = 'updateInfo', data = data}) end
    end)
    ESX.TriggerServerCallback('A-Dev_scoreboard:getConnectedPlayers', function(players)
        updatePlayerTable(players)
    end)
end

CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Wait(100)
    end
end)

RegisterCommand('scoreboard', function()
    if not ESX then return end
    local playerData = ESX.GetPlayerData() or {}
    if playerData.IsDead == 1 then return end
    visible = not visible
    SendNUIMessage({type = 'toggle', action = visible and not IsPauseMenuActive()})
    if visible then
        SendNUIMessage({type = 'updatePlayerJobs', jobs = jobs, requirements = Config.PoliceRequirements})
        refresh()
    end
end, false)
RegisterKeyMapping('scoreboard', 'Toggle scoreboard', 'keyboard', 'F10')

CreateThread(function()
    local wasPaused = false
    while true do
        if visible then
            local paused = IsPauseMenuActive()
            if paused ~= wasPaused then
                wasPaused = paused
                SendNUIMessage({type = 'toggle', action = not paused})
            end
            if GetGameTimer() - lastFetch >= math.max(1000, tonumber(Config.RefreshInterval) or 60000) then
                refresh()
            end
            Wait(500)
        else
            wasPaused = false
            Wait(500)
        end
    end
end)

RegisterNetEvent('A-Dev_scoreboard:updateConnectedPlayers')
AddEventHandler('A-Dev_scoreboard:updateConnectedPlayers', updatePlayerTable)
