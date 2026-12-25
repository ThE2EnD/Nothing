local ESX, playerData = nil, {}
local onDuty, action, pickaxe = false, nil, nil
local workVehicle, spawning, blips = nil, false, {}

local function isMiner()
    return playerData.job and playerData.job.name == Config.Job
end

local function notify(text)
    if ESX then ESX.ShowNotification(text) end
end

local function clearBlips()
    for _, blip in ipairs(blips) do RemoveBlip(blip) end
    blips = {}
end

local function refreshBlips()
    clearBlips()
    if not isMiner() then return end
    for _, entry in ipairs(Config.Blips) do
        local blip = AddBlipForCoord(entry.pos.x, entry.pos.y, entry.pos.z)
        SetBlipSprite(blip, entry.sprite or 67); SetBlipColour(blip, entry.color or 5); SetBlipScale(blip, entry.scale or 0.65)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING'); AddTextComponentString(entry.label); EndTextCommandSetBlipName(blip)
        blips[#blips + 1] = blip
    end
end

local function endAction()
    action = nil
    if pickaxe and DoesEntityExist(pickaxe) then DeleteEntity(pickaxe) end
    pickaxe = nil
    ClearPedTasks(PlayerPedId())
end

local function changeClothes(enabled)
    ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
        if not skin then return end
        if enabled then
            TriggerEvent('skinchanger:loadClothes', skin, skin.sex == 0 and Config.Uniforms.male or Config.Uniforms.female)
        else
            TriggerEvent('skinchanger:loadSkin', skin)
        end
    end)
end

CreateThread(function()
    while not ESX do
        TriggerEvent('esx:getSharedObject', function(shared) ESX = shared end)
        Wait(100)
    end
    playerData = ESX.GetPlayerData() or {}
    refreshBlips()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(data) playerData = data or {}; refreshBlips() end)
RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    playerData.job = job
    if not isMiner() then onDuty = false; if action then endAction() end end
    refreshBlips()
end)

RegisterNetEvent('esx_minerjob:dutyChanged')
AddEventHandler('esx_minerjob:dutyChanged', function(enabled)
    if onDuty ~= enabled then changeClothes(enabled) end
    onDuty = enabled == true
    notify(onDuty and 'You are on duty.' or 'You are off duty.')
end)

local function requestModel(model)
    if not IsModelInCdimage(model) then return false end
    RequestModel(model)
    local deadline = GetGameTimer() + 5000
    while not HasModelLoaded(model) and GetGameTimer() < deadline do Wait(0) end
    return HasModelLoaded(model)
end

local function requestDict(dict)
    RequestAnimDict(dict)
    local deadline = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < deadline do Wait(0) end
    return HasAnimDictLoaded(dict)
end

RegisterNetEvent('esx_minerjob:actionStarted')
AddEventHandler('esx_minerjob:actionStarted', function(kind, duration)
    if action then return end
    local current = {kind = kind, start = GetGameTimer(), duration = math.max(1, tonumber(duration) or 1000), cancelSent = false}
    action = current
    CreateThread(function()
        local ped = PlayerPedId()
        if kind == 'mining' then
            local model = GetHashKey(Config.PickaxeModel)
            if requestModel(model) and action == current then
                local pos = GetEntityCoords(ped)
                pickaxe = CreateObject(model, pos.x, pos.y, pos.z, false, false, false)
                AttachEntityToEntity(pickaxe, ped, GetPedBoneIndex(ped, 57005), 0.09, 0.03, -0.02, -78.0, 13.0, 28.0, false, true, true, true, 0, true)
                SetModelAsNoLongerNeeded(model)
            end
        end
        local dict = kind == 'mining' and 'melee@hatchet@streamed_core' or 'mini@repair'
        local anim = kind == 'mining' and 'plyr_rear_takedown_b' or 'fixing_a_ped'
        if requestDict(dict) and action == current then
            TaskPlayAnim(ped, dict, anim, 8.0, -8.0, -1, 1, 0, false, false, false)
        end
    end)
end)

RegisterNetEvent('esx_minerjob:actionFinished')
AddEventHandler('esx_minerjob:actionFinished', function(ok, message)
    if action then endAction() end
    if message then notify(message) end
end)

local function help(text)
    BeginTextCommandDisplayHelp('STRING'); AddTextComponentSubstringPlayerName(text); EndTextCommandDisplayHelp(0, false, true, -1)
end

local function showLocker()
    ESX.UI.Menu.CloseAll()
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'locker', {
        title = 'DAVIS QUARTZ | Shift office', align = 'top-left', elements = {
            {label = 'Start quarry shift', value = true}, {label = 'End quarry shift', value = false}
        }
    }, function(data, menu)
        TriggerServerEvent('esx_minerjob:setDuty', data.current.value)
        menu.close()
    end, function(data, menu) menu.close() end)
end

