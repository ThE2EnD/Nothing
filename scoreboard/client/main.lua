local ESX = nil
local visible = false
local focused = false
local lastFetch = 0
local lastPlayers = {}

local function updatePlayerTable(players)
    lastPlayers = players or {}
    local factions, indexes = {}, {}
    local function ensure(kind, name, label)
        if not name or name == '' or name == 'unemployed' or name == 'nojob' or name == 'nogang' then return nil end
        local key = kind .. ':' .. name
        if not indexes[key] then
            local entry = {kind = kind, name = name, label = label or name, count = 0}
            factions[#factions + 1] = entry
            indexes[key] = entry
        end
        return indexes[key]
    end
    for _, faction in ipairs(Config.Factions or {}) do
        ensure(faction.kind or 'job', faction.name, faction.label)
    end
    local police = 0
    for _, player in pairs(lastPlayers) do
        local job = ensure('job', player.job, player.jobLabel)
        if job then job.count = job.count + 1 end
        local gang = ensure('gang', player.gang, player.gangLabel)
        if gang then gang.count = gang.count + 1 end
        if player.job == 'police' then police = police + 1 end
    end
    SendNUIMessage({type = 'updatePlayerJobs', factions = factions, police = police,
        requirements = Config.PoliceRequirements, robberyLabels = Config.RobberyLabels})
end

local function setDisplayed(show)
    if focused ~= show then
        focused = show
        SetNuiFocus(show, show)
    end
    SendNUIMessage({type = 'toggle', action = show})
end

local function closeScoreboard()
    visible = false
    setDisplayed(false)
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
    if visible then closeScoreboard(); return end
    if not ESX or IsPauseMenuActive() then return end
    local playerData = ESX.GetPlayerData() or {}
    if playerData.IsDead == 1 or playerData.IsDead == true then return end
    visible = true
    updatePlayerTable(lastPlayers)
    setDisplayed(true)
    refresh()
end, false)
RegisterKeyMapping('scoreboard', 'Toggle scoreboard', 'keyboard', 'F10')

RegisterNUICallback('close', function(_, cb)
    closeScoreboard()
    cb({ok = true})
end)

CreateThread(function()
    while true do
        if visible then
            local show = not IsPauseMenuActive()
            if focused ~= show then setDisplayed(show) end
            if GetGameTimer() - lastFetch >= math.max(1000, tonumber(Config.RefreshInterval) or 60000) then refresh() end
        end
        Wait(500)
    end
end)

RegisterNetEvent('A-Dev_scoreboard:updateConnectedPlayers')
AddEventHandler('A-Dev_scoreboard:updateConnectedPlayers', updatePlayerTable)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then SetNuiFocus(false, false) end
end)
