local Keys = {
  ["ESC"] = 322, ["F1"] = 288, ["F2"] = 289, ["F3"] = 170, ["F5"] = 166, ["F6"] = 167, ["F7"] = 168, ["F8"] = 169, ["F9"] = 56, ["F10"] = 57,
  ["~"] = 243, ["1"] = 157, ["2"] = 158, ["3"] = 160, ["4"] = 164, ["5"] = 165, ["6"] = 159, ["7"] = 161, ["8"] = 162, ["9"] = 163, ["-"] = 84, ["="] = 83, ["BACKSPACE"] = 177,
  ["TAB"] = 37, ["Q"] = 44, ["W"] = 32, ["E"] = 38, ["R"] = 45, ["T"] = 245, ["Y"] = 246, ["U"] = 303, ["P"] = 199, ["["] = 39, ["]"] = 40, ["ENTER"] = 18,
  ["CAPS"] = 137, ["A"] = 34, ["S"] = 8, ["D"] = 9, ["F"] = 23, ["G"] = 47, ["H"] = 74, ["K"] = 311, ["L"] = 182,
  ["LEFTSHIFT"] = 21, ["Z"] = 20, ["X"] = 73, ["C"] = 26, ["V"] = 0, ["B"] = 29, ["N"] = 249, ["M"] = 244, [","] = 82, ["."] = 81,
  ["LEFTCTRL"] = 36, ["LEFTALT"] = 19, ["SPACE"] = 22, ["RIGHTCTRL"] = 70,
  ["HOME"] = 213, ["PAGEUP"] = 10, ["PAGEDOWN"] = 11, ["DELETE"] = 178,
  ["LEFT"] = 174, ["RIGHT"] = 175, ["TOP"] = 27, ["DOWN"] = 173,
  ["NENTER"] = 201, ["N4"] = 108, ["N5"] = 60, ["N6"] = 107, ["N+"] = 96, ["N-"] = 97, ["N7"] = 117, ["N8"] = 61, ["N9"] = 118
}

ESX = nil

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local CurrentActions = 0
local IsJailed = false
local IsInPrison = false
local DisableActions = false
local availableActions = {}
local coolingDown = {}
local isWorking = false
local sessionId = 0
local workId = 0
local releasePending = false
local vassoumodel = "prop_tool_broom"

function dpemote(state)
	TriggerEvent("dpemote:enable",state)
end

RegisterNetEvent("HR_Comserv:TimeToFingerYourSelf")
AddEventHandler("HR_Comserv:TimeToFingerYourSelf", function(Actions)
    TriggerEvent('handappstate',false)
    dpemote(false)
    local playerPed = PlayerPedId()
    sessionId = sessionId + 1
    local thisSession = sessionId
    workId = workId + 1
    isWorking = false
    releasePending = false
    availableActions = {}
    coolingDown = {}
    FillActionTable()
    ApplyPrisonerSkin()
    ESX.Game.Teleport(playerPed, Config.ServiceLocation)
    IsJailed = true
    DisableActions = true
    CurrentActions = math.max(0, math.floor(tonumber(Actions) or 0))
    IsInPrison = true
    Mark(thisSession)
    StartJail(thisSession)
    Citizen.CreateThread(function()
        while CurrentActions > 0 and IsJailed and sessionId == thisSession do
            Citizen.Wait(1000)
            if IsPedInAnyVehicle(playerPed, false) or GetDistanceBetweenCoords(GetEntityCoords(playerPed), Config.ServiceLocation.x, Config.ServiceLocation.y, Config.ServiceLocation.z) > Config.DistanceExtension then
                ClearPedTasksImmediately(playerPed)
                ESX.Game.Teleport(playerPed, Config.ServiceLocation)
            else
                Citizen.Wait(900)
            end
        end
    end)
end)

