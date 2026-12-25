local ESX
TriggerEvent('esx:getSharedObject', function(shared) ESX = shared end)

local duty, active, nodeCooldowns = {}, {}, {}

local function notify(src, text)
    TriggerClientEvent('esx:showNotification', src, text)
end

local function miner(src)
    local p = ESX and ESX.GetPlayerFromId(src)
    if p and p.job and p.job.name == Config.Job then return p end
end

local function at(src, point)
    local ped = GetPlayerPed(src)
    if not point or not ped or ped == 0 or not DoesEntityExist(ped) or GetEntityHealth(ped) <= 0 then return false end
    local p = GetEntityCoords(ped)
    local dx, dy, dz = p.x - point.x, p.y - point.y, p.z - point.z
    return dx * dx + dy * dy + dz * dz <= Config.ServerDistance * Config.ServerDistance
end

local function inventory(player, item)
    if not player.getInventoryItem then return nil end
    return player.getInventoryItem(item)
end

local function canCarry(player, item, amount)
    local entry = inventory(player, item)
    if not entry then return false end
    if player.canCarryItem then return player.canCarryItem(item, amount) end
    local limit = tonumber(entry.limit)
    return limit ~= nil and (limit == -1 or (tonumber(entry.count) or 0) + amount <= limit)
end

local function amount(value)
    local n = tonumber(value)
    if not n or n ~= n or n % 1 ~= 0 or n < 1 or n > Config.MaxAmount then return nil end
    return n
end

local function finish(src, action, ok, message)
    if active[src] ~= action then return end
    active[src] = nil
    TriggerClientEvent('esx_minerjob:actionFinished', src, ok, message)
end

local function cancel(src, message)
    if active[src] then finish(src, active[src], false, message or 'Action cancelled.') end
end

-- Timed actions are owned by the server. Check location/job repeatedly, not just at payout.
local function begin(src, player, point, duration, kind, onComplete)
    local action = {identifier = player.identifier}
    active[src] = action
    duration = math.max(1000, math.floor(tonumber(duration) or 1000))
    TriggerClientEvent('esx_minerjob:actionStarted', src, kind, duration)
    local elapsed = 0
    local function tick()
        if active[src] ~= action then return end
        local current = miner(src)
        if not current or current.identifier ~= action.identifier or not duty[src] or not at(src, point) then
            finish(src, action, false, 'Action cancelled: you left the work area or went off duty.')
            return
        end
        if elapsed >= duration then
            onComplete(current, action)
            return
        end
        local delay = math.min(500, duration - elapsed)
        elapsed = elapsed + delay
        SetTimeout(delay, tick)
    end
    tick()
end

RegisterNetEvent('esx_minerjob:setDuty')
AddEventHandler('esx_minerjob:setDuty', function(enabled)
    local src = source
    if type(enabled) ~= 'boolean' or not miner(src) or not at(src, Config.Locker) then
        TriggerClientEvent('esx_minerjob:dutyChanged', src, duty[src] == true)
        notify(src, 'You must be a miner at the locker to change duty.')
        return
    end
    duty[src] = enabled and true or nil
    if not enabled then cancel(src, 'You went off duty.') end
    TriggerClientEvent('esx_minerjob:dutyChanged', src, enabled)
end)

RegisterNetEvent('esx_minerjob:mine')
AddEventHandler('esx_minerjob:mine', function(kind, index)
    local src, p = source, miner(source)
    local mine = type(kind) == 'string' and Config.Mines[kind] or nil
    index = tonumber(index)
    local point = mine and index and index % 1 == 0 and mine.positions[index] or nil
    if not p or not duty[src] or active[src] or not point or not at(src, point) then return end
    local key = kind .. ':' .. index
    local cooldown = nodeCooldowns[src] and nodeCooldowns[src][key]
    if cooldown and GetGameTimer() - cooldown < math.max(0, tonumber(Config.NodeCooldown) or 0) then
        notify(src, 'This deposit needs time to recover. Try another vein.'); return
    end
    if not canCarry(p, mine.item, 1) then notify(src, 'Inventory is full or this ore is not registered.'); return end
    begin(src, p, point, Config.MiningDuration, 'mining', function(current, action)
        if not canCarry(current, mine.item, 1) then finish(src, action, false, 'Inventory is full.'); return end
        nodeCooldowns[src] = nodeCooldowns[src] or {}
        nodeCooldowns[src][key] = GetGameTimer()
        local chance = math.max(0, math.min(100, tonumber(Config.MiningChance) or 0))
        if math.random(1, 100) <= chance then
            local bonusChance = math.max(0, math.min(100, tonumber(Config.BonusChance) or 0))
            local quantity = math.random(1, 100) <= bonusChance and canCarry(current, mine.item, 2) and 2 or 1
            current.addInventoryItem(mine.item, quantity)
            finish(src, action, true, ('Extracted %d unit(s) from %s.'):format(quantity, mine.label))
        else
            finish(src, action, true, 'You did not find ore this time.')
        end
    end)
end)

RegisterNetEvent('esx_minerjob:process')
AddEventHandler('esx_minerjob:process', function(kind, quantity)
    local src, p, count = source, miner(source), amount(quantity)
    local recipe = type(kind) == 'string' and Config.Recipes[kind] or nil
    if not p or not duty[src] or active[src] or not recipe or not count or not at(src, Config.Furnace) then return end
    local raw = inventory(p, recipe.input)
    if not raw or (tonumber(raw.count) or 0) < count then notify(src, 'Not enough ore.'); return end
    if not canCarry(p, recipe.output, count) then notify(src, 'Inventory is full or the output is not registered.'); return end
    begin(src, p, Config.Furnace, Config.ProcessingDuration, 'processing', function(current, action)
        local stock = inventory(current, recipe.input)
        if not stock or (tonumber(stock.count) or 0) < count or not canCarry(current, recipe.output, count) then
            finish(src, action, false, 'Processing cancelled: stock or capacity changed.'); return
        end
        current.removeInventoryItem(recipe.input, count)
        current.addInventoryItem(recipe.output, count)
        finish(src, action, true, ('Processed %d %s.'):format(count, recipe.label))
    end)
end)

RegisterNetEvent('esx_minerjob:sell')
AddEventHandler('esx_minerjob:sell', function(item, quantity)
    local src, p, count = source, miner(source), amount(quantity)
    local price = type(item) == 'string' and tonumber(Config.Prices[item]) or nil
    if not p or not duty[src] or active[src] or not count or not price or price < 0 or not at(src, Config.Buyer) then return end
    local stock = inventory(p, item)
    if not stock or (tonumber(stock.count) or 0) < count then notify(src, 'Not enough items.'); return end
    local total = math.floor(price * count)
    p.removeInventoryItem(item, count)
    p.addMoney(total)
    notify(src, ('Sold %d %s for $%d.'):format(count, stock.label or item, total))
end)

RegisterNetEvent('esx_minerjob:cancel')
AddEventHandler('esx_minerjob:cancel', function() cancel(source) end)
AddEventHandler('esx:setJob', function(src, job)
    if not job or job.name ~= Config.Job then duty[src] = nil; cancel(src, 'Your job changed.') end
end)
AddEventHandler('playerDropped', function() duty[source], active[source], nodeCooldowns[source] = nil, nil, nil end)
