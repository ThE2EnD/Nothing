ESX = nil 
TriggerEvent("esx:getSharedObject", function(obj)
    ESX = obj
end)

local shops = {}

-- buy in shop
local items = {
    ["cocacola"] = {price = 15, label = "Coca Cola"},
    ["fanta"] = {price = 12, label = "Fanta"},
    ["sprite"] = {price = 12, label = "Sprite"},
    ["water"] = {price = 10, label = "Ab"},
    ["chips"] = {price = 15, label = "Chips"},
    ["marabou"] = {price = 8, label = "Shokolat"},
    ["macka"] = {price = 50, label = "Sandwich"},
    ["phone"] = {price = 900, label = "Phone"},
    ["fishingrod"] = {price = 2500, label = "fishingrod"},
    ["cigarett"] = {price = 12, label = "Cigar"},
    ["lighter"] = {price = 5, label = "Fandak"}
}

-- buy for owner
local sellerItems = {
    ["cocacola"] = {price = 10, label = "Coca Cola"},
    ["fanta"] = {price = 8, label = "Fanta"},
    ["sprite"] = {price = 8, label = "Sprite"},
    ["water"] = {price = 5, label = "Ab"},
    ["chips"] = {price = 10, label = "Chips"},
    ["marabou"] = {price = 5, label = "Shokolat"},
    ["macka"] = {price = 30, label = "Sandwich"},
    ["phone"] = {price = 700, label = "Phone"},
    ["radio"] = {price = 2000, label = "Radio"},
    ["cigarett"] = {price = 10, label = "Cigar"},
    ["lighter"] = {price = 3, label = "Fandak"}
}

MySQL.ready(function()
    local allShops = MySQL.Sync.fetchAll('SELECT * FROM owned_shops')
	for i=1, #allShops, 1 do
		shops[allShops[i].number] = {owner = json.decode(allShops[i].owner), money = allShops[i].money, shop = json.decode(allShops[i].value), name = allShops[i].name, inventory = json.decode(allShops[i].inventory)}
    end
end)

-- Both retail and owner-supply purchases are limited to one item per request.
local function canCarryOne(player, item)
    if player.canCarryItem then return player.canCarryItem(item, 1) end
    local inventoryItem = player.getInventoryItem(item)
    if not inventoryItem then return false end
    local limit = tonumber(inventoryItem.limit)
    return limit == nil or limit == -1 or (tonumber(inventoryItem.count) or 0) < limit
end

RegisterNetEvent('Hekson_shop:buyItem')
AddEventHandler('Hekson_shop:buyItem', function(item, count, shopNumber)
    local src = source
    local player = ESX.GetPlayerFromId(src)
    local id = tonumber(shopNumber)
    local shop = id and shops[id]
    if not player or type(item) ~= 'string' or not items[item] or tonumber(count) ~= 1
        or not shop or not shop.owner or not shop.inventory then return end

    local price = tonumber(items[item].price)
    if not price or price < 0 then return end
    local money = player.getMoney and player.getMoney() or player.money or 0
    if money < price then
        TriggerClientEvent('esx:showNotification', src, 'You do not have enough cash.')
        return
    end
    if not canCarryOne(player, item) then
        TriggerClientEvent('esx:showNotification', src, 'You cannot carry this item.')
        return
    end
    local owned = shop.owner.identifier ~= 'government'
    if owned and (tonumber(shop.inventory[item]) or 0) < 1 then
        TriggerClientEvent('esx:showNotification', src, 'This item is out of stock.')
        return
    end

    if owned then shop.inventory[item] = (tonumber(shop.inventory[item]) or 0) - 1 end
    player.removeMoney(price)
    player.addInventoryItem(item, 1)
    TriggerClientEvent('esx:showNotification', src, ('Purchased 1 %s for $%s.'):format(items[item].label, price))
    if owned then
        shop.money = (tonumber(shop.money) or 0) + price
        MySQL.Async.execute('UPDATE owned_shops SET `money` = money + @price, inventory = @inventory WHERE number = @shopnumber', {
            ['@price'] = price,
            ['@inventory'] = json.encode(shop.inventory),
            ['@shopnumber'] = id
        })
    end
end)

ESX.RegisterServerCallback('Hekson_shop:getShops', function(source, cb)
    MySQL.Async.fetchAll('SELECT * FROM owned_shops', 
    {}, function(data)
        cb(data)
    end)
end)

ESX.RegisterServerCallback('Hekson_shop:depositmoney', function(source, cb, shopNumber)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.identifier
    if shops[shopNumber].owner.identifier == identifier then
        if shops[shopNumber].money >= 5000 then
            local xPlayer = ESX.GetPlayerFromId(source)
            xPlayer.addMoney(shops[shopNumber].money)
            cb(shops[shopNumber].money)
            shops[shopNumber].money = 0
            MySQL.Async.execute('UPDATE owned_shops SET `money` = 0 WHERE number = @shopnumber', {
                ['@shopnumber'] = shopNumber
            })
        else
            TriggerClientEvent("esx:showNotification", source, "Hade aghal mablagh bardashtan pol ~g~$5000 ~w~ast!")
            cb(false)
        end
    else
        cb(false)
    end
end)

