-- Gang crafting: all authorization, recipe and inventory decisions are server-side.
local pending = {}

local function playerGang(player)
    local gang = player and player.gang
    if not gang or type(gang.name) ~= 'string' or gang.name == '' or gang.name == 'nogang' then return nil end
    return gang.name
end

local function readCraftData(gang, cb)
    MySQL.Async.fetchAll('SELECT craft, craft_access FROM gangs_data WHERE gang_name = @gang AND expire_time > NOW()', {
        ['@gang'] = gang
    }, function(rows) cb(rows and rows[1] or nil) end)
end

local function decodePosition(value)
    if type(value) ~= 'string' or value == '' then return nil end
    local ok, point = pcall(json.decode, value)
    if not ok or type(point) ~= 'table' then return nil end
    local x, y, z = tonumber(point.x), tonumber(point.y), tonumber(point.z)
    if not x or not y or not z or x ~= x or y ~= y or z ~= z or math.abs(x) > 20000 or math.abs(y) > 20000 or math.abs(z) > 20000 then return nil end
    return {x = x, y = y, z = z}
end

local function nearCraftPoint(source, point)
    if not point then return false end
    local ped = GetPlayerPed(source)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return false end
    local coords = GetEntityCoords(ped)
    local dx, dy, dz = coords.x - point.x, coords.y - point.y, coords.z - point.z
    local distance = tonumber(Config.Crafting.maxDistance) or 2.5
    return dx * dx + dy * dy + dz * dz <= distance * distance
end

