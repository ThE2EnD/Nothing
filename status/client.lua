ESX, PlayerData = nil, {}
local PlayerInfoLoaded = false
local wmug, hmug, xmug, ymug = 0.0, 0.0, 0.0, 0.0
local isPaused, HUDEnabled = true, true
local Visable = false

CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Wait(1)
	end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	PlayerData = xPlayer
	TriggerEvent("gangs:UpdateHudIcon")
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
	PlayerData.job = job
	SetJob({job = PlayerData.job})
end)

RegisterNetEvent('esx:setGang')
AddEventHandler('esx:setGang', function(gang)
	PlayerData.gang = gang
	SetGang({gang = PlayerData.gang})
	TriggerEvent("gangs:UpdateHudIcon")
end)

RegisterNetEvent('gangs:UpdateHudIcon')
AddEventHandler('gangs:UpdateHudIcon', function(source)
ESX.TriggerServerCallback('ReloadData', function(Info) 
local gang = Info.gang
	if gang.name ~= 'nogang' then
		local icon
		ESX.TriggerServerCallback('gangs:getGangData', function(data)
			logo  = data.logo
			SendNUIMessage({action = "setGangIcon", icon = data.logo})
		end, gang.name)
		end
	end)
end)

Citizen.CreateThread(function()
	while true do
		Citizen.Wait(0)
		if IsControlJustReleased(1, 243) then
			ToggleHUD()
			Citizen.Wait(1000)
		end
	end
end)


function ToggleHUD()
	if Visable then
		SendNUIMessage({action = 'toggle'})
		Visable = not Visable
	else
		Visable = not Visable
		-- Toggle
		SendNUIMessage({action = 'toggle'})
	end
end

function SetDisplay(opacity)
	SendNUIMessage({
		action  = 'setHUDDisplay',
		opacity = opacity
	})
end

function SetName(name)
	SendNUIMessage({
		action  = 'setHUDName',
		name = name
	})
end

function SetID(data)
	SendNUIMessage({
		action  = 'setHUDID',
		source = data
	})
end

function SetJob(data)
	SendNUIMessage({action  = 'setHUDJob', job = data})
end

function SetGang(data)
	SendNUIMessage({action  = 'setHUDGang', value = 'show', gang = data})
end

function SetPing(ping)
	SendNUIMessage({
		action  = 'setHUDPing',
		ping = ping
	})
end

function SetData(data)
	SendNUIMessage({
		action  = 'setHUDData',
		data = data
	})
end

function SetStatus(data)
	SendNUIMessage({
		action  = 'setHUDStatus',
		data = data
	})
end


RegisterNetEvent('esx_customui:updateStatus')
AddEventHandler('esx_customui:updateStatus', function(status)
	local ped = GetPlayerPed(-1)
	SetStatus(status)
end)

RegisterNetEvent('moneyUpdate')
AddEventHandler('moneyUpdate', function(money)
  	SendNUIMessage({action = "setHUDCash", money = '$'..ESX.Math.GroupDigits(money)})
end)


-- Update HUD Data
CreateThread(function()
	while true do
		Wait(1000)
		local playerPed  = PlayerPedId()
		local prevHealth = (GetEntityHealth(playerPed)-100)
		local armor = GetPedArmour(playerPed)
		SetData({health = prevHealth, armor = armor})
	end
end)

-- Pause Menu
CreateThread(function()
	while true do
		Wait(300)

		if IsPauseMenuActive() and not isPaused and HUDEnabled then
			isPaused = true
			SetDisplay(0.0)
		elseif not IsPauseMenuActive() and isPaused and HUDEnabled then
			isPaused = false
			SetDisplay(1.0)
		end
	end
end)

RegisterCommand('reload', function()
    ESX.TriggerServerCallback('ReloadData', function(Info) 
        SetName((Info.name):gsub('_', ' '))
        local playerPed  = PlayerPedId()
        local prevHealth = (GetEntityHealth(playerPed)-100)
        local armor = GetPedArmour(playerPed)
        SetData({health = prevHealth, armor = armor})
        SetID(tostring(GetPlayerServerId(PlayerId())))
        SetJob({job = Info.job})
        SetGang({gang = Info.gang})
        SendNUIMessage({action = "setHUDCash", money = '$'..ESX.Math.GroupDigits(Info.money)})
		TriggerEvent("gangs:UpdateHudIcon")
    end)
end)


AddEventHandler('skinchanger:modelLoaded', function()
	while not PlayerData.name do
		Wait(100)
	end

	Wait(5000)

	while not HasPedHeadBlendFinished(PlayerPedId()) do
		Wait(10)
	end

	if not PlayerInfoLoaded then
		SetName((PlayerData.name):gsub('_', ' '))
		SetID(tostring(GetPlayerServerId(PlayerId())))
		SetJob({job = PlayerData.job})
		SetGang({gang = PlayerData.gang})
		SendNUIMessage({action = "setHUDCash", money = '$'..ESX.Math.GroupDigits(PlayerData.money)})
		PlayerInfoLoaded = true
	end

	mugshot, mugTxd = ESX.Game.GetPedMugshot(PlayerPedId(), true)
end)

AddEventHandler('sr:triggerLoadingScreen', function()
    SetDisplay(1.0)
end)


RegisterNetEvent('sr:toggleHUD')
AddEventHandler('sr:toggleHUD', function()
	if not isPaused then
		HUDEnabled = not HUDEnabled
		if HUDEnabled then
			SetDisplay(1.0)
		else
			SetDisplay(0.0)
		end
	end
end)


-- Give players a way to completely hide the HUD without another resource.
RegisterCommand('hud', function()
	TriggerEvent('sr:toggleHUD')
end, false)


RegisterNetEvent('status:updatePing')
AddEventHandler('status:updatePing', function(ping)
  SendNUIMessage({action = "ping", value = ping})
end)


AddEventHandler('onResourceStop', function(resource)
	if resource == GetCurrentResourceName() then
		for i=1, 35 do
			UnregisterPedheadshot(i)
		end
	end
end)

AddEventHandler('onResourceStart', function(resource)
	if resource == GetCurrentResourceName() then
		local sleep = 2000
		Wait(sleep)
		ExecuteCommand("reload")
	end
end)