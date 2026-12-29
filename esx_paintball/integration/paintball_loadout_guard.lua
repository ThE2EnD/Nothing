-- Load inside essentialmode, after server/functions.lua and before server/main.lua.
-- Paintball guns exist on the ped only; they must never replace the real loadout.
local paintballLoadouts = {}

local function copy(value, seen)
    if type(value) ~= 'table' then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for k, v in pairs(value) do result[copy(k, seen)] = copy(v, seen) end
    return result
end

-- Server-side calls only; no network event can start or end the guard.
function ESX.BeginPaintballLoadout(playerId)
    local player = Users[playerId]
    if not player or not player.identifier or type(player.loadout) ~= 'table' or paintballLoadouts[playerId] then return nil end
    local original = copy(player.loadout)
    paintballLoadouts[playerId] = { identifier = player.identifier, loadout = original }
    return copy(original)
end

function ESX.IsPaintballLoadoutProtected(playerId)
    local guard, player = paintballLoadouts[playerId], Users[playerId]
    return guard ~= nil and player ~= nil and guard.identifier == player.identifier
end

function ESX.EndPaintballLoadout(playerId)
    local guard, player = paintballLoadouts[playerId], Users[playerId]
    if not guard or not player or guard.identifier ~= player.identifier then return false end
    player.set('loadout', copy(guard.loadout))
    paintballLoadouts[playerId] = nil
    return true
end

-- Called directly by EssentialMode before its disconnect database save.
function ESX.FinishPaintballLoadoutOnDrop(playerId)
    local guard = paintballLoadouts[playerId]
    if not guard then return end
    local player = Users[playerId]
    if player and player.identifier == guard.identifier then
        player.set('loadout', copy(guard.loadout))
    end
    paintballLoadouts[playerId] = nil
end
