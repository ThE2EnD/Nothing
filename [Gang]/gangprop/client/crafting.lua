local craftInfo, busy = nil, false
local function refreshCraft()
    if not ESX then return end
    ESX.TriggerServerCallback('gangs:getCraftingInfo', function(info) craftInfo = info end)
end

RegisterNetEvent('gangs:craftUpdated')
AddEventHandler('gangs:craftUpdated', function() refreshCraft() end)
RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function() Citizen.SetTimeout(1000, refreshCraft) end)
RegisterNetEvent('esx:setGang')
AddEventHandler('esx:setGang', function() craftInfo = nil; Citizen.SetTimeout(500, refreshCraft) end)

local function openCraftMenu()
    if not craftInfo or busy then return end
    local elements = {}
    for _, recipe in ipairs(craftInfo.recipes or {}) do
        local ingredients = {}
        for item, amount in pairs(recipe.materials or {}) do ingredients[#ingredients + 1] = tostring(amount) .. ' ' .. item end
        table.sort(ingredients)
        elements[#elements + 1] = {label = recipe.label .. ' (' .. table.concat(ingredients, ', ') .. ')', value = recipe.id}
    end
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'gang_craft', {
        title = 'Gang crafting', align = 'top-left', elements = elements
    }, function(data, menu)
        if busy then return end
        busy = true
        menu.close()
        ESX.ShowNotification('Crafting started. Stay at the crafting point.')
        ESX.TriggerServerCallback('gangs:craftItem', function(result)
            busy = false
            ESX.ShowNotification(result and result.message or 'Crafting failed.')
        end, data.current.value)
    end, function(data, menu) menu.close() end)
end

Citizen.CreateThread(function()
    while not ESX do Citizen.Wait(100) end
    Citizen.Wait(1000)
    refreshCraft()
    while true do
        local delay = 1000
        local point = craftInfo and craftInfo.location
        if point and (craftInfo.grade or 0) >= (craftInfo.access or 2) then
            local pos = GetEntityCoords(PlayerPedId())
            local dx, dy, dz = pos.x - point.x, pos.y - point.y, pos.z - point.z
            local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
            if distance < 15.0 then
                delay = 0
                DrawMarker(1, point.x, point.y, point.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 1.2, 0.5, 40, 150, 240, 120, false, false, 2, false, nil, nil, false)
                if distance < 1.5 and not busy then
                    ESX.ShowHelpNotification('Press ~INPUT_CONTEXT~ to craft')
                    if IsControlJustReleased(0, 38) then openCraftMenu() end
                end
            end
        end
        Citizen.Wait(delay)
    end
end)
