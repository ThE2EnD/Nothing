Citizen.CreateThread(function()
    while true do
        local wait = 750
        local coords = GetEntityCoords(PlayerPedId())
        for i=1, #Locations do
            for j=1, #Locations[i]["shelfs"] do
                local pos = Locations[i]["shelfs"][j]
                local dist = GetDistanceBetweenCoords(coords, pos["x"], pos["y"], pos["z"], true)
                if dist <= 5.0 then
                    if dist <= 1.5 then
                        local text = '~w~'..Config.Locales[pos["value"]]
                        if dist <= 1.0 then
                            text = "~g~[E] ~w~" .. text
                            if IsControlJustPressed(0, Keys["E"]) then
                                OpenShopUi(i)
                        	end
                        end
                        DrawText3D(pos["x"], pos["y"], pos["z"], text)
                    end
                    wait = 5
                    Marker(pos)
                end
            end
        end
        Citizen.Wait(wait)
    end
end)

function OpenShopUi(number)
    local data = {}
    ESX.TriggerServerCallback('Hekson_shop:getShopItemPrices', function(items)
        for k, v in pairs(items) do
            table.insert(data, {name = k, label = v.label, price = v.price, image = k})
        end
        SetNuiFocus(true, true)
        SendNUIMessage({
            type = 'open',
            data = {
                inventory = data,
                shop = number
            }
        })
    end)
end

RegisterNUICallback("close", function(_, cb)
    SetNuiFocus(false, false)
    cb({ok = true})
end)

RegisterNUICallback("purchase", function(data, cb)
    if type(data) ~= 'table' or type(data.name) ~= 'string' or tonumber(data.count) ~= 1 or tonumber(data.shop) == nil then
        cb({ok = false})
        return
    end
    if tonumber(data.shop) == 0 then
        ESX.TriggerServerCallback('Hekson_shop:buyStock', function(success)
            if success then
                ESX.ShowNotification("~h~You have sussecfully buy ~o~x" .. success.count .. " " .. success.item .. "~w~ as price : ~g~$" .. success.price)
            end
        end, {item = data.name, count = 1})
    else
        TriggerServerEvent("Hekson_shop:buyItem", data.name, 1, tonumber(data.shop))
    end
    cb({ok = true})
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then SetNuiFocus(false, false) end
end)