ESX.RegisterServerCallback('Hekson_shop:getinventory', function(source, cb, shopNumber)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.identifier
    if shops[shopNumber].owner.identifier == identifier then
        local itemObj = {}
        for k,v in pairs(shops[shopNumber].inventory) do
            itemObj[k] = {label = k, count = v}
        end
        cb(itemObj)
    else
      cb(false)
    end
end)

ESX.RegisterServerCallback('Hekson_shop:getbuyprices', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.identifier
    if isOwnerOfAnyShop(identifier) then
        cb(sellerItems)
    else
      cb(false)
    end
end)

ESX.RegisterServerCallback('Hekson_shop:getShopItemPrices', function(source, cb)
    cb(items)
end)

ESX.RegisterServerCallback('Hekson_shop:changename', function(source, cb, shopNumber, shopName)
    local xPlayer = ESX.GetPlayerFromId(source)
    local identifier = xPlayer.identifier
    if shops[shopNumber].owner.identifier == identifier then
        shops[shopNumber].name = shopName
        TriggerClientEvent('Hekson_shop:clChangeName', -1, shopNumber, shopName)
        cb(shopName)
        MySQL.Async.execute('UPDATE owned_shops SET `name` = @name WHERE number = @shopnumber', {
            ['@shopnumber'] = shopNumber,
            ['@name'] = shopName
        })
    else
      cb(false)
    end
end)

ESX.RegisterServerCallback('Hekson_shop:buyStock', function(source, cb, stock)
    local player = ESX.GetPlayerFromId(source)
    if not player or type(stock) ~= 'table' or type(stock.item) ~= 'string'
        or tonumber(stock.count) ~= 1 or not sellerItems[stock.item]
        or not isOwnerOfAnyShop(player.identifier) then
        cb(false)
        return
    end
    local price = tonumber(sellerItems[stock.item].price)
    local money = player.getMoney and player.getMoney() or player.money or 0
    if not price or price < 0 or money < price then
        TriggerClientEvent('esx:showNotification', source, 'You do not have enough cash.')
        cb(false)
        return
    end
    if not canCarryOne(player, stock.item) then
        TriggerClientEvent('esx:showNotification', source, 'You cannot carry this item.')
        cb(false)
        return
    end
    player.removeMoney(price)
    player.addInventoryItem(stock.item, 1)
    cb({item = stock.item, count = 1, price = price})
end)

ESX.RegisterServerCallback('Hekson_shop:putStock', function(source, cb, shopNumber, stock)
    local xPlayer = ESX.GetPlayerFromId(source)

    local identifier = xPlayer.identifier
    if shops[shopNumber].owner.identifier == identifier then
       local xPlayer = ESX.GetPlayerFromId(source)
       local xItem = xPlayer.getInventoryItem(stock.item)
       if xItem.count >= stock.count then
        xPlayer.removeInventoryItem(stock.item, stock.count)
        shops[shopNumber].inventory[stock.item] = shops[shopNumber].inventory[stock.item] + stock.count
        cb({item = stock.item, count = stock.count})

        MySQL.Async.execute('UPDATE owned_shops SET `inventory` = @inventory WHERE number = @shopnumber', {
            ['@shopnumber'] = shopNumber,
            ['@inventory'] = json.encode(shops[shopNumber].inventory)
        })

       else
        TriggerClientEvent("esx:showNotification", source, "~h~You dont have enough of ~g~" .. stock.item .. " ~w~!")
        cb(false)
       end

    else
      cb(false)
    end
end)

ESX.RegisterServerCallback('Hekson_shop:buyShop', function(source, cb, shopNumber)
    local xPlayer = ESX.GetPlayerFromId(source)

    local identifier = xPlayer.identifier
    if shops[shopNumber].shop.forsale then
        if shops[shopNumber].owner.identifier == identifier then
            TriggerClientEvent("esx:showNotification", source, "~h~You cant buy your shop !")
            cb(false)
            return
        end
       local xPlayer = ESX.GetPlayerFromId(source)

       if xPlayer.bank >= shops[shopNumber].shop.value then

        shops[shopNumber].shop.forsale = false
        xPlayer.removeBank(shops[shopNumber].shop.value)
        if shops[shopNumber].owner.identifier ~= "government" then
            local zplayer = ESX.GetPlayerFromIdentifier(shops[shopNumber].owner.identifier)
            if zplayer then
                zplayer.addBank(shops[shopNumber].shop.value)
                TriggerClientEvent('esx:showAdvancedNotification', zplayer.source, 'Bank', 'Transaction', "~o~" .. xPlayer.name .. "~w~ Buy your shop and ~g~$" .. shops[shopNumber].shop.value .. "~w~ sended to you bank!" , 'CHAR_BANK_MAZE', 9)
            else
                MySQL.Async.execute('UPDATE users SET `bank` = bank + @money WHERE number = @shopnumber', {
                    ['@shopnumber'] = shopNumber,
                    ['@money'] = shops[shopNumber].shop.value
                })
            end
        end
        shops[shopNumber].owner.name = xPlayer.name
        shops[shopNumber].owner.identifier = xPlayer.identifier
        TriggerClientEvent('Hekson_shop:clChangedata', -1, shopNumber, {name =  shops[shopNumber].owner.name, identifier = shops[shopNumber].owner.identifier, forsale = shops[shopNumber].shop.forsale, id = source})

        cb(shopNumber)

        MySQL.Async.execute('UPDATE owned_shops SET `owner` = @owner, `value` = @value WHERE number = @shopnumber', {
            ['@shopnumber'] = shopNumber,
            ['@owner'] = json.encode(shops[shopNumber].owner),
            ['@value'] = json.encode(shops[shopNumber].shop)
        })

       else
        TriggerClientEvent("esx:showNotification", source, "~h~You dont have enough money. ~g~$" .. tostring(shops[shopNumber].shop.value - xPlayer.bank) .. "~r~ less !")
        cb(false)
       end
        
    else
      cb(false)
    end
end)

