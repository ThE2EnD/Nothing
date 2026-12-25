ESX = nil
local duty = false
local mining = false
local InMarker = false
local isInMarker = false
local menuOpen = false
local spawned = false
local washcoord = Config.ProcessLoc
local PlayerData = {}
local workVehicle, axeObject, animating = nil, nil, false

Citizen.CreateThread(function()
	while ESX == nil do
		TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
		Citizen.Wait(0)
	end

	while ESX.GetPlayerData().job == nil do
		Citizen.Wait(10)
	end

	PlayerData = ESX.GetPlayerData()
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	PlayerData = xPlayer
    blips()
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
	PlayerData.job = job
    if not job or job.name ~= 'miner' then duty = false; mining = false end
    blips()
end)

function blips()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    for _, info in pairs(Config.Blips) do
        if info.blip then RemoveBlip(info.blip); info.blip = nil end
    end
    if PlayerData.job and PlayerData.job.name == "miner" then
        for _, info in pairs(Config.Blips) do
        info.blip = AddBlipForCoord(info.x, info.y, info.z)
        SetBlipSprite(info.blip, info.id)
        SetBlipDisplay(info.blip, 4)
        SetBlipScale(info.blip, 0.6)
        SetBlipColour(info.blip, info.colour)
        SetBlipAsShortRange(info.blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(info.title)
        EndTextCommandSetBlipName(info.blip)
        end
    else
        for _, info in pairs(Config.Blips) do
            if info.blip then RemoveBlip(info.blip); info.blip = nil end
        end
    end
end

Citizen.CreateThread(function()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    while true do
        if PlayerData.job and PlayerData.job.name == "miner" then
            if duty then
                local closeTo = 0
                for k, v in pairs(Config.MiningPositions) do
                    if GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), v.coords, true) <= 2.5 then
                        closeTo = v
                        break
                    end
                end
                if type(closeTo) == 'table' then
                    while duty and PlayerData.job and PlayerData.job.name == "miner" and GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), closeTo.coords, true) <= 2.5 do
                        Wait(0)
                        helpText(Strings['press_mine'])
                        if IsControlJustReleased(0, 38) then
                            local player, distance = ESX.Game.GetClosestPlayer()
                            if distance == -1 or distance >= 1.0 then
                                mining = true
                                SetEntityCoords(PlayerPedId(), closeTo.coords)
                                SetEntityHeading(PlayerPedId(), closeTo.heading)
                                FreezeEntityPosition(PlayerPedId(), true)
                                local model = loadModel(GetHashKey(Config.Objects['pickaxe']))
                                if model then
                                local axe = CreateObject(model, GetEntityCoords(PlayerPedId()), false, false, false)
                                axeObject = axe
                                AttachEntityToEntity(axe, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 57005), 0.09, 0.03, -0.02, -78.0, 13.0, 28.0, false, true, true, true, 0, true)
                                while mining and duty and PlayerData.job and PlayerData.job.name == "miner" and not IsEntityDead(PlayerPedId()) do
                                    Wait(0)
                                    SetCurrentPedWeapon(PlayerPedId(), GetHashKey('WEAPON_UNARMED'))
                                    helpText(Strings['mining_info'])
                                    DisableControlAction(0, 24, true)
                                    if IsDisabledControlJustReleased(0, 24) then
                                        local dict = loadDict('melee@hatchet@streamed_core')
                                        if not dict then ESX.ShowNotification('Mining animation could not be loaded.'); break end
                                        TaskPlayAnim(PlayerPedId(), dict, 'plyr_rear_takedown_b', 8.0, -8.0, -1, 2, 0, false, false, false)
                                        local timer = GetGameTimer() + 800
                                        while GetGameTimer() <= timer do Wait(0) DisableControlAction(0, 24, true) end
                                        ClearPedTasks(PlayerPedId())
                                        TriggerServerEvent('esx_mining:getItem')
                                    elseif IsControlJustReleased(0, 194) then
                                        break
                                    end
                                end
                                mining = false
                                if DoesEntityExist(axe) then DeleteObject(axe) end
                                axeObject = nil
                                else
                                    ESX.ShowNotification('Pickaxe model could not be loaded.')
                                end
                                FreezeEntityPosition(PlayerPedId(), false)
                                if model then SetModelAsNoLongerNeeded(model) end
                            else
                                ESX.ShowNotification(Strings['someone_close'])
                            end
                        end
                    end
                end
                Wait(250)
            else
                Citizen.Wait(500)
            end
        else
            Citizen.Wait(500)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    while true do
        if PlayerData.job and PlayerData.job.name == "miner" then
            if duty then
                local closeTo = 0
                for k, v in pairs(Config.IronPosition) do
                    if GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), v.coords, true) <= 2.5 then
                        closeTo = v
                        break
                    end
                end
                if type(closeTo) == 'table' then
                    while duty and PlayerData.job and PlayerData.job.name == "miner" and GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), closeTo.coords, true) <= 2.5 do
                        Wait(0)
                        helpText(Strings['press_mine'])
                        if IsControlJustReleased(0, 38) then
                            local player, distance = ESX.Game.GetClosestPlayer()
                            if distance == -1 or distance >= 1.0 then
                                mining = true
                                SetEntityCoords(PlayerPedId(), closeTo.coords)
                                SetEntityHeading(PlayerPedId(), closeTo.heading)
                                FreezeEntityPosition(PlayerPedId(), true)

                                local model = loadModel(GetHashKey(Config.Objects['pickaxe']))
                                if model then
                                local axe = CreateObject(model, GetEntityCoords(PlayerPedId()), false, false, false)
                                axeObject = axe
                                AttachEntityToEntity(axe, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 57005), 0.09, 0.03, -0.02, -78.0, 13.0, 28.0, false, true, true, true, 0, true)

                                while mining and duty and PlayerData.job and PlayerData.job.name == "miner" and not IsEntityDead(PlayerPedId()) do
                                    Wait(0)
                                    SetCurrentPedWeapon(PlayerPedId(), GetHashKey('WEAPON_UNARMED'))
                                    helpText(Strings['mining_info'])
                                    DisableControlAction(0, 24, true)
                                    if IsDisabledControlJustReleased(0, 24) then
                                        local dict = loadDict('melee@hatchet@streamed_core')
                                        if not dict then ESX.ShowNotification('Mining animation could not be loaded.'); break end
                                        TaskPlayAnim(PlayerPedId(), dict, 'plyr_rear_takedown_b', 8.0, -8.0, -1, 2, 0, false, false, false)
                                        local timer = GetGameTimer() + 800
                                        while GetGameTimer() <= timer do Wait(0) DisableControlAction(0, 24, true) end
                                        ClearPedTasks(PlayerPedId())
                                        TriggerServerEvent('esx_mining:getItem2')
                                    elseif IsControlJustReleased(0, 194) then
                                        break
                                    end
                                end
                                mining = false
                                if DoesEntityExist(axe) then DeleteObject(axe) end
                                axeObject = nil
                                else
                                    ESX.ShowNotification('Pickaxe model could not be loaded.')
                                end
                                FreezeEntityPosition(PlayerPedId(), false)
                                if model then SetModelAsNoLongerNeeded(model) end
                            else
                                ESX.ShowNotification(Strings['someone_close'])
                            end
                        end
                    end
                end
                Wait(250)
            else
                Citizen.Wait(500)
            end
        else
            Citizen.Wait(500)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    while true do
        Citizen.Wait(0)
        if PlayerData.job and PlayerData.job.name == "miner" then
            if duty then
                local coords = GetEntityCoords(PlayerPedId())
                local distance = #(coords - washcoord)
                if distance < 15.0 then
                    DrawMarker(20, washcoord.x,washcoord.y,washcoord.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5,1.0, 255, 255, 255, 255, false, true, nil, false)
                    if distance < 2.0 then
                        InMarker = true
                    else
                        InMarker = false
                    end
                else
                    InMarker = false
                    Citizen.Wait(500)
                end
                if InMarker then
                    DrawText3D(washcoord.x,washcoord.y,washcoord.z, "~g~E ~w~To Open Menu")
                    if IsControlJustReleased(1, 38) then
                        craftmenu()
                    end
                end
            else
                Citizen.Wait(500)
            end
        else
            Citizen.Wait(500)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    while true do
        Citizen.Wait(0)
        if PlayerData.job and PlayerData.job.name == "miner" then
            if duty then
                local coords = GetEntityCoords(PlayerPedId())
                local distance = #(coords - Config.SellLoc)
                if distance < 15 then
                    DrawMarker(20, Config.SellLoc.x,Config.SellLoc.y,Config.SellLoc.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.0, 255, 255, 255, 255, false, true, nil, false)
                    if distance < 2.0 then
                        isInMarker = true
                    else
                        isInMarker = false
                    end
                else
                    isInMarker = false
                    Citizen.Wait(500)
                end
                if isInMarker then
                    if not menuOpen then
                        DrawText3D(Config.SellLoc.x,Config.SellLoc.y,Config.SellLoc.z, "~g~E ~w~To Sell Items")
                        if IsControlJustReleased(1, 38) then
                            OpenMinerShop()
                        end
                    end
                else
                    menuOpen = false
                end
            else
                Citizen.Wait(500)
            end
        else
            Citizen.Wait(500)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    while true do
        Citizen.Wait(0)
        if PlayerData.job and PlayerData.job.name == "miner" then
            local coords = GetEntityCoords(PlayerPedId())
            local distance = #(coords - Config.ClackLoc)
            if distance < 20 then
                DrawMarker(1, Config.ClackLoc, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.5, 255, 255, 255, 255, false, true, nil, false)
                if distance < 2.0 then
                    TriggerEvent('esx:showHelpNotification', 'Kelid ~INPUT_CONTEXT~ jahat dastresi be ~r~Rakhtkan~s~')
                    if IsControlJustReleased(1, 38) then
                        OpenRakhtkanMenu()
                    end
                end
            else
                Citizen.Wait(500)
            end
        else
            Citizen.Wait(2000)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    while true do
        Citizen.Wait(0)
        if PlayerData.job and PlayerData.job.name == "miner" then
            if duty then
                local coords = GetEntityCoords(PlayerPedId())
                local distance = #(coords - Config.VehLoc)
                if distance < 20 then
                    DrawMarker(36, Config.VehLoc, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.8, 0.8, 0.8, 255, 255, 255, 255, true, false, nil, true)
                    if distance < 2.0 then
                        TriggerEvent('esx:showHelpNotification', 'Kelid ~INPUT_CONTEXT~ jahat dastresi be ~b~Garage~s~')
                        if IsControlJustReleased(1, 38) then
                            if spawned and workVehicle and not DoesEntityExist(workVehicle) then spawned = false; workVehicle = nil end
                            if not spawned then
                                OpenGarageMenu()
                            else
                                ESX.ShowNotification("Shoma ~r~Mashin ~w~ Darid!")
                            end
                        end
                    end
                else
                    Citizen.Wait(2000)
                end
            else
                Citizen.Wait(2000)
            end
        else
            Citizen.Wait(2000)
        end
    end
