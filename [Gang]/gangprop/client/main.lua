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

local set                       = false
local PlayerData                = {}
local GUI                       = {}
local HasAlreadyEnteredMarker   = false
local LastStation               = nil
local LastPart                  = nil
local LastEntity                = nil
local CurrentAction             = nil
local CurrentActionMsg          = ''
local CurrentActionData         = {}
local allBlip                   = {}
local Data                      = {}
local blipGangs                 = {}
local blipsGangs                = {}

ESX                             = nil
GUI.Time                        = 0

Citizen.CreateThread(function()
while ESX == nil do
  TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
  Citizen.Wait(0)
end
end)

local inCapture = false

AddEventHandler('capture:inCapture', function(bool)
	inCapture = bool
end)

function OpenCloakroomMenu()

  local elements = {
    {label = _U('citizen_wear'), value = 'citizen_wear'},
    {label = 'Lebas Gang', value = 'gang_wear'}
  }

  ESX.UI.Menu.CloseAll()

  ESX.UI.Menu.Open(
    'default', GetCurrentResourceName(), 'cloakroom',
    {
      title    = _U('cloakroom'),
      align    = 'top-left',
      elements = elements,
    },
    function(data, menu)
      menu.close()

      ESX.TriggerServerCallback('esx_skin:getGangSkin', function(skin, gangSkin)
        if data.current.value == 'citizen_wear' then
            TriggerEvent('skinchanger:loadSkin', skin)
            TriggerEvent('esx:restoreLoadout')
        elseif data.current.value == 'gang_wear' then
          if skin.sex == 0 then
            TriggerEvent('skinchanger:loadClothes', skin, gangSkin.skin_male)
          else
            TriggerEvent('skinchanger:loadClothes', skin, gangSkin.skin_female)
          end
        end
      end)
      CurrentAction     = 'menu_cloakroom'
      CurrentActionMsg  = _U('open_cloackroom')
      CurrentActionData = {}

    end,
    function(data, menu)

      menu.close()

      CurrentAction     = 'menu_cloakroom'
      CurrentActionMsg  = _U('open_cloackroom')
      CurrentActionData = {}
    end
)

end

function OpenArmoryMenu(station)
  local station = station
  --local elements = {}
  --if PlayerData.gang.grade >= Data.armory_access then table.insert(elements, {label = 'Inventory Gang',  value = 'property_inventory'}) end
  --if PlayerData.gang.grade >= Data.vest_access then table.insert(elements, {label = _U('get_armor'),  value = 'get_armor'}) end

   local elements = {
    {label = 'Inventory Gang', value = 'property_inventory'},
    {label = 'Gereftan Armor',  value = 'get_armor'}
  }
  
  ESX.UI.Menu.CloseAll()

  ESX.UI.Menu.Open(
  'default', GetCurrentResourceName(), 'armory',
  {
    title    = _U('armory'),
    align    = 'top-left',
    elements = elements,
  },
  function(data, menu)

  if data.current.value == "property_inventory" then
	if PlayerData.gang.grade >= Data.armory_access then
      menu.close()
      OpenGangInventoryMenu(station)
    else
      ESX.ShowNotification("~h~Shoma Ejaze Dastresi Be Armory Nadarid")
    end
  elseif data.current.value == 'get_armor' then
	if PlayerData.gang.grade >= Data.vest_access then
		local ped = GetPlayerPed(-1)
		local armor = GetPedArmour(ped)

		if armor >= Data.bulletproof then
		  ESX.ShowNotification("~g~Armor shoma por ast nemitavanid dobare armor kharidari konid!")
		else
		  TriggerServerEvent("gangprop:setArmor", source)
		end
	else
      ESX.ShowNotification("~h~Shoma Ejaze Gereftan Armor Nadarid")
    end
  end

  end,
  function(data, menu)

    menu.close()

    CurrentAction     = 'menu_armory'
    CurrentActionMsg  = _U('open_armory')
    CurrentActionData = {station = station}
  end)

end

function OpenGangInventoryMenu(station)
	ESX.TriggerServerCallback(
		"gangs:getPropertyInventory",
    function(inventory)
			TriggerEvent("esx_inventoryhud:openGangInventory", inventory)
		end,
		station
	)
end

function ListOwnedCarsMenu()
	local elements = {}
	
	table.insert(elements, {label = '| Pelak | Esm Mashin |'})

	ESX.TriggerServerCallback('gangprop:getCars', function(ownedCars)
		if #ownedCars == 0 then
			ESX.ShowNotification('Mashini dar Garage nadarid!')
		else
      for _,v in pairs(ownedCars) do
        if v.stored then
          local hashVehicule = v.vehicle.model
          local aheadVehName = GetDisplayNameFromVehicleModel(hashVehicule)
          local plate        = v.plate
          local labelvehicle
          labelvehicle = '| '..plate..' | '..aheadVehName..' |'
				  table.insert(elements, {label = labelvehicle, value = v})          
				end
			end
		end
		
		ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'spawn_owned_car', {
			title    = 'Gang Parking',
			align    = 'top-left',
			elements = elements
		}, function(data, menu)
			if data.current.value.stored then
        menu.close()
        Wait(math.random(0,500))
        ESX.TriggerServerCallback('gangprop:carAvalible', function(avalibele)
          if avalibele then        
            SpawnVehicle(data.current.value.vehicle, data.current.value.plate)
          else
            ESX.ShowNotification('In Mashin Qablan az Parking Dar amade ast')
          end
        end, data.current.value.plate)
			else
				ESX.ShowNotification(_U('car_is_impounded'))
			end
		end, function(data, menu)
			menu.close()
		end)
	end)
end

