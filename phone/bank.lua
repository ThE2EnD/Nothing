RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    SendNUIMessage({event = 'updateBankbalance', banking = xPlayer.bank})
end)


local lastminute = 0
AddEventHandler("game:updateTime", function(time)
    if time.minute ~= lastminute then
        lastminute = time.minute
        SendNUIMessage({event = 'UpdateTime', time = time.hour .. ":" .. time.minute})
    end
end)

RegisterNetEvent('bankUpdate')
AddEventHandler('bankUpdate', function(amount)
    SendNUIMessage({event = 'updateBankbalance', banking = amount})
end)

--===============================================
--==         Transfer Event                    ==
--===============================================
AddEventHandler('Cx_phone:transferMoney', function(data)
    TriggerServerEvent('Cx_phone:transferMoney', tonumber(data.id), tonumber(data.amount))
end)