end)

Citizen.CreateThread(function()
    while not ESX or not ESX.GetPlayerData() or not ESX.GetPlayerData().job do Wait(100) end
    while true do
        Citizen.Wait(0)
        if PlayerData.job and PlayerData.job.name == "miner" then
            if duty then
                local coords = GetEntityCoords(PlayerPedId())
                local distance = #(coords - Config.VehDelLoc)
                if distance < 20  then
                    DrawMarker(1, Config.VehDelLoc, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.5, 2.5, 1.0, 255, 0, 0, 255, false, true, nil, false)
                    if distance < 2.0 and IsPedInAnyVehicle(PlayerPedId(), false) then
                        TriggerEvent('esx:showHelpNotification', 'Kelid ~INPUT_CONTEXT~ jahat bardashtan ~r~park kardan~s~')
                        if IsControlJustReleased(1, 38) then
                            local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                            if veh == workVehicle and GetPedInVehicleSeat(veh, -1) == PlayerPedId() then
                                ESX.Game.DeleteVehicle(veh)
                                workVehicle = nil
                                spawned = false
                            else
                                ESX.ShowNotification('Only your work vehicle can be returned.')
                            end
                        end
                    end
                else
                    Citizen.Wait(2000)
                end
            else
                Citizen.Wait(2000)
            end
        else
            Citizen.Wait(2000)
        end
    end
end)