-- Spawn Cars
function SpawnVehicle(vehicle, plate)
  local shokol = GetClosestVehicle(Data.vehspawn.x,  Data.vehspawn.y,  Data.vehspawn.z,  3.0,  0,  71)
  if not DoesEntityExist(shokol) then
    ESX.Game.SpawnVehicle(vehicle.model, {
      x = Data.vehspawn.x,
      y = Data.vehspawn.y,
      z = Data.vehspawn.z + 1
    }, Data.vehspawn.a, function(callback_vehicle)
      ESX.Game.SetVehicleProperties(callback_vehicle, vehicle)
      SetVehRadioStation(callback_vehicle, "OFF")

      SetVehicleEngineHealth(callback_vehicle, vehicle["engineHealth"] and vehicle["engineHealth"] + 0.0 or 1000.0)
			SetVehicleBodyHealth(callback_vehicle, vehicle["bodyHealth"] and vehicle["bodyHealth"] + 0.0 or 1000.0)
			SetVehicleFuelLevel(callback_vehicle, vehicle["fuelLevel"] and vehicle["fuelLevel"] + 0.0 or 1000.0)

			if vehicle["windows"] then
				for windowId = 1, 13, 1 do
					if vehicle["windows"][windowId] == false then
						SmashVehicleWindow(callback_vehicle, windowId)
					end
				end
			end

			if vehicle["tyres"] then
				for tyreId = 1, 7, 1 do
					if vehicle["tyres"][tyreId] ~= false then
						SetVehicleTyreBurst(callback_vehicle, tyreId, true, 1000)
					end
				end
			end

			if vehicle["doors"] then
				for doorId = 0, 5, 1 do
					if vehicle["doors"][doorId] ~= false then
						SetVehicleDoorBroken(callback_vehicle, doorId - 1, true)
					end
				end
			end

      TaskWarpPedIntoVehicle(GetPlayerPed(-1), callback_vehicle, -1)
    end)
    
    TriggerServerEvent('esx_advancedgarage:setVehicleState', plate, false)
  else
    ESX.ShowNotification('Mahale Spawn mashin ro Khali konid')
  end
end

function OpenGangActionsMenu()
  ESX.UI.Menu.CloseAll()    
  
  local elements = {
	  {label = "Search Kardan", value = 'search_player'},
    {label = "Zadan Dastband",        value = 'handcuff'},
    {label = "Baz Kardan Dastband",              value = 'uncuff'},
    {label = "Darg/UnDrag Kardan",            value = 'drag'},
    {label = "Gozashtan Shakhs Dar Mashin",  value = 'put_in_vehicle'},
    {label = "Biron Avordan Shakhs Az Mashin", value = 'out_the_vehicle'},
	{label = 'Invite Member', value = 'manage_user'}
  }
  ESX.UI.Menu.Open(
  'default', GetCurrentResourceName(), 'citizen_interaction',
  {
    title    = "RL RP Gang Menu",
    align    = 'top-left',
    elements = elements
  },
  function(data2, menu2)

    local player, distance = ESX.Game.GetClosestPlayer()
    local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()

      if data2.current.value == 'handcuff' then
        playerPed = GetPlayerPed(-1)
        SetCurrentPedWeapon(playerPed, GetHashKey('WEAPON_UNARMED'), true) -- unarm player
        local target, distance = ESX.Game.GetClosestPlayer()
        playerheading = GetEntityHeading(GetPlayerPed(-1))
        playerlocation = GetEntityForwardVector(PlayerPedId())
        playerCoords = GetEntityCoords(GetPlayerPed(-1))
        local target_id = GetPlayerServerId(target)
        if distance ~= -1 and distance <= 2.0 then
          TriggerServerEvent('3dme:shareDisplay', "Be fard dastband mizane", true)
          TriggerServerEvent('esx_policejob:requestarrest', target_id, playerheading, playerCoords, playerlocation)
        else
          ESX.ShowNotification('Shakhsi nazdik shoma nist')
        end
      elseif data2.current.value == 'uncuff' then
        playerPed = GetPlayerPed(-1)
        SetCurrentPedWeapon(playerPed, GetHashKey('WEAPON_UNARMED'), true) -- unarm player
        local target, distance = ESX.Game.GetClosestPlayer()
        playerheading = GetEntityHeading(GetPlayerPed(-1))
        playerlocation = GetEntityForwardVector(PlayerPedId())
        playerCoords = GetEntityCoords(GetPlayerPed(-1))
        local target_id = GetPlayerServerId(target)
        if distance ~= -1 and distance <= 2.0 then
          TriggerServerEvent('3dme:shareDisplay', "Dastband fard ro baaz mikone", true)
          TriggerServerEvent('esx_policejob:requestreleases', target_id, playerheading, playerCoords, playerlocation)
        else
          ESX.ShowNotification('Shakhsi nazdik shoma nist')
        end
      elseif data2.current.value == 'drag' then
        if distance ~= -1 and distance <= 2.0 then
          TriggerServerEvent('3dme:shareDisplay', "Bazoye fard ro migire/vel mikone", true)
          TriggerServerEvent('esx_policejob:drag', GetPlayerServerId(closestPlayer))
        else
          ESX.ShowNotification('Shakhsi nazdik shoma nist')
        end
      elseif data2.current.value == 'put_in_vehicle' then
        if distance ~= -1 and distance <= 2.0 then
          TriggerServerEvent('3dme:shareDisplay', "Fard ro dakhel mashin mizare", true)
          TriggerServerEvent('esx_policejob:putInVehicle', GetPlayerServerId(closestPlayer))
        else
          ESX.ShowNotification('Shakhsi nazdik shoma nist')
        end
      elseif data2.current.value == 'out_the_vehicle' then
        if distance ~= -1 and distance <= 2.0 then
          TriggerServerEvent('3dme:shareDisplay', "Fard ro az mashin kharej mikone", true)
					TriggerServerEvent('esx_policejob:OutVehicle', GetPlayerServerId(closestPlayer))
        else
          ESX.ShowNotification('Shakhsi nazdik shoma nist')
        end
      elseif data2.current.value == "search_player" then
        if Data.search then
          if distance ~= -1 and distance <= 3.0 then
            TriggerServerEvent('3dme:shareDisplay', "Shoro be gashtan fard mikone", true)
            OpenBodySearchMenu(closestPlayer)
          else
            ESX.ShowNotification('Shakhsi nazdik shoma nist')
          end
        else
          ESX.ShowNotification('Gang Shoma Ghabeliyat Search Nadarad')
        end
     elseif data2.current.value == "manage_user" then
      if PlayerData.gang.grade >= Data.invite_access  then 
        TriggerEvent('gangs:openInviteF5', PlayerData.gang.name, function(data, menu)
          menu.close()
          CurrentAction     = 'menu_boss_actions'
          CurrentActionMsg  = _U('open_bossmenu')
          CurrentActionData = {}
        end)
      else
        ESX.ShowNotification('Rank Shoma Ejaze Invite Member Nadarad')
      end
    end
  end,
  function(data2, menu2)
    menu2.close()
  end)
