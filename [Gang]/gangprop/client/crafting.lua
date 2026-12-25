local craftInfo, busy, blips, refreshVersion = nil, false, {}, 0
local function clearCraftBlips()
    for _, blip in ipairs(blips) do RemoveBlip(blip) end
    blips = {}
end

local function updateCraftBlips(info)
    clearCraftBlips()
    if not info then return end
    local function add(point, label, color)
        if not point then return end
        local blip = AddBlipForCoord(point.x, point.y, point.z)
        SetBlipSprite(blip, 566)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.65)
        SetBlipColour(blip, color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(label)
        EndTextCommandSetBlipName(blip)
        blips[#blips + 1] = blip
    end
    if (info.grade or 0) >= (info.access or 2) then add(info.location, 'Gang crafting', 5) end
    if info.shared then add(info.shared.location, 'Gang crafting | Pistols', 3) end
    if info.sharedSmg then add(info.sharedSmg.location, 'Gang crafting | SMG', 3) end
    if info.sharedRifle then add(info.sharedRifle.location, 'Gang crafting | Rifles', 3) end
    if info.sharedEquipment then add(info.sharedEquipment.location, 'Gang crafting | Equipment', 3) end
end

local function refreshCraft()
    if not ESX then return end
    refreshVersion = refreshVersion + 1
    local version = refreshVersion
    ESX.TriggerServerCallback('gangs:getCraftingInfo', function(info)
        if version ~= refreshVersion then return end
        craftInfo = info
        updateCraftBlips(info)
    end)
end

RegisterNetEvent('gangs:craftUpdated')
AddEventHandler('gangs:craftUpdated', function() refreshCraft() end)
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function() Citizen.SetTimeout(1000, refreshCraft) end)
RegisterNetEvent('esx:setGang')
AddEventHandler('esx:setGang', function()
    refreshVersion = refreshVersion + 1
    craftInfo = nil
    clearCraftBlips()
    Citizen.SetTimeout(500, refreshCraft)
end)
RegisterNetEvent('esx:onPlayerLogout')
AddEventHandler('esx:onPlayerLogout', function()
    refreshVersion = refreshVersion + 1
    craftInfo = nil
    clearCraftBlips()
end)
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then clearCraftBlips() end
end)

-- Refresh membership and expired gangs even when no gang-change event fires.
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(60000)
        refreshCraft()
    end
end)

local function openCraftMenu(station, recipes)
    if not craftInfo or busy then return end
    local elements = {}
    for _, recipe in ipairs(recipes or {}) do
        local ingredients = {}
        for item, amount in pairs(recipe.materials or {}) do ingredients[#ingredients + 1] = tostring(amount) .. ' ' .. item end
        table.sort(ingredients)
        elements[#elements + 1] = {label = recipe.label .. ' (' .. table.concat(ingredients, ', ') .. ')', value = recipe.id}
    end
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'gang_craft', {
        title = station ~= 'gang' and 'Shared gang crafting' or 'Gang crafting', align = 'top-left', elements = elements
    }, function(data, menu)
        if busy or not data.current then return end
        busy = true
        menu.close()
        ESX.ShowNotification('Crafting started. Stay at the crafting point.')
        ESX.TriggerServerCallback('gangs:craftItem', function(result)
            busy = false
            ESX.ShowNotification(result and result.message or 'Crafting failed.')
        end, data.current.value, station)
    end, function(data, menu) menu.close() end)
end

Citizen.CreateThread(function()
    while not ESX do Citizen.Wait(100) end
    Citizen.Wait(1000)
    refreshCraft()
    while true do
        local delay, opened = 1000, false
        local pos = GetEntityCoords(PlayerPedId())
        local function showPoint(point, station, recipes)
            if not point then return end
            local dx, dy, dz = pos.x - point.x, pos.y - point.y, pos.z - point.z
            local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
            if distance < 15.0 then
                delay = 0
                -- Per-gang points are saved one unit below the player; the shared
                -- point is configured at player height.
                local z = station ~= 'gang' and point.z - 1.0 or point.z
                DrawMarker(1, point.x, point.y, z, 0.0, 0.0, 0.0, 0.0, 0.0, point.heading or 0.0, 1.2, 1.2, 0.5, 40, 150, 240, 120, false, false, 2, false, nil, nil, false)
                if distance < 1.5 and not busy and not opened then
                    ESX.ShowHelpNotification(station ~= 'gang' and 'Press ~INPUT_CONTEXT~ to open shared gang crafting' or 'Press ~INPUT_CONTEXT~ to craft')
                    if IsControlJustReleased(0, 38) then opened = true; openCraftMenu(station, recipes) end
                end
            end
        end
        if craftInfo then
            if (craftInfo.grade or 0) >= (craftInfo.access or 2) then showPoint(craftInfo.location, 'gang', craftInfo.recipes) end
            if craftInfo.shared then showPoint(craftInfo.shared.location, 'shared', craftInfo.shared.recipes) end
            if craftInfo.sharedSmg then showPoint(craftInfo.sharedSmg.location, 'shared_smg', craftInfo.sharedSmg.recipes) end
            if craftInfo.sharedRifle then showPoint(craftInfo.sharedRifle.location, 'shared_rifle', craftInfo.sharedRifle.recipes) end
            if craftInfo.sharedEquipment then showPoint(craftInfo.sharedEquipment.location, 'shared_equipment', craftInfo.sharedEquipment.recipes) end
        end
        Citizen.Wait(delay)
    end
end)