RegisterNetEvent('esx_mining:dutyResult')
AddEventHandler('esx_mining:dutyResult', function(enabled)
    duty = enabled == true
    if not duty then mining = false end
end)

RegisterNetEvent('esx_mining:doAnimation')
AddEventHandler('esx_mining:doAnimation', function(duration)
    if animating then return end
    animating = true
    ESX.Streaming.RequestAnimDict('mini@repair', function()
        if animating then TaskPlayAnim(PlayerPedId(), 'mini@repair', 'fixing_a_ped', 8.0, 0, -1, 1, 1.0, 0, 0, 0) end
    end)
    local endTime = GetGameTimer() + (tonumber(duration) or 30000)
    while animating and duty and not IsEntityDead(PlayerPedId()) and GetGameTimer() < endTime do
        DisableControlAction(0, 24, true)
        DisableControlAction(0, 25, true)
        Citizen.Wait(0)
    end
    animating = false
    ClearPedTasks(PlayerPedId())
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    if mining then FreezeEntityPosition(PlayerPedId(), false) end
    if mining or animating then ClearPedTasks(PlayerPedId()) end
    mining, animating = false, false
    if axeObject and DoesEntityExist(axeObject) then DeleteObject(axeObject) end
    for _, info in pairs(Config.Blips) do if info.blip then RemoveBlip(info.blip) end end
end)

function craftmenu()
    local elements = {
        {label = 'Sang', value = 'stone'},
        {label = 'Ahan', value = 'iron'}
    }
    ESX.UI.Menu.CloseAll()
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'mine_menu', {
        title = 'Mine Craft',
        align = 'center',
        elements = elements
    }, function(data, menu)
            if data.current.value == 'stone' then
                menu.close()
                Wait(100)
                dialogcraft("washed_stone")
            elseif data.current.value == 'iron' then
                menu.close()
                Wait(100)
                dialogcraft("cuched_iron")
            end
        end,
    function(data, menu)
        menu.close()
    end)