end

function OpenBodySearchMenu(player)

  ESX.TriggerServerCallback('esx:getOtherPlayerDataCard', function(data)

		local elements = {}
		table.insert(elements, {label = '--- Money ---', value = nil})
    table.insert(elements, {
      label = 'Pol: $' .. ESX.Math.GroupDigits(data.money),
      value = 'noone',
      itemType = 'item_money',
      amount = data.money
    })
	
		table.insert(elements, {label = _U('guns_label'), value = nil})

		for i=1, #data.weapons, 1 do
			table.insert(elements, {
				label    = _U('confiscate_weapon', ESX.GetWeaponLabel(data.weapons[i].name), data.weapons[i].ammo),
				value    = data.weapons[i].name,
				itemType = 'item_weapon',
				amount   = data.weapons[i].ammo
			})
		end

		table.insert(elements, {label = _U('inventory_label'), value = nil})

		for i=1, #data.inventory, 1 do
			if data.inventory[i].count > 0 then
				table.insert(elements, {
				label    = _U('confiscate_inv', data.inventory[i].count, data.inventory[i].label),
				value    = data.inventory[i].name,
				itemType = 'item_standard',
				amount   = data.inventory[i].count
				})
			end
		end


		ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'body_search',
		{
			title    = _U('search'),
			align    = 'top-left',
			elements = elements,
		},
		function(data, menu)

			local itemType = data.current.itemType
			local itemName = data.current.value
			local amount   = data.current.amount

			if data.current.value ~= nil then
				TriggerServerEvent('esx:confiscatePlayerItem', GetPlayerServerId(player), itemType, itemName, amount)
				OpenBodySearchMenu(player)
			end

		end, function(data, menu)
			menu.close()
		end)

	end, GetPlayerServerId(player))

end

function OpenBuyWeaponsMenu(gang)
  local elements = { 
    {label = 'SwitchBlade - $30000',      value = 'WEAPON_SWITCHBLADE'},
    {label = 'CombatPistol - $125000',     value = 'WEAPON_COMBATPISTOL'},
    {label = 'Pistol50 - $100000',         value = 'WEAPON_PISTOL50'},
    {label = 'MicroSMG - $350000',      value = 'WEAPON_MICROSMG'},
    {label = 'SMG - $400000',      value = 'WEAPON_SMG'},
    {label = 'AssaultRifle - $500000',    value = 'WEAPON_ASSAULTRIFLE'},
    {label = 'Tommygun - $2000000',    value = 'WEAPON_GUSENBERG'}
  }

  ESX.UI.Menu.Open(
    'default', GetCurrentResourceName(), 'armory_buy_weapons',
    {
      title    = _U('buy_weapon_menu'),
      align    = 'top-left',
      elements = elements,
    },
    function(data, menu)
      TriggerServerEvent('gangs:buy', data.current.value, 'Mafia')
      OpenBuyWeaponsMenu(gang)
    end,
    function(data, menu)
      menu.close()
    end
  )
end

function OpenGetStocksMenu(gang)
local gang = gang

 ESX.TriggerServerCallback('gangs:getStockItems', function(items)

   -- print(json.encode(items))

  local elements = {}

  table.insert(elements, {label = items.dirty_money .. "$ Pool Kasif", value = items.dirty_money})

  for i=1, #items, 1 do
    table.insert(elements, {label = 'x' .. items[i].count .. ' ' .. items[i].label, value = items[i].name})
  end

   ESX.UI.Menu.Open(
    'default', GetCurrentResourceName(), 'stocks_menu',
    {
      title    = _U('gang_stock'),
      elements = elements
    },
    function(data, menu)

       local itemName = data.current.value

       ESX.UI.Menu.Open(
        'dialog', GetCurrentResourceName(), 'stocks_menu_get_item_count',
        {
          title = _U('quantity')
        },
        function(data2, menu2)

          local count = tonumber(data2.value)

          if count == nil then
            ESX.ShowNotification(_U('quantity_invalid'))
          else
            menu2.close()
            menu.close()
            TriggerServerEvent('gangs:getStockItem', gang, itemName, count)
            OpenGetStocksMenu(gang)
          end

         end,
        function(data2, menu2)
          menu2.close()
        end
      )

     end,
    function(data, menu)
      menu.close()
    end
  )

 end, gang)

end

