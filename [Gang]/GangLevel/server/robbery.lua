-- Robbery completion is accepted only from the corresponding server resource.
local deliveries = {}
local function gang(player)
    local name = player and player.gang and player.gang.name
    if type(name) == 'string' and name ~= '' and name ~= 'nogang' then return name end
end
local function decodeBase(value)
    if type(value) ~= 'string' then return end
    local ok, pos = pcall(json.decode, value)
    if not ok or type(pos) ~= 'table' then return end
    local x, y, z = tonumber(pos.x), tonumber(pos.y), tonumber(pos.z)
    if not x or not y or not z or x ~= x or y ~= y or z ~= z or math.abs(x)>20000 or math.abs(y)>20000 or math.abs(z)>20000 then return end
    return {x=x,y=y,z=z}
end
local function nearby(src, pos)
    if not pos or GetPlayerRoutingBucket(src) ~= 0 then return false end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) or GetEntityHealth(ped) <= 0 then return false end
    local c = GetEntityCoords(ped)
    local x,y,z = c.x-pos.x,c.y-pos.y,c.z-pos.z
    local radius = tonumber(Config.RobberyReturnRadius) or 15.0
    return x*x+y*y+z*z <= radius*radius
end
local function notify(src, text) TriggerClientEvent('esx:showNotification', src, text) end
local function saveXP(name, amount, callback, retry)
    retry = retry or 0
    MySQL.Async.fetchAll('SELECT xp, rank FROM gangs_data WHERE gang_name = @gang AND expire_time > NOW()', {['@gang']=name}, function(rows)
        local row = rows and rows[1]
        if not row then callback(false); return end
        local oldXP, oldRank = tonumber(row.xp) or 0, tonumber(row.rank) or 0
        local newXP, newRank = LimitXP(oldXP + amount), nil
        newRank = GetRank(newXP)
        if newXP == oldXP and newRank == oldRank then callback(true); return end
        MySQL.Async.execute('UPDATE gangs_data SET xp = @xp, rank = @rank WHERE gang_name = @gang AND expire_time > NOW() AND COALESCE(xp,0) = @oldxp AND COALESCE(rank,0) = @oldrank', {
            ['@gang']=name, ['@xp']=newXP, ['@rank']=newRank, ['@oldxp']=oldXP, ['@oldrank']=oldRank
        }, function(changed)
            if not changed or changed < 1 then
                if retry < 5 then saveXP(name, amount, callback, retry + 1) else callback(false) end
                return
            end
            for rank = oldRank + 1, newRank do TriggerEvent('GangXPSys:getNewLevel', rank, name) end
            for _, id in ipairs(ESX.GetPlayers()) do
                if gang(ESX.GetPlayerFromId(id)) == name then TriggerClientEvent('GangXPSys:update', id, newXP, newRank) end
            end
            TriggerEvent('GangXPSys:getGangsData')
            callback(true)
        end)
    end)
end

exports('RecordRobbery', function(src, kind)
    local rule = type(kind) == 'string' and Config.RobberyXP[kind]
    if not rule or GetInvokingResource() ~= rule.resource then return false end
    src = tonumber(src)
    local player = src and ESX.GetPlayerFromId(src)
    local name = gang(player)
    if not player or not player.identifier or not name then return false end
    local seconds, xp = tonumber(rule.seconds), tonumber(rule.xp)
    if not seconds or seconds <= 0 or not xp or xp <= 0 or xp % 1 ~= 0 then return false end
    local item = {identifier=player.identifier, gang=name, xp=xp, kind=kind, deadline=os.time()+math.floor(seconds), checking=false}
    deliveries[src] = deliveries[src] or {}
    table.insert(deliveries[src], item)
    notify(src, ('%s complete: return to your gang blip within %d minutes for %d gang XP.'):format(kind, math.ceil(seconds/60), xp))
    return true
end)
local function remove(src, item)
    local list=deliveries[src]
    if not list then return end
    for i=#list,1,-1 do if list[i] == item then table.remove(list,i); break end end
    if #list == 0 then deliveries[src]=nil end
end
local function contains(src,item)
    for _, v in ipairs(deliveries[src] or {}) do if v == item then return true end end
    return false
end
local function validPlayer(src, item)
    local p=ESX.GetPlayerFromId(src)
    return p and p.identifier == item.identifier and gang(p) == item.gang
end
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        for src, list in pairs(deliveries) do
            for i=#list,1,-1 do
                local item=list[i]
                if not item.checking then
                    if not validPlayer(src,item) then
                        remove(src,item)
                    elseif os.time() >= item.deadline then
                        remove(src,item); notify(src, 'Gang XP delivery expired.')
                    else
                        item.checking=true
                        MySQL.Async.fetchAll('SELECT blip FROM gangs_data WHERE gang_name = @gang AND expire_time > NOW()', {['@gang']=item.gang}, function(rows)
                            if not contains(src,item) then return end
                            if not validPlayer(src,item) or os.time() >= item.deadline then
                                remove(src,item); return
                            end
                            local base=rows and rows[1] and decodeBase(rows[1].blip)
                            if not base then
                                remove(src,item); notify(src,'Gang XP delivery cancelled: your gang has no active base blip.')
                            elseif nearby(src,base) then
                                -- Arrival is accepted before the deadline; the asynchronous save may finish later.
                                saveXP(item.gang,item.xp,function(ok)
                                    if not contains(src,item) then return end
                                    if ok then remove(src,item); notify(src,('Your gang earned %d XP.'):format(item.xp))
                                    else item.checking=false; notify(src,'Could not save gang XP; please stay at your base.') end
                                end)
                            else item.checking=false end
                        end)
                    end
                end
            end
        end
    end
end)
AddEventHandler('playerDropped', function() deliveries[source]=nil end)