local function showProcessing()
    local options = {}
    for id, recipe in pairs(Config.Recipes) do options[#options + 1] = {label = recipe.label, value = id} end
    ESX.UI.Menu.CloseAll()
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'furnace', {
        title = 'QUARRY | Refinery', align = 'top-left', elements = options
    }, function(data, menu)
        local recipe = data.current.value
        menu.close()
        ESX.UI.Menu.Open('dialog', GetCurrentResourceName(), 'furnace_amount', {title = 'Units to refine'}, function(entry, dialog)
            local n = tonumber(entry.value)
            if not n or n % 1 ~= 0 or n < 1 or n > Config.MaxAmount then notify('Enter a valid whole amount.'); return end
            dialog.close(); TriggerServerEvent('esx_minerjob:process', recipe, n)
        end, function(entry, dialog) dialog.close() end)
    end, function(data, menu) menu.close() end)
end

local function showBuyer()
    local options = {}
    local data = ESX.GetPlayerData() or {}
    for _, item in pairs(data.inventory or {}) do
        local price = Config.Prices[item.name]
        if price and item.count and item.count > 0 then
            options[#options + 1] = {label = ('%s ($%s each)'):format(item.label or item.name, price), name = item.name,
                type = 'slider', value = 1, min = 1, max = math.min(item.count, Config.MaxAmount)}
        end
    end
    if #options == 0 then notify('You have nothing to sell.'); return end
    ESX.UI.Menu.CloseAll()
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'buyer', {title='DESERT | Mineral exchange', align='top-left', elements=options},
        function(entry, menu) TriggerServerEvent('esx_minerjob:sell', entry.current.name, entry.current.value); menu.close() end,
        function(entry, menu) menu.close() end)
end

local function showGarage()
    if spawning then return end
    if workVehicle and DoesEntityExist(workVehicle) then
        local ped = PlayerPedId()
        if GetVehiclePedIsIn(ped, false) ~= workVehicle or GetPedInVehicleSeat(workVehicle, -1) ~= ped then
            notify('Enter your work vehicle as the driver to return it.'); return
        end
        ESX.Game.DeleteVehicle(workVehicle); workVehicle = nil; notify('Work vehicle returned.'); return
    end
    if not ESX.Game.IsSpawnPointClear(Config.VehicleSpawn, 3.0) then notify('Vehicle spawn is blocked.'); return end
    spawning = true
    ESX.Game.SpawnVehicle(Config.VehicleModel, Config.VehicleSpawn, Config.VehicleHeading, function(vehicle)
        spawning = false
        if not vehicle or vehicle == 0 then notify('Unable to spawn the work vehicle.'); return end
        workVehicle = vehicle
        SetPedIntoVehicle(PlayerPedId(), vehicle, -1)
    end)
end

local function distance(a, b)
    local x, y, z = a.x - b.x, a.y - b.y, a.z - b.z
    return math.sqrt(x*x + y*y + z*z)
end

CreateThread(function()
    while true do
        local delay = 500
        if ESX and isMiner() then
            if action then
                delay = 0
                local progress = math.min(100, math.floor((GetGameTimer() - action.start) * 100 / action.duration))
                local label = action.kind == 'mining' and 'EXTRACTING' or 'REFINING'
                help(('%s ~y~%d%%~s~ | ~INPUT_FRONTEND_RRIGHT~ cancel'):format(label, math.max(0, progress)))
                if not action.cancelSent and (IsControlJustReleased(0, 194) or IsEntityDead(PlayerPedId())) then
                    action.cancelSent = true
                    TriggerServerEvent('esx_minerjob:cancel')
                end
            else
                local pos = GetEntityCoords(PlayerPedId())
                local best, nearest = nil, Config.InteractionDistance
                local function consider(point, label, func, markerName)
                    local d = distance(pos, point)
                    if d < 15.0 then
                        delay = 0
                        local m = Config.Markers[markerName]
                        local z = m.type == 1 and point.z - 1.0 or point.z + 0.25
                        DrawMarker(m.type, point.x, point.y, z, 0.0,0.0,0.0,0.0,0.0,0.0, 0.8,0.8,0.55, m.r,m.g,m.b,160, false,false,2,false,nil,nil,false)
                    end
                    if d < nearest then nearest, best = d, {label=label, run=func} end
                end
                consider(Config.Locker, 'open the shift office', showLocker, 'locker')
                if onDuty then
                    consider(Config.Furnace, 'refine your ore', showProcessing, 'furnace')
                    consider(Config.Buyer, 'sell refined minerals', showBuyer, 'buyer')
                    consider(Config.Garage, 'collect or return the quarry truck', showGarage, 'garage')
                    for kind, mine in pairs(Config.Mines) do
                        for index, point in ipairs(mine.positions) do
                            local k, i = kind, index
                            consider(point, 'extract ' .. mine.label, function() TriggerServerEvent('esx_minerjob:mine', k, i) end, k)
                        end
                    end
                end
                if best then help('Press ~INPUT_CONTEXT~ to ' .. best.label .. '.'); if IsControlJustReleased(0,38) then best.run() end end
            end
        end
        Wait(delay)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    if action then endAction() end
    clearBlips()
end)