-- Show every configured point that is not in its individual cooldown.
function FillActionTable()
    availableActions = {}
    for _, action in ipairs(Config.ServiceLocations or {}) do
        if not coolingDown[action] then
            availableActions[#availableActions + 1] = action
        end
    end
end

RegisterNetEvent('HR_Comserv:ReleaseMe')
AddEventHandler('HR_Comserv:ReleaseMe', function()
    if releasePending or not IsJailed then return end
    releasePending = true
    local thisSession = sessionId
    ESX.TriggerServerCallback('HR_Comserv:CanYouReleaseMe', function(iCan)
        if sessionId ~= thisSession then return end
        releasePending = false
        if iCan and CurrentActions <= 0 then
            IsJailed = false
            IsInPrison = false
            CurrentActions = 0
            sessionId = sessionId + 1
            workId = workId + 1
            isWorking = false
            availableActions = {}
            coolingDown = {}
            ESX.Game.Teleport(PlayerPedId(), Config.ReleaseLocation)
            ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
                TriggerEvent('skinchanger:loadSkin', skin)
                TriggerEvent('handappstate', true)
                dpemote(true)
            end)
        end
    end)
end)

local function startAction(action, thisSession)
    if isWorking or not IsJailed or sessionId ~= thisSession then return end
    isWorking = true
    workId = workId + 1
    local thisWork = workId
    coolingDown[action] = true
    FillActionTable()
    DisableActions = true
    ESX.ShowNotification("~y~~h~Kar Baghi Mande: ~g~" .. math.max(0, CurrentActions - 1))

    local playerPed = PlayerPedId()
    local duration = action.type == 'gardening' and 12000 or 10000
    local broom = nil
    if action.type == 'cleaning' then
        local coords = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 0.0, -5.0)
        broom = ESX.Game.SpawnObject(GetHashKey(vassoumodel), vector3(coords.x, coords.y, coords.z))
        ESX.Streaming.RequestAnimDict('amb@world_human_janitor@male@idle_a', function()
            if sessionId ~= thisSession or workId ~= thisWork or not isWorking then return end
            TaskPlayAnim(playerPed, 'amb@world_human_janitor@male@idle_a', 'idle_a', 8.0, -8.0, -1, 0, 0, false, false, false)
            if broom and DoesEntityExist(broom) then
                AttachEntityToEntity(broom, playerPed, GetPedBoneIndex(playerPed, 28422), -0.005, 0.0, 0.0, 360.0, 360.0, 0.0, 1, 1, 0, 1, 0, 1)
            end
        end)
    elseif action.type == 'gardening' then
        TaskStartScenarioInPlace(playerPed, 'world_human_gardener_plant', 0, false)
    end

    SetTimeout(duration, function()
        if broom and DoesEntityExist(broom) then
            DetachEntity(broom, true, true)
            DeleteEntity(broom)
        end
        if not IsJailed or sessionId ~= thisSession or workId ~= thisWork then return end
        ClearPedTasks(playerPed)
        isWorking = false
        DisableActions = false
        CurrentActions = math.max(0, CurrentActions - 1)
        TriggerServerEvent('HR_Comserv:MyActionIsDone')
        local delay = math.max(0, tonumber(Config.MarkerCooldownSeconds) or 30) * 1000
        SetTimeout(delay, function()
            if IsJailed and sessionId == thisSession then
                coolingDown[action] = nil
                FillActionTable()
            end
        end)
    end)
end

function StartJail(thisSession)
    Citizen.CreateThread(function()
        while IsJailed and sessionId == thisSession do
            if CurrentActions > 0 then
                Citizen.Wait(0)
                local coords = GetEntityCoords(PlayerPedId())
                DrawAvailableActions(coords)
                DisableViolentActions()
                if not isWorking then
                    local closest, closestDistance = nil, 1.5
                    for _, action in ipairs(availableActions) do
                        local distance = GetDistanceBetweenCoords(coords, action.coords, true)
                        if distance < closestDistance then
                            closest, closestDistance = action, distance
                        end
                    end
                    if closest then
                        DisplayHelpText('Press ~INPUT_CONTEXT~ to complete community service')
                        if IsControlJustReleased(1, 38) then startAction(closest, thisSession) end
                    end
                end
            else
                Citizen.Wait(500)
                if IsInPrison then TriggerEvent('HR_Comserv:ReleaseMe') end
            end
        end
    end)