function OpenPutStocksMenu(station)
local gang = station

 ESX.TriggerServerCallback('gangprop:getPlayerInventory', function(inventory)

   local elements = {}

   table.insert(elements, {label = inventory.dirty_money .. "$ Pool Kasif", type = 'item_dirty_money', value = inventory.dirty_money})

   for i=1, #inventory.items, 1 do

     local item = inventory.items[i]

     if item.count > 0 then
      table.insert(elements, {label = item.label .. ' x' .. item.count, type = 'item_standard', value = item.name})
    end

   end

   ESX.UI.Menu.Open(
    'default', GetCurrentResourceName(), 'stocks_menu',
    {
      title    = _U('inventory'),
      elements = elements
    },
    function(data, menu)

       local itemName = data.current.value

       ESX.UI.Menu.Open(
        'dialog', GetCurrentResourceName(), 'stocks_menu_put_item_count',
        {
          title = _U('quantity')
        },
        function(data2, menu2)

          local count = tonumber(data2.value)

          if count == nil then
            ESX.ShowNotification(_U('quantity_invalid'))
          else
            menu2.close()
            menu.close()

            TriggerServerEvent('gangs:putStockItems', gang, itemName, count)
            OpenPutStocksMenu(station)
          end

         end,
        function(data2, menu2)
          menu2.close()
        end
      )

     end,
    function(data, menu)
      menu.close()
    end
  )

 end)

end

Citizen.CreateThread(function()
  while ESX == nil do Citizen.Wait(2500) end
  LoadBlips()
end)

function LoadBlips()
    ESX.TriggerServerCallback('esx_best:getBlips', function(data)
        for k, v in pairs(data) do
          local tempData = json.decode(v.blip)
          local blipCoord = AddBlipForRadius(tempData.x, tempData.y, tempData.z, 50.0)
          SetBlipHighDetail(blipCoord, true)
          SetBlipColour(blipCoord, 44)
          SetBlipAlpha(blipCoord, 100)
          SetBlipAsShortRange(blipCoord, true)  
          BeginTextCommandSetBlipName("STRING")
          AddTextComponentString('Gang')
          EndTextCommandSetBlipName(blipCoord)
        end
    end)
