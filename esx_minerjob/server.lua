ESX = nil
TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

local onDuty, lastMine, processing = {}, {}, {}
local recipes = {washed_stone = 'stone', cuched_iron = 'iron'}

local function notify(src, message)
    TriggerClientEvent('esx:showNotification', src, message)
end

local function validPlayer(src)
    local player = ESX and ESX.GetPlayerFromId(src)
    if not player or not player.job or player.job.name ~= 'miner' then return nil end
    return player
end

local function near(src, point, distance)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) or not point then return false end
    local p = GetEntityCoords(ped)
    local dx, dy, dz = p.x - point.x, p.y - point.y, p.z - point.z
    return dx * dx + dy * dy + dz * dz <= distance * distance
end

local function atAny(src, positions)
    for _, point in ipairs(positions) do
        if near(src, point.coords, Config.MiningDistance) then return true end
    end
    return false
end

local function validAmount(value)
    local n = tonumber(value)
    if not n or n ~= n or n % 1 ~= 0 or n < 1 or n > Config.MaxTransaction then return nil end
    return n
end

local function canCarry(player, itemName, count)
    local item = player.getInventoryItem(itemName)
    if not item then return false end
    if player.canCarryItem then return player.canCarryItem(itemName, count) end
    local limit = tonumber(item.limit)
    return limit ~= nil and (limit == -1 or (tonumber(item.count) or 0) + count <= limit)
end

RegisterNetEvent('esx_mining:setDuty')
AddEventHandler('esx_mining:setDuty', function(enabled)
    local src = source
    local player = validPlayer(src)
    if type(enabled) ~= 'boolean' or not player or not near(src, Config.ClackLoc, Config.InteractionDistance) then
        TriggerClientEvent('esx_mining:dutyResult', src, onDuty[src] == true)
        return
    end
    onDuty[src] = enabled and true or nil
    if not enabled then processing[src] = nil end
    TriggerClientEvent('esx_mining:dutyResult', src, enabled)
end)

local function mine(src, positions, itemName)
    local player = validPlayer(src)
    if not player or not onDuty[src] or processing[src] or not atAny(src, positions) then return end
    local now = GetGameTimer()
    if lastMine[src] and (now - lastMine[src]) < Config.MiningCooldownMs then return end
    lastMine[src] = now
    if math.random(1, 100) > math.max(0, math.min(100, Config.ChanceToGetItem)) then return end
    if not canCarry(player, itemName, 1) then notify(src, 'Inventory full or mining item is not registered.'); return end
    player.addInventoryItem(itemName, 1)
end

RegisterNetEvent('esx_mining:getItem')
AddEventHandler('esx_mining:getItem', function() mine(source, Config.MiningPositions, 'washed_stone') end)
RegisterNetEvent('esx_mining:getItem2')
AddEventHandler('esx_mining:getItem2', function() mine(source, Config.IronPosition, 'cuched_iron') end)

RegisterNetEvent('esx_mining:craftitem')
AddEventHandler('esx_mining:craftitem', function(amount, olditem)
    local src = source
    local count, output = validAmount(amount), type(olditem) == 'string' and recipes[olditem] or nil
    local player = validPlayer(src)
    if not player or not onDuty[src] or processing[src] or not count or not output
        or not near(src, Config.ProcessLoc, Config.InteractionDistance) then return end
    local ingredient = player.getInventoryItem(olditem)
    if not ingredient or (tonumber(ingredient.count) or 0) < count then notify(src, 'Not enough materials.'); return end
    if not canCarry(player, output, count) then notify(src, 'Inventory full or output item is not registered.'); return end
    local job = {identifier = player.identifier}
    processing[src] = job
    local duration = math.max(1000, math.floor(tonumber(Config.ProcessingTimeMs) or 30000))
    TriggerClientEvent('esx_mining:doAnimation', src, duration)
    SetTimeout(duration, function()
        if processing[src] ~= job then return end
        processing[src] = nil
        local current = validPlayer(src)
        if not current or current.identifier ~= job.identifier or not onDuty[src]
            or not near(src, Config.ProcessLoc, Config.InteractionDistance) then notify(src, 'Processing cancelled.'); return end
        local stock = current.getInventoryItem(olditem)
        if not stock or (tonumber(stock.count) or 0) < count or not canCarry(current, output, count) then
            notify(src, 'Processing cancelled: stock or capacity changed.'); return
        end
        current.removeInventoryItem(olditem, count)
        current.addInventoryItem(output, count)
        notify(src, ('Processed %s item(s).'):format(count))
    end)
end)

RegisterNetEvent('esx_mining:SellItems')
AddEventHandler('esx_mining:SellItems', function(itemName, amount)
    local src = source
    local player, count = validPlayer(src), validAmount(amount)
    local price = type(itemName) == 'string' and tonumber(Config.shopItems[itemName]) or nil
    if not player or not onDuty[src] or processing[src] or not count or not price or price < 0
        or not near(src, Config.SellLoc, Config.InteractionDistance) then return end
    local item = player.getInventoryItem(itemName)
    if not item or (tonumber(item.count) or 0) < count then notify(src, 'Not enough items.'); return end
    player.removeInventoryItem(itemName, count)
    player.addMoney(math.floor(price * count))
    notify(src, ('Sold %s x %s for $%s.'):format(count, item.label or itemName, math.floor(price * count)))
end)

AddEventHandler('playerDropped', function() onDuty[source], lastMine[source], processing[source] = nil, nil, nil end)
AddEventHandler('esx:setJob', function(src, job)
    if not job or job.name ~= 'miner' then onDuty[src], lastMine[src], processing[src] = nil, nil, nil end
end)