end

function dialogcraft(item)
    ESX.UI.Menu.CloseAll()
	ESX.UI.Menu.Open('dialog', GetCurrentResourceName(), 'mine_dialog', {
		title = "Tedad Item Baraye Tabdil"
	}, function(data, menu)
		local addad = tonumber(data.value)
		if addad and addad % 1 == 0 and addad >= 1 and addad <= Config.MaxTransaction then
			TriggerServerEvent('esx_mining:craftitem', addad, item)
			menu.close()
		else
			ESX.ShowNotification("~r~Shoma Hich Adadi Vared Nakardid!")
		end
	end, function(data, menu)
		menu.close()
	end)
end

function OpenMinerShop()
	ESX.UI.Menu.CloseAll()
	local elements = {}
	menuOpen = true

	for k, v in pairs(ESX.GetPlayerData().inventory) do
		local price = Config.shopItems[v.name]
		if price and v.count > 0 then
			table.insert(elements, {
				label = ('%s - <span style="color:green;">%s</span>'):format(v.label, "$" .. ESX.Math.GroupDigits(price)),
				name = v.name,
				price = price,
				type = 'slider',
				value = 1,
				min = 1,
				max = v.count
			})
		end
	end

	ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'MinerShop', {
		title    = "Miner Shop",
		align    = "center",
		elements = elements
	}, function(data, menu)
		TriggerServerEvent('esx_mining:SellItems', data.current.name, data.current.value)
        menu.close()
        menuOpen = false
	end, function(data, menu)
		menu.close()
		menuOpen = false
	end)
end

function OpenRakhtkanMenu()
    ped = PlayerPedId()
    local elements = {
        {label = 'Lebas Shakhsi', value = 'citizen_wear'},
        {label = 'Lebas Kar', value = 'work_wear'}
    }
    ESX.UI.Menu.CloseAll()
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'rakhtkan_menu', {
        title = 'Rakhtkan',
        align = 'top-left',
        elements = elements
    }, function(data, menu)
            if data.current.value == 'citizen_wear' then
                ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
                    TriggerEvent('skinchanger:loadSkin', skin)
                end)
                TriggerServerEvent('esx_mining:setDuty', false)
                menu.close()
            elseif data.current.value == 'work_wear' then
                ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
                    if skin.sex == 0 then
                        TriggerEvent('skinchanger:loadClothes', skin, Config.Uniforms['work_wear'].male)
                    else
                        TriggerEvent('skinchanger:loadClothes', skin, Config.Uniforms['work_wear'].female)
                    end
                    TriggerServerEvent('esx_mining:setDuty', true)
                    menu.close()
                end)
            end
        end,
    function(data, menu)
        menu.close()
    end)
end

function OpenGarageMenu()
    local elements = {
        {label = 'Spawn Mashin', value = 'spawn_vehicle'}
    }
    ESX.UI.Menu.CloseAll()
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'garage_menu', {
        title = 'Garage',
        align = 'top-left',
        elements = elements
    }, function(data, menu)
            if data.current.value == 'spawn_vehicle' then
                if spawned then menu.close(); return end
                if not ESX.Game.IsSpawnPointClear(Config.VehSpawn, 3.0) then ESX.ShowNotification('Spawn point is blocked.'); return end
                spawned = true
                ESX.Game.SpawnVehicle('utillitruck3', Config.VehSpawn, 174.54, function(vehicle)
                    if not vehicle or vehicle == 0 then spawned = false; return end
                    workVehicle = vehicle
                    SetPedIntoVehicle(PlayerPedId(), vehicle, -1)
                end)
                menu.close()
            end
        end,
    function(data, menu)
        menu.close()
    end)
end

loadModel = function(model)
    if not IsModelInCdimage(model) then return nil end
    RequestModel(model)
    local deadline = GetGameTimer() + 5000
    while not HasModelLoaded(model) and GetGameTimer() < deadline do Wait(0) end
    if HasModelLoaded(model) then return model end
    return nil
end

loadDict = function(dict)
    RequestAnimDict(dict)
    local deadline = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < deadline do Wait(0) end
    if HasAnimDictLoaded(dict) then return dict end
    return nil
end

helpText = function(msg)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

function DrawText3D(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    if not onScreen then return end
    local px,py,pz=table.unpack(GetGameplayCamCoords())
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x,_y)
    local factor = (string.len(text)) / 370
    DrawRect(_x,_y+0.0125, 0.015+ factor, 0.03, 41, 11, 41, 68)
end