end

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
  PlayerData = xPlayer
  local WWaiTT = true
  if PlayerData.gang.name ~= 'nogang' then
    ESX.TriggerServerCallback('gangs:getGangData', function(data)
      if data ~= nil then
        Data.gang_name    = data.gang_name
        Data.blip         = json.decode(data.blip)
        blipManager(Data.blip)

        Data.armory         = json.decode(data.armory)
        Data.locker         = json.decode(data.locker)
        Data.boss           = json.decode(data.boss)
        Data.vehicles       = json.decode(data.vehicles)
        Data.veh            = json.decode(data.veh)
        Data.vehdel         = json.decode(data.vehdel)
        Data.vehspawn       = json.decode(data.vehspawn)
        Data.vehprop        = json.decode(data.vehprop)
        Data.search         = data.search
        Data.bulletproof    = data.bulletproof
        Data.garage_access  = data.garage_access
        Data.armory_access  = data.armory_access
        Data.vest_access    = data.vest_access
        Data.invite_access  = data.invite_access
        Data.gps            = data.gps
        Data.gps_color      = data.gps_color
        Data.blip_sprite    = data.blip_sprite
        Data.blip_color     = data.blip_color
		ESX.SetPlayerData('CanGangLog', data.logpower)
      else
        ESX.ShowNotification('Gang Shoma Disable Shode Ast Lotfan Be Staff Morajee Konid!')
      end
      WWaiTT = false
    end, PlayerData.gang.name)
  end
  Citizen.CreateThread(function()
    while WWaiTT do
      Citizen.Wait(0)
    end
    while PlayerData.gang.name ~= 'nogang' and Data.gang_name do
      Citizen.Wait(0)
      if IsControlJustReleased(0, Keys['F5']) then
        if PlayerData.job.name == 'police' or PlayerData.job.name == 'sheriff' then
			ESX.ShowNotification('Shoma Nemitavanid Hengami Ke Police Ya Sheriff Hastid Az Menu Gang Estefade Konid')
        elseif inCapture then
          ESX.ShowNotification('Shoma Nemitavanid Dar Capture Az Gang Menu Estefade Konid!')
        else
        OpenGangActionsMenu()
		    end
      end
    end
  end)
  
  -- GPS
  TriggerServerEvent('gangprop:forceBlip')

  --Heli
  if PlayerData.gang.name == 'Mafia' then
    Citizen.CreateThread(function()
      while true do
        Citizen.Wait(0)
        local playerPed = GetPlayerPed(-1)
        local coords = GetEntityCoords(playerPed)
        if GetDistanceBetweenCoords(coords, -1566.9, 108.38, 57.58,  true) < 3.0 then
          ESX.ShowHelpNotification('~INPUT_PICKUP~ Spawn Helicopter')
          if IsControlJustPressed(1, 38) and GetLastInputMethod(2) then
            Citizen.Wait(math.random(0, 500))
            if ESX.Game.IsSpawnPointClear({x= -1575.17, y= 92.7, z= 58.66}, 10.0) then
  
              ESX.Game.SpawnVehicle(GetHashKey('swift2'), {
                x = -1575.17,
                y = 92.7,
                z = 58.66
              }, 314.07, function(callback_vehicle)
                SetVehRadioStation(callback_vehicle, "OFF")
                TaskWarpPedIntoVehicle(GetPlayerPed(-1), callback_vehicle, -1)
              end)
            else
              ESX.ShowNotification('Bande Spawn Heli ro Khali konid!')
            end
          end
        end
        if GetDistanceBetweenCoords(coords, -1575.17, 92.7, 58.66,  true) < 5.0 then
          ESX.ShowHelpNotification('~INPUT_PICKUP~ Delete Helicopter')
          if IsControlJustPressed(1, 38) and GetLastInputMethod(2) then
            Citizen.Wait(math.random(0, 500))
            local playerPed  = GetPlayerPed(-1)
            if IsPedInAnyVehicle(playerPed,  false) then
              local vehicle      = GetVehiclePedIsIn(playerPed, false)
              local playerPed    = GetPlayerPed(-1)
              if GetPedInVehicleSeat(vehicle, -1) == playerPed then
                ESX.Game.DeleteVehicle(vehicle)
              end
            end
          end
        end
        if GetDistanceBetweenCoords(coords, -1566.9, 108.38, 57.58,  true) < Config.DrawDistance then
          DrawMarker(Config.MarkerType, -1566.9, 108.38, 56.58, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        end
        if GetDistanceBetweenCoords(coords, -1575.17, 92.7, 58.66,  true) < Config.DrawDistance then
          DrawMarker(Config.MarkerType, -1575.17, 92.7, 57.66, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        end
      end
    end)
  end

  if PlayerData.gang.name == 'Cartel' then
    Citizen.CreateThread(function()
      while true do
        Citizen.Wait(0)
        local playerPed = GetPlayerPed(-1)
        local coords = GetEntityCoords(playerPed)
        if GetDistanceBetweenCoords(coords, 1482.54, 1061.41, 114.33,  true) < 3.0 then
          ESX.ShowHelpNotification('~INPUT_PICKUP~ Spawn Helicopter')
          if IsControlJustPressed(1, 38) and GetLastInputMethod(2) then
            Citizen.Wait(math.random(0, 500))
            if ESX.Game.IsSpawnPointClear({x= 1495.82, y= 1067.11, z= 116.12}, 10.0) then
  
              ESX.Game.SpawnVehicle(GetHashKey('swift2'), {
                x = 1495.82,
                y = 1067.11,
                z = 116.12
              }, 88.72, function(callback_vehicle)
                SetVehRadioStation(callback_vehicle, "OFF")
                TaskWarpPedIntoVehicle(GetPlayerPed(-1), callback_vehicle, -1)
              end)
            else
              ESX.ShowNotification('Bande Spawn Heli ro Khali konid!')
            end
          end
        end
        if GetDistanceBetweenCoords(coords, 1495.82, 1067.11, 116.12,  true) < 5.0 then
          ESX.ShowHelpNotification('~INPUT_PICKUP~ Delete Helicopter')
          if IsControlJustPressed(1, 38) and GetLastInputMethod(2) then
            Citizen.Wait(math.random(0, 500))
            local playerPed  = GetPlayerPed(-1)
            if IsPedInAnyVehicle(playerPed,  false) then
              local vehicle      = GetVehiclePedIsIn(playerPed, false)
              local playerPed    = GetPlayerPed(-1)
              if GetPedInVehicleSeat(vehicle, -1) == playerPed then
                ESX.Game.DeleteVehicle(vehicle)
              end
            end
          end
        end
        if GetDistanceBetweenCoords(coords, 1482.54, 1061.41, 114.33,  true) < Config.DrawDistance then
          DrawMarker(Config.MarkerType, 1482.54, 1061.41, 113.33, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        end
        if GetDistanceBetweenCoords(coords, 1495.82, 1067.11, 116.12,  true) < Config.DrawDistance then
          DrawMarker(Config.MarkerType, 1495.82, 1067.11, 115.12, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        end
      end
    end)
  end
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
  PlayerData.job = job
end)

RegisterNetEvent('esx:setGang')
AddEventHandler('esx:setGang', function(gang)
  PlayerData.gang = gang
  Data = {}
  TriggerServerEvent('gangprop:forceBlip')
  local WWaiTT = true
  if PlayerData.gang.name ~= 'nogang' then
    ESX.TriggerServerCallback('gangs:getGangData', function(data)
      if data ~= nil then
        Data.blip         = json.decode(data.blip)
        blipManager(Data.blip)

        Data.gang_name      = data.gang_name
        Data.armory         = json.decode(data.armory)
        Data.locker         = json.decode(data.locker)
        Data.boss           = json.decode(data.boss)
        Data.vehicles       = json.decode(data.vehicles)
        Data.veh            = json.decode(data.veh)
        Data.vehdel         = json.decode(data.vehdel)
        Data.vehspawn       = json.decode(data.vehspawn)
        Data.vehprop        = json.decode(data.vehprop)
        Data.search         = data.search
        Data.bulletproof    = data.bulletproof
        Data.garage_access  = data.garage_access
        Data.armory_access  = data.armory_access
        Data.vest_access    = data.vest_access
        Data.invite_access  = data.invite_access
        Data.gps            = data.gps
        Data.gps_color      = data.gps_color
        Data.blip_sprite    = data.blip_sprite
        Data.blip_color     = data.blip_color
		ESX.SetPlayerData('CanGangLog', data.logpower)
      else
        ESX.ShowNotification('Gang Shoma Disable Shode Ast Lotfan Be Staff Morajee Konid!')
      end
      WWaiTT = false
    end, PlayerData.gang.name)
  else
    for _, blip in pairs(allBlip) do
      RemoveBlip(blip)
    end
    allBlip = {}
  end
  Citizen.CreateThread(function()
    while WWaiTT do
      Citizen.Wait(0)
    end
    while PlayerData.gang.name ~= 'nogang' and Data.gang_name do
      Citizen.Wait(0)
      if IsControlJustReleased(0, Keys['F5']) then
		if PlayerData.job.name == 'police' or PlayerData.job.name == 'sheriff' then
			ESX.ShowNotification('Shoma Nemitavanid Hengami Ke Police Ya Sheriff Hastid Az Menu Gang Estefade Konid')
		else
        OpenGangActionsMenu()
		end
      end
    end
  end)
end)

-- Create blips
function blipManager(blip)
  for _, blip in pairs(allBlip) do
    RemoveBlip(blip)
  end
  allBlip = {}
  local blipCoord = AddBlipForCoord(blip.x, blip.y)
  table.insert(allBlip, blipCoord)

  local sprite
  local color
		ESX.TriggerServerCallback('gangs:getGangData', function(data)
			sprite  = data.blip_sprite
      color   = data.blip_color

			SetBlipSprite (blipCoord, sprite)
      SetBlipColour (blipCoord, color)
		end, PlayerData.gang.name)
  SetBlipDisplay(blipCoord, 4)
  SetBlipScale  (blipCoord, 0.6)
  SetBlipAsShortRange(blipCoord, true)
  BeginTextCommandSetBlipName("STRING")
  AddTextComponentString(PlayerData.gang.name)
  EndTextCommandSetBlipName(blipCoord)
end

AddEventHandler('gangprop:hasEnteredMarker', function(station, part)

if part == 'Cloakroom' then
  CurrentAction     = 'menu_cloakroom'
  CurrentActionMsg  = _U('open_cloackroom')
  CurrentActionData = {station = station}
end

if part == 'Armory' then
  CurrentAction     = 'menu_armory'
  CurrentActionMsg  = _U('open_armory')
  CurrentActionData = {station = station}
end

if part == 'VehicleSpawner' then
  CurrentAction     = 'menu_vehicle_spawner'
  CurrentActionMsg  = _U('vehicle_spawner')
  CurrentActionData = {station = station}
end

if part == 'VehicleDeleter' then

  local playerPed = GetPlayerPed(-1)
  local coords    = GetEntityCoords(playerPed)

  if IsPedInAnyVehicle(playerPed,  false) then

    local vehicle = GetVehiclePedIsIn(playerPed, false)

    if DoesEntityExist(vehicle) then
      CurrentAction     = 'delete_vehicle'
      CurrentActionMsg  = _U('store_vehicle')
      CurrentActionData = {vehicle = vehicle, station = station}
    end

  end

 end

 if part == 'BossActions' then
  CurrentAction     = 'menu_boss_actions'
  CurrentActionMsg  = _U('open_bossmenu')
  CurrentActionData = {station = station}
end

end)

AddEventHandler('gangprop:hasExitedMarker', function(station, part)
ESX.UI.Menu.CloseAll()
CurrentAction = nil
end)

-- Display markers
Citizen.CreateThread(function()
  while true do
  
    Wait(1)
  
    local playerPed = PlayerPedId()
    local coords    = GetEntityCoords(playerPed)
    local canSleep = true
  
    if Data.locker ~= nil then
      if #(vector3(coords) - vector3(Data.locker.x,  Data.locker.y,  Data.locker.z)) < Config.DrawDistance then
        DrawMarker(Config.MarkerType, Data.locker.x,  Data.locker.y,  Data.locker.z + 1, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        canSleep = false
      end
    end
  
    if Data.armory ~= nil then
      if #(vector3(coords) -  vector3(Data.armory.x,  Data.armory.y,  Data.armory.z)) < Config.DrawDistance then
        DrawMarker(Config.MarkerType, Data.armory.x,  Data.armory.y,  Data.armory.z + 1, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        canSleep = false
      end
    end
  
    if Data.veh ~= nil then
      if #(vector3(coords) -  vector3(Data.veh.x,  Data.veh.y,  Data.veh.z)) < Config.DrawDistance then
        DrawMarker(Config.MarkerType, Data.veh.x,  Data.veh.y,  Data.veh.z + 1, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        canSleep = false
      end
    end
  
    if Data.vehdel ~= nil then
      if #(vector3(coords) -   vector3(Data.vehdel.x,  Data.vehdel.y,  Data.vehdel.z)) < Config.DrawDistance then
        DrawMarker(Config.MarkerType, Data.vehdel.x,  Data.vehdel.y,  Data.vehdel.z + 1, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        canSleep = false
      end
    end
  
    if Data.boss ~= nil then
      if #(vector3(coords) -  vector3(Data.boss.x,  Data.boss.y,  Data.boss.z)) < Config.DrawDistance then
        DrawMarker(Config.MarkerType, Data.boss.x,  Data.boss.y,  Data.boss.z + 1, 0.0, 0.0, 0.0, 0, 0.0, 0.0, Config.MarkerSize.x, Config.MarkerSize.y, Config.MarkerSize.z, Config.MarkerColor.r, Config.MarkerColor.g, Config.MarkerColor.b, 100, false, true, 2, false, false, false, false)
        canSleep = false
      end
    end
    if canSleep then
      Citizen.Wait(2000)
    end
  end
  end)

-- Enter / Exit marker events
Citizen.CreateThread(function()

  while true do
 
   Wait(10)
 
   if PlayerData.gang ~= nil then
     local playerPed      = PlayerPedId()
     local coords         = GetEntityCoords(playerPed)
     local isInMarker     = false
     local currentStation = nil
     local currentPart    = nil
     
     if Data.locker ~= nil then
       if #(vector3(coords) -  vector3(Data.locker.x,  Data.locker.y,  Data.locker.z)) < 1.5 then
         isInMarker     = true
         currentStation = Data.gang_name
         currentPart    = 'Cloakroom'
       end
     end
 
     if Data.armory ~= nil then
       if #(vector3(coords) -  vector3(Data.armory.x,  Data.armory.y,  Data.armory.z)) < 1.5 then
         isInMarker     = true
         currentStation = Data.gang_name
         currentPart    = 'Armory'
       end
     end
 
     if Data.veh ~= nil then
       if #(vector3(coords) -  vector3(Data.veh.x,  Data.veh.y,  Data.veh.z)) < 1.5 then
         isInMarker     = true
         currentStation = Data.gang_name
         currentPart    = 'VehicleSpawner'
       end
     end
 
     if Data.vehspawn ~= nil then
       if #(vector3(coords) -  vector3(Data.vehspawn.x,  Data.vehspawn.y,  Data.vehspawn.z)) < 1.5 then
         isInMarker     = true
         currentStation = Data.gang_name
         currentPart    = 'VehicleSpawnPoint'
       end
     end
 
     if Data.vehdel ~= nil then
       if #(vector3(coords) -  vector3(Data.vehdel.x,  Data.vehdel.y,  Data.vehdel.z)) < 1.5 then
         isInMarker     = true
         currentStation = Data.gang_name
         currentPart    = 'VehicleDeleter'
       end
     end
 
     if Data.boss ~= nil and PlayerData.gang ~= nil and PlayerData.gang.grade == 6 then
       if #(vector3(coords) -   vector3(Data.boss.x,  Data.boss.y,  Data.boss.z)) < 1.5 then
         isInMarker     = true
         currentStation = Data.gang_name
         currentPart    = 'BossActions'
       end
     end
 
     local hasExited = false
     
     if isInMarker and not HasAlreadyEnteredMarker or (isInMarker and (LastStation ~= currentStation or LastPart ~= currentPart)) then
       if
         (LastStation ~= nil and LastPart ~= nil) and
         (LastStation ~= currentStation or LastPart ~= currentPart)
       then
         TriggerEvent('gangprop:hasExitedMarker', LastStation, LastPart)
         hasExited = true
       end
       HasAlreadyEnteredMarker = true
       LastStation             = currentStation
       LastPart                = currentPart
 
       TriggerEvent('gangprop:hasEnteredMarker', currentStation, currentPart)
     end
 
     if not hasExited and not isInMarker and HasAlreadyEnteredMarker then
 
       HasAlreadyEnteredMarker = false
 
       TriggerEvent('gangprop:hasExitedMarker', LastStation, LastPart)
     end
   end
  end
 end)

-- Key Controls
Citizen.CreateThread(function()
while true do

   Citizen.Wait(0)

   if CurrentAction ~= nil then

    SetTextComponentFormat('STRING')
    AddTextComponentString(CurrentActionMsg)
    DisplayHelpTextFromStringLabel(0, 0, 1, -1)

      if IsControlPressed(0,  Keys['E']) and PlayerData.gang ~= nil and PlayerData.gang.name == CurrentActionData.station and (GetGameTimer() - GUI.Time) > 150 then
        if CurrentAction == 'menu_cloakroom' then
          OpenCloakroomMenu()
        elseif CurrentAction == 'menu_armory' then
          OpenArmoryMenu(CurrentActionData.station)
        elseif CurrentAction == 'menu_vehicle_spawner' then
			if PlayerData.gang.grade >= Data.garage_access then
				ListOwnedCarsMenu()
			else
				ESX.ShowNotification('Rank Shoma Ejaze Baz Kardan Garage Ra Nadarad')
			end
        elseif CurrentAction == 'delete_vehicle' then
          StoreOwnedCarsMenu()
        elseif CurrentAction == 'menu_boss_actions' then
          ESX.UI.Menu.CloseAll()
          TriggerEvent('gangs:openBossMenu', CurrentActionData.station, function(data, menu)
          menu.close()
          CurrentAction     = 'menu_boss_actions'
          CurrentActionMsg  = _U('open_bossmenu')
          CurrentActionData = {}
          end)
        end
        CurrentAction = nil
        GUI.Time      = GetGameTimer()
      end
    end
  end
end)

function StoreOwnedCarsMenu()
	local playerPed  = GetPlayerPed(-1)
	if IsPedInAnyVehicle(playerPed,  false) then
    local vehicle      = GetVehiclePedIsIn(playerPed, false)
    local playerPed    = GetPlayerPed(-1)
    if GetPedInVehicleSeat(vehicle, -1) == playerPed then
      local coords       = GetEntityCoords(playerPed)
      local vehicleProps = ESX.Game.GetVehicleProperties(vehicle)
      local current 	   = GetPlayersLastVehicle(GetPlayerPed(-1), true)
      local plate        = vehicleProps.plate
      
      vehicleProps["tyres"] = {}
      vehicleProps["windows"] = {}
      vehicleProps["doors"] = {}

      for id = 1, 7 do
        local tyreId = IsVehicleTyreBurst(vehicle, id, false)
      
        if tyreId then
          vehicleProps["tyres"][#vehicleProps["tyres"] + 1] = tyreId
      
          if tyreId == false then
            tyreId = IsVehicleTyreBurst(vehicle, id, true)
            vehicleProps["tyres"][ #vehicleProps["tyres"]] = tyreId
          end
        else
          vehicleProps["tyres"][#vehicleProps["tyres"] + 1] = false
        end
      end

      for id = 1, 13 do
        local windowId = IsVehicleWindowIntact(vehicle, id)

        if windowId ~= nil then
          vehicleProps["windows"][#vehicleProps["windows"] + 1] = windowId
        else
          vehicleProps["windows"][#vehicleProps["windows"] + 1] = true
        end
      end
      
      for id = 0, 5 do
        local doorId = IsVehicleDoorDamaged(vehicle, id)
      
        if doorId then
          vehicleProps["doors"][#vehicleProps["doors"] + 1] = doorId
        else
          vehicleProps["doors"][#vehicleProps["doors"] + 1] = false
        end
      end

      vehicleProps["engineHealth"] = GetVehicleEngineHealth(vehicle)
      vehicleProps["bodyHealth"] = GetVehicleBodyHealth(vehicle)
      vehicleProps["fuelLevel"] = GetVehicleFuelLevel(vehicle)
      
      ESX.TriggerServerCallback('esx_advancedgarage:storeVehicle', function(valid)
        if valid then
          putaway(vehicle, vehicleProps)
        else
          ESX.ShowNotification("Shoma Nmitavanid Mashin Ra Park Konid!")
        end
      end, vehicleProps)
    else
      ESX.ShowNotification("Mikhai Glitch Bezani? Movafagh Bashi!")
    end
	else
		ESX.ShowNotification("Mashini Vojod Nadarad!")
	end
end

-- Repair Vehicles
function reparation(apprasial, vehicle, vehicleProps)
	ESX.UI.Menu.CloseAll()
	
	local elements = {
		{label = 'Park kardane mashin va Pardakhte: ' .. ' ($'.. tonumber(apprasial)/2 .. ')', value = 'yes'},
		{label = 'Tamas Ba mechanic', value = 'no'}
	}
	
	ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'delete_menu', {
		title    = 'Mashine shoma Zarbe Khorde',
		align    = 'top-left',
		elements = elements
	}, function(data, menu)
		menu.close()
		
		if data.current.value == 'yes' then

			ESX.TriggerServerCallback('esx_advancedgarage:checkRepairCost', function(hasEnoughMoney)
				if hasEnoughMoney then
					TriggerServerEvent('esx_advancedgarage:payhealth', tonumber(apprasial)/2)
					putaway(vehicle, vehicleProps)
				else
					ESX.ShowNotification('Shoma Poole Kafi nadarid')
				end
			end, tonumber(apprasial))

		elseif data.current.value == 'no' then
			ESX.ShowNotification('Darkhaste Mechanic')
		end
	end, function(data, menu)
		menu.close()
	end)
end

-- Put Away Vehicles
function putaway(vehicle, vehicleProps)
  TaskLeaveVehicle(PlayerPedId(), vehicle, 0)
		while IsPedInVehicle(PlayerPedId(), vehicle, true) do
			Citizen.Wait(1)
		end
	Citizen.Wait(500)
	ESX.Game.DeleteVehicle(vehicle)
	TriggerServerEvent('esx_advancedgarage:setVehicleState', vehicleProps.plate, true)
	ESX.ShowNotification('Mashin dar Garage Park shod')
end

---------------------------------------------------------------------------------------------------------
-- NB : gestion des menu
---------------------------------------------------------------------------------------------------------

RegisterNetEvent('NB:openMenuGang')
AddEventHandler('NB:openMenuGang', function()
OpenGangActionsMenu()
end)

RegisterNetEvent("setArmorHandler")
AddEventHandler("setArmorHandler",function()
  local ped = GetPlayerPed(-1)
  SetPedArmour(ped, Data.bulletproof) 

  TriggerEvent('skinchanger:getSkin', function(skin)
    if skin.sex == 0 then
      local clothesSkin = {
        ['bproof_1'] = 43,  ['bproof_2'] = 0,
      }
      TriggerEvent('skinchanger:loadClothes', skin, clothesSkin)
    elseif skin.sex == 1 then
      local clothesSkin = {
        ['bproof_1'] = 43,  ['bproof_2'] = 0,
      }
      TriggerEvent('skinchanger:loadClothes', skin, clothesSkin)
    end
  end)
  
end)

function createBlip(id,color)
	local ped = GetPlayerPed(id)
	local blip = GetBlipFromEntity(ped)

	if not DoesBlipExist(blip) then -- Add blip and create head display on player
		blip = AddBlipForEntity(ped)
		SetBlipSprite(blip, 1)
		SetBlipColour(blip, color)
		SetBlipNameToPlayerName(blip, id) -- update blip name
		SetBlipScale(blip, 0.85) -- set scale
		SetBlipAsShortRange(blip, true)

		table.insert(blipsGangs, blip) -- add blip to array so we can remove it later
	end
end

-- RegisterNetEvent('gangprop:updateBlip')
-- AddEventHandler('gangprop:updateBlip', function()

-- 	blipsGangs = {}

	
-- 	if PlayerData.gang.name ~= 'nogang' then
-- 		ESX.TriggerServerCallback('gangprop:getOnlinePlayers', function(players)
-- 			for i=1, #players, 1 do
-- 				if Data.gps and Data.gps == 1 then
-- 				if players[i].gang.name == PlayerData.gang.name then
-- 					local id = GetPlayerFromServerId(players[i].source)
-- 					if NetworkIsPlayerActive(id) and GetPlayerPed(id) ~= PlayerPedId() then
-- 						createBlip(id,Data.gps_color)
-- 					end
-- 				end
-- 			end
-- 			end
-- 		end)
-- 	end

-- end)

-- Citizen.CreateThread(function()
--   while ESX == nil do Citizen.Wait(2500) end
--   LoadBlips()
-- end)

-- function LoadBlips()
--     ESX.TriggerServerCallback('Bernard:getBlips', function(data)
--         for k, v in pairs(data) do
--           local tempData = json.decode(v.blip)
--           local blipCoord = AddBlipForRadius(tempData.x, tempData.y, tempData.z, 50.0)
--           SetBlipHighDetail(blipCoord, true)
--           SetBlipColour(blipCoord, 44)
--           SetBlipAlpha(blipCoord, 100)
--           SetBlipAsShortRange(blipCoord, true)  
--           BeginTextCommandSetBlipName("STRING")
--           AddTextComponentString('Gang')
--           EndTextCommandSetBlipName(blipCoord)
--         end
--     end)
-- end