local function recipeList()
    local list = {}
    for id, recipe in pairs(Config.Crafting.recipes or {}) do
        list[#list + 1] = {id = id, label = recipe.label, materials = recipe.materials}
    end
    table.sort(list, function(a, b) return tostring(a.label) < tostring(b.label) end)
    return list
end

ESX.RegisterServerCallback('gangs:getCraftingInfo', function(source, cb)
    local player = ESX.GetPlayerFromId(source)
    local gang = playerGang(player)
    if not gang then cb(nil); return end
    readCraftData(gang, function(row)
        local current = ESX.GetPlayerFromId(source)
        if not row or not current or playerGang(current) ~= gang then cb(nil); return end
        cb({location = decodePosition(row.craft), access = tonumber(row.craft_access) or 2,
            grade = tonumber(current.gang.grade) or 0, recipes = recipeList()})
    end)
end)

ESX.RegisterServerCallback('gangs:setCraftAccess', function(source, cb, value)
    local player = ESX.GetPlayerFromId(source)
    local gang = playerGang(player)
    local grade = tonumber(value)
    if not gang or tonumber(player.gang.grade) ~= 6 or player.gang.label ~= 'gang'
        or not grade or grade % 1 ~= 0 or grade < 0 or grade > 6 then cb(false); return end
    MySQL.Async.execute('UPDATE gangs_data SET craft_access = @grade WHERE gang_name = @gang AND expire_time > NOW()', {
        ['@grade'] = grade, ['@gang'] = gang
    }, function(rows)
        local ok = rows and rows > 0
        if ok then TriggerClientEvent('gangs:craftUpdated', -1, gang) end
        cb(ok == true)
    end)
end)

-- This is a server-only event called by the existing permission-20 /changegangdata command.
AddEventHandler('gangs:changeGangData', function(gang, option, position, adminSource)
    if option ~= 'craft' then return end
    local admin = ESX.GetPlayerFromId(adminSource)
    if not admin or not admin.get or not admin.get('aduty') or type(gang) ~= 'string'
        or not ESX.DoesGangExist(gang, 6) or type(position) ~= 'table' then return end
    local x, y, z = tonumber(position.x), tonumber(position.y), tonumber(position.z)
    if not x or not y or not z or x ~= x or y ~= y or z ~= z or math.abs(x) > 20000 or math.abs(y) > 20000 or math.abs(z) > 20000 then return end
    MySQL.Async.execute('UPDATE gangs_data SET craft = @point WHERE gang_name = @gang AND expire_time > NOW()', {
        ['@point'] = json.encode({x = x, y = y, z = z}), ['@gang'] = gang
    }, function(rows)
        if rows and rows > 0 then
            TriggerClientEvent('gangs:craftUpdated', -1, gang)
            TriggerClientEvent('esx:showNotification', adminSource, 'Craft location updated for ' .. gang .. '.')
        else
            TriggerClientEvent('esx:showNotification', adminSource, 'Could not update the craft location.')
        end
    end)
end)

local function validRecipe(recipe)
    if type(recipe) ~= 'table' or type(recipe.item) ~= 'string' or type(recipe.materials) ~= 'table'
        or (recipe.kind ~= 'weapon' and recipe.kind ~= 'item') then return false end
    local output = tonumber(recipe.count)
    if not output or output ~= 1 then return false end
    local found = false
    for item, amount in pairs(recipe.materials) do
        if type(item) ~= 'string' or not tonumber(amount) or tonumber(amount) <= 0 or tonumber(amount) % 1 ~= 0 then return false end
        found = true
    end
    return found
end

local function canMake(player, recipe)
    for item, amount in pairs(recipe.materials) do
        local inventory = player.getInventoryItem(item)
        if not inventory or (tonumber(inventory.count) or 0) < tonumber(amount) then return false, 'Not enough ' .. item .. '.' end
    end
    if recipe.kind == 'weapon' then
        if not player.hasWeapon or not player.addWeapon then return false, 'Weapon inventory is not supported.' end
        if player.hasWeapon(recipe.item) then return false, 'You already have this weapon.' end
    else
        local target = player.getInventoryItem(recipe.item)
        if not target then return false, 'The output item is not registered.' end
        if player.canCarryItem then
            if not player.canCarryItem(recipe.item, 1) then return false, 'Not enough inventory space.' end
        elseif tonumber(target.limit) then
            if tonumber(target.limit) ~= -1 and (tonumber(target.count) or 0) + 1 > tonumber(target.limit) then return false, 'Not enough inventory space.' end
        else
            return false, 'Inventory capacity cannot be verified.'
        end
    end
    return true
end

ESX.RegisterServerCallback('gangs:craftItem', function(source, cb, recipeId)
    local player = ESX.GetPlayerFromId(source)
    local gang = playerGang(player)
    local recipe = type(recipeId) == 'string' and Config.Crafting.recipes[recipeId] or nil
    if not gang or not validRecipe(recipe) then cb({ok = false, message = 'Invalid crafting request.'}); return end
    if pending[source] then cb({ok = false, message = 'You are already crafting.'}); return end
    local request = {gang = gang, identifier = player.identifier}
    pending[source] = request
    local function fail(message)
        if pending[source] == request then pending[source] = nil; cb({ok = false, message = message}) end
    end
    local function check(row)
        local current = ESX.GetPlayerFromId(source)
        if not row or not current or current.identifier ~= request.identifier or playerGang(current) ~= gang
            or (tonumber(current.gang.grade) or 0) < (tonumber(row.craft_access) or 2)
            or not nearCraftPoint(source, decodePosition(row.craft)) then
            return nil, 'You must have access and be at your gang crafting point.'
        end
        local ok, message = canMake(current, recipe)
        if not ok then return nil, message end
        return current
    end
    readCraftData(gang, function(row)
        if pending[source] ~= request then return end
        local current, message = check(row)
        if not current then fail(message); return end
        local duration = math.max(1000, math.min(120000, tonumber(Config.Crafting.durationMs) or 10000))
        SetTimeout(duration, function()
            if pending[source] ~= request then return end
            readCraftData(gang, function(latest)
                if pending[source] ~= request then return end
                local crafter, errorMessage = check(latest)
                if not crafter then fail(errorMessage); return end
                local removed = {}
                local ok = pcall(function()
                    for item, amount in pairs(recipe.materials) do
                        crafter.removeInventoryItem(item, amount)
                        removed[item] = amount
                    end
                    if recipe.kind == 'weapon' then crafter.addWeapon(recipe.item, 0)
                    else crafter.addInventoryItem(recipe.item, 1) end
                end)
                if not ok then
                    for item, amount in pairs(removed) do pcall(crafter.addInventoryItem, item, amount) end
                    fail('Crafting failed; materials were returned where possible.')
                    return
                end
                pending[source] = nil
                cb({ok = true, message = 'Crafted ' .. recipe.label .. '.'})
            end)
        end)
    end)
end)

AddEventHandler('playerDropped', function() pending[source] = nil end)