ESX.RegisterServerCallback('Hekson_shop:getstatus', function(source, cb, shopNumber)
    local xPlayer = ESX.GetPlayerFromId(source)

    local identifier = xPlayer.identifier
    if shops[shopNumber].owner.identifier == identifier then
       cb({forsale = shops[shopNumber].shop.forsale, value = shops[shopNumber].shop.value, money = shops[shopNumber].money})
    else
      cb(false)
    end
end)

ESX.RegisterServerCallback('Hekson_shop:setstatus', function(source, cb, shopNumber, value, type)
    local xPlayer = ESX.GetPlayerFromId(source)

    local identifier = xPlayer.identifier
    if shops[shopNumber].owner.identifier == identifier then
    
       if type == "price" then
          shops[shopNumber].shop.value = value
          TriggerClientEvent('Hekson_shop:clChangedataCustom', -1, shopNumber, {type = "price", value = shops[shopNumber].shop.value})
          cb(shops[shopNumber].shop.value)
          MySQL.Async.execute('UPDATE owned_shops SET `value` = @value WHERE number = @shopnumber', {
            ['@shopnumber'] = shopNumber,
            ['@value'] = json.encode(shops[shopNumber].shop)
          })
       elseif type == "status" then
          if shops[shopNumber].shop.forsale then
            shops[shopNumber].shop.forsale = false
          else
            shops[shopNumber].shop.forsale = true
          end
          TriggerClientEvent('Hekson_shop:clChangedataCustom', -1, shopNumber, {type = "status", forsale = shops[shopNumber].shop.forsale})
          MySQL.Async.execute('UPDATE owned_shops SET `value` = @value WHERE number = @shopnumber', {
            ['@shopnumber'] = shopNumber,
            ['@value'] = json.encode(shops[shopNumber].shop)
          })
          cb(true)
       end

       cb(false)
        
    else
      cb(false)
    end
end)


Notification = function(message)
	TriggerClientEvent("esx:showNotification", source, message)
end

AddEventHandler('esx:playerLoaded', function(source)
    local xPlayer = ESX.GetPlayerFromId(source)

    local identifier = xPlayer.identifier
    local ownedShops = {}

    for k,v in pairs(shops) do
        if v.owner.identifier == identifier then
            table.insert(ownedShops, k)
        end
    end
    
    if ownedShops ~= {} then
        TriggerClientEvent('Hekson_shop:passTheShops', source, ownedShops)
    end

end)

AddEventHandler('onResourceStart', function(resourceName)
    if (GetCurrentResourceName() == resourceName) then
        Wait(2000)
        local xPlayers = ESX.GetPlayers()

        for i=1, #xPlayers, 1 do
            local xPlayer = ESX.GetPlayerFromId(xPlayers[i])

            local ownedShops = {}

            for k,v in pairs(shops) do
                if v.owner.identifier == xPlayer.identifier then
                    table.insert(ownedShops, k)
                end
            end

            if ownedShops ~= {} then
                TriggerClientEvent('Hekson_shop:passTheShops', xPlayer.source, ownedShops)
            end

        end

    end
end)

function isOwnerOfAnyShop(identifier)
    for k,v in pairs(shops) do
        if v.owner.identifier == identifier then
            return true
        end
    end

    return false
end

function RobShop(shopNumber)
    if shops[shopNumber] then
        local robbedMoney = (shops[shopNumber].money * 30) / 100
        if robbedMoney > 0 then
            shops[shopNumber].money = shops[shopNumber].money - robbedMoney
            MySQL.Async.execute('UPDATE owned_shops SET money = money - @remove WHERE number = @shopnumber', {
                ['@remove'] = robbedMoney,
                ['@shopnumber'] = shopNumber
            })
            return robbedMoney
        else
            return 500
        end
    else
        return 500
    end
end

function GetShopName(shopNumber)
    if shops[shopNumber] then
        return shops[shopNumber].name
    else
        return "N/A"
    end
end