end

-- Marker
function Mark(thisSession)
    Citizen.CreateThread(function()
        while IsJailed and sessionId == thisSession do
            Citizen.Wait(0)
            if CurrentActions > 0 and IsJailed == true then
                DrawMarker(1, Config.ServiceLocation.x, Config.ServiceLocation.y, Config.ServiceLocation.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, Config.DistanceExtension*2, Config.DistanceExtension*2, 50.0, 255, 0, 0, 100, false, true, 2, false, false, false, false)
            end
        end
    end)
end

function DisplayHelpText(str)
    SetTextComponentFormat("STRING")
    AddTextComponentString(str)
    DisplayHelpTextFromStringLabel(0, 0, 1, -1)
end

function DrawAvailableActions(playerCoords)
    local drawDistance = tonumber(Config.MarkerDrawDistance) or 100.0
    for _, action in ipairs(availableActions) do
        local coords = action.coords
        if GetDistanceBetweenCoords(playerCoords, coords, true) <= drawDistance then
            DrawMarker(21, coords.x, coords.y, coords.z + 0.35, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 50, 50, 204, 150, false, true, 2, false, nil, nil, false)
        end
    end
end

function DisableViolentActions()
    local playerPed = PlayerPedId()
    if DisableActions == true then
        DisableControlAction(0, Keys['F2'],true)
    end
    DisableControlAction(0, Keys['F1'],true)
	DisableControlAction(0, Keys['F3'],true)
	DisableControlAction(0, Keys['F5'],true)
	DisableControlAction(0, Keys['PAGEUP'], true)
	DisableControlAction(0, Keys['R'], true)
	DisableControlAction(0, Keys['K'], true)	
	DisableControlAction(0, Keys['M'], true)
    DisableControlAction(0, Keys[','], true)
    DisableControlAction(0, Keys['X'], true)
    if Keys['F4'] then DisableControlAction(0, Keys['F4'], true) end
    DisableControlAction(0, Keys['L'], true)
    DisableControlAction(0, Keys['G'], true)
    DisableControlAction(0, Keys['V'], true)
    DisableControlAction(0, Keys['~'], true)
    DisableControlAction(0, Keys['TAB'], true)
    DisableControlAction(2, 37, true)
    DisablePlayerFiring(playerPed,true)
    DisableControlAction(0, 21, true)
    DisableControlAction(0, 106, true)
    DisableControlAction(0, 140, true)
    DisableControlAction(0, 141, true)
    DisableControlAction(0, 142, true)
    DisableControlAction(0, 243, true)
    if IsDisabledControlJustPressed(2, 37) then
        SetCurrentPedWeapon(playerPed,GetHashKey("WEAPON_UNARMED"),true)
    end
    if IsDisabledControlJustPressed(0, 106) then
        SetCurrentPedWeapon(playerPed,GetHashKey("WEAPON_UNARMED"),true)
    end
end


function ApplyPrisonerSkin()
    local playerPed = PlayerPedId()
    if DoesEntityExist(playerPed) then
        Citizen.CreateThread(function()
            TriggerEvent('skinchanger:getSkin', function(skin)
                if skin.sex == 0 then
                    TriggerEvent('skinchanger:loadClothes', skin, Config.Uniforms['prison_wear'].male)
                else
                    TriggerEvent('skinchanger:loadClothes', skin, Config.Uniforms['prison_wear'].female)
                end
            end)
            SetPedArmour(playerPed, 0)
            ClearPedBloodDamage(playerPed)
            ResetPedVisibleDamage(playerPed)
            ClearPedLastWeaponDamage(playerPed)
            ResetPedMovementClipset(playerPed, 0)
        end)
    end
end

