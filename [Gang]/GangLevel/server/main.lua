CurrentID = nil
CurrentXP = 0
CurrentRank = 0
ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

RegisterNetEvent("GangXPSys:sync")
AddEventHandler("GangXPSys:sync", function()
    local _source = source
    local xPlayer = ESX.GetPlayerFromId(_source)

    if xPlayer.gang.name ~= 'nogang' then
        MySQL.Async.fetchAll('SELECT ID, xp, rank FROM gangs_data WHERE gang_name = @gang', {
            ['@gang'] = xPlayer.gang.name
        }, function(result)
            if #result > 0 then

                CurrentID = tonumber(result[1]["ID"])
                CurrentXP = tonumber(result[1]["xp"])
                CurrentRank = tonumber(result[1]["rank"])                
                    
                if Config.Leaderboard.Enabled then
                    FetchGangs(_source, CurrentID, CurrentXP, CurrentRank)
                    TriggerEvent("GangXPSys:getGangsData")
                else
                    TriggerClientEvent("GangXPSys:init", _source, CurrentID, CurrentXP, CurrentRank, false)
                    TriggerEvent("GangXPSys:getGangsData")
                end
            end
        end)
    end
end)

function GetGangs(gangs)
    local AllGangs = {}
    for k, v in pairs(gangs) do
        local gang = {
            name = v.gang_name,
            id = v.ID,
            xp = v.xp,
            rank = v.rank,
        }
        
        table.insert(AllGangs, gang)
    end
    return AllGangs
end

function FetchGangs(_source, CurrentID, CurrentXP, CurrentRank)
    MySQL.Async.fetchAll('SELECT * FROM gangs_data', {}, function(gangs)
        if #gangs > 0 then
            TriggerClientEvent("GangXPSys:init", _source, CurrentID, CurrentXP, CurrentRank, GetGangs(gangs))
        end
    end)
end

function GetRank(_xp)
    local len = #Config.Ranks
    for rank = 1, len do
        if rank < len then
            if Config.Ranks[rank + 1] > tonumber(_xp) then
                return rank
            end
        else
            return rank
        end
    end
end	

function IsInt(XPCheck)
    XPCheck = tonumber(XPCheck)
    if XPCheck and XPCheck == math.floor(XPCheck) then
        return true
    end
    return false
end

function LimitXP(XPCheck)
    local Max = tonumber(Config.Ranks[#Config.Ranks])

    if XPCheck > Max then
        XPCheck = Max
    elseif XPCheck < 0 then
        XPCheck = 0
    end

    return tonumber(XPCheck)
end

RegisterNetEvent("GangXPSys:setXP")
AddEventHandler("GangXPSys:setXP", function(_xp, _rank, GangName)
    _xp = tonumber(_xp)
    _rank = tonumber(_rank)

    MySQL.Async.fetchAll('SELECT rank FROM gangs_data WHERE gang_name = @gang', {
        ['@gang'] = GangName
    }, function(result)
        if #result > 0 then
            local oldRank = tonumber(result[1]["rank"])                
            if _rank > oldRank then
                for i = oldRank + 1, _rank do
                    TriggerEvent('GangXPSys:getNewLevel', i, GangName)
                end
            end
        end
    end)

    MySQL.Async.execute('UPDATE gangs_data SET xp = @xp, rank = @rank WHERE gang_name = @gang', {
        ['@gang'] = GangName,
        ['@xp'] = _xp,
        ['@rank'] = _rank
    }, function(result)
        CurrentXP = tonumber(_xp)
        CurrentRank = tonumber(_rank)
        local xPlayers, xP = ESX.GetPlayers(), nil
		for i=1, #xPlayers, 1 do
			xPlayer = ESX.GetPlayerFromId(xPlayers[i])
			if xPlayer.gang.name == GangName then
                TriggerClientEvent("GangXPSys:update", xPlayers[i], CurrentXP, CurrentRank)
			end
		end
        TriggerEvent("GangXPSys:getGangsData")
    end)
end)

function UpdatePlayer(GangName, xp)
    CurrentXP = tonumber(xp)
    CurrentRank = GetRank(CurrentXP)

    MySQL.Async.fetchAll('SELECT rank FROM gangs_data WHERE gang_name = @gang', {
        ['@gang'] = GangName
    }, function(result)
        if #result > 0 then
            local oldRank = tonumber(result[1]["rank"])                
            if CurrentRank > oldRank then
                for i = oldRank + 1, CurrentRank do
                    TriggerEvent('GangXPSys:getNewLevel', i, GangName)
                end
            end
        end
    end)

    MySQL.Async.execute('UPDATE gangs_data SET xp = @xp, rank = @rank WHERE gang_name = @gang', {
        ['@gang'] = GangName,
        ['@xp'] = CurrentXP,
        ['@rank'] = CurrentRank
    }, function(result)
        local xPlayers, xPlayer = ESX.GetPlayers(), nil
		for i=1, #xPlayers, 1 do
			xPlayer = ESX.GetPlayerFromId(xPlayers[i])
			if xPlayer.gang.name == GangName then
                TriggerClientEvent("GangXPSys:update", xPlayers[i], CurrentXP, CurrentRank)
			end
		end
    end)

    TriggerEvent("GangXPSys:getGangsData")
end

RegisterNetEvent("GangXPSys:getGangsData")
AddEventHandler("GangXPSys:getGangsData", function()
    MySQL.Async.fetchAll('SELECT * FROM gangs_data', {}, function(gangs)
        if #gangs > 0 then
            local xPlayers, xPlayer = ESX.GetPlayers(), nil
            for i=1, #xPlayers, 1 do
                xPlayer = ESX.GetPlayerFromId(xPlayers[i])
                if xPlayer.gang.name ~= 'nogang' then
                    TriggerClientEvent("GangXPSys:setPlayerData", xPlayers[i], GetGangs(gangs))
                end
            end
        end
    end)
end)

RegisterNetEvent("GangXPSys:addXP")
AddEventHandler("GangXPSys:addXP", function(GangName, XPAdd)
    if IsInt(XPAdd) then
        local NewXP = CurrentXP + XPAdd
        UpdatePlayer(GangName, LimitXP(NewXP))
    end
end)

RegisterNetEvent("GangXPSys:removeXP")
AddEventHandler("GangXPSys:removeXP", function(GangName, XPRemove)
    if IsInt(XPRemove) then
        local NewXP = CurrentXP - XPRemove
        UpdatePlayer(GangName, LimitXP(NewXP))
    end
end)

RegisterServerEvent('GangXPSys:giveGangVehicle')
AddEventHandler('GangXPSys:giveGangVehicle', function (vehicleProps, GangName)
	local _source = source

	MySQL.Async.execute('INSERT INTO owned_vehicles (owner, plate, vehicle, job) VALUES (@owner, @plate, @vehicle, @job)',
	{
		['@owner']   = GangName,
		['@plate']   = vehicleProps.plate,
		['@vehicle'] = json.encode(vehicleProps),
		['@job']	 = 'gang'
	}, function (rowsChanged)
        if rowsChanged > 0 then
            TriggerEvent('esx_advancedgarage:setVehicleState', vehicleProps.plate, true)
            local xPlayers, xPlayer = ESX.GetPlayers(), nil
            for i=1, #xPlayers, 1 do
                xPlayer = ESX.GetPlayerFromId(xPlayers[i])
                if xPlayer.gang.name == GangName then
                    TriggerClientEvent('esx:showNotification', xPlayers[i], "VasileNaghlie Ba Pelak ~g~"..vehicleProps.plate.. " ~s~Baraye Rank Up Shodan Be Gang Shoma Ezafe Shod")
                end
            end
        end
	end)
end)

RegisterNetEvent("GangXPSys:getNewLevel")
AddEventHandler("GangXPSys:getNewLevel", function(rank, GangName)
    if rank > 1 and rank < 11 then
        MySQL.Async.fetchAll('SELECT slot FROM gangs_data WHERE gang_name = @gang', {
            ['@gang'] = GangName
        }, function(result)
            if #result > 0 then
                Slot = tonumber(result[1]["slot"]) + 1
                MySQL.Async.execute('UPDATE gangs_data SET slot = @slot WHERE gang_name = @gang', {
                    ['@gang'] = GangName,
                    ['@slot'] = Slot
                })
            end
        end)

        if rank == 2 then
            local Gived = false
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(2000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^22 ^0Resid. ^1Yek Slot ^0Va ^3Mashin Exemplar ^0Be Gang Ezafe Shod Va Shoma ^42000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'exemplar', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 3 then
            local Gived = false
            ChangeVest(GangName, 60, 7000)
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(3000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^23 ^0Resid. ^1Yek Slot ^0Va ^3Mashin Dubsta2 ^0Be Gang Ezafe Shod. ^810% ^0Be Vest Gang Ezafe Shod Va ^81000$ ^0Az Gheymat Kharid Vest Kam Shod. Shoma ^43000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'dubsta2', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 4 then
            local Gived = false
            ChangeVest(GangName, 70, 6000)
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(4000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^24 ^0Resid. ^1Yek Slot ^0Va ^3Mashin Neon ^0Be Gang Ezafe Shod. ^810% ^0Be Vest Gang Ezafe Shod Va ^81000$ ^0Az Gheymat Kharid Vest Kam Shod. Shoma ^44000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'neon', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 5 then
            local Gived = false
            ChangeVest(GangName, 80, 5000)
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(5000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^25 ^0Resid. ^1Yek Slot ^0Va ^3Mashin Ninef ^0Be Gang Ezafe Shod. ^810% ^0Be Vest Gang Ezafe Shod Va ^81000$ ^0Az Gheymat Kharid Vest Kam Shod. Shoma ^45000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'ninef', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 6 then
            local Gived = false
            ChangeVest(GangName, 80, 4000)
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(6000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^26 ^0Resid. ^1Yek Slot ^0Va ^3Mashin Baller6 ^0Be Gang Ezafe Shod. ^81000$ ^0Az Gheymat Kharid Vest Kam Shod. Shoma ^46000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'baller6', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 7 then
            local Gived = false
            ChangeVest(GangName, 80, 3000)
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(7000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^27 ^0Resid. ^1Yek Slot ^0Va ^3Mashin Nero ^0Be Gang Ezafe Shod. ^81000$ ^0Az Gheymat Kharid Vest Kam Shod. Shoma ^47000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'nero', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 8 then
            local Gived = false
            ChangeVest(GangName, 80, 3000)
            MySQL.Async.execute('UPDATE gangs_data SET lockpick = 1 WHERE gang_name = @gang', {
                ['@gang'] = GangName
            })
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(8000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^28 ^0Resid. ^1Yek Slot ^0Va ^32 Mashin Toros Va Kuruma2 ^0Be Gang Ezafe Shod. ^81000$ ^0Az Gheymat Kharid Vest Kam Shod Va Ghabeliyate ^1LockPick ^0Az Menu F5 Be Gang Ezafe Shod. Shoma ^48000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'toros', GangName)
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'kuruma2', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 9 then
            local Gived = false
            ChangeVest(GangName, 80, 2000)
            MySQL.Async.execute('UPDATE gangs_data SET helimodel = @helimodel WHERE gang_name = @gang', {
                ['@gang'] = GangName,
                ['@helimodel'] = buzzard2,
            })
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(9000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^29 ^0Resid. ^1Yek Slot ^0Va ^32 Mashin Zentorno Va Voltic ^0Be Gang Ezafe Shod. ^81000$ ^0Az Gheymat Kharid Vest Kam Shod Va ^1Helicopter Buzzard ^0Baraye Gang Faal Shod (Az Admin Bekhayd Ta Mahal Spawn Set Kone). Shoma ^49000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'zentorno', GangName)
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'voltic', GangName)
                        Gived = true
                    end
                end
            end
        elseif rank == 10 then
            local Gived = false
            ChangeVest(GangName, 80, 0)
            MySQL.Async.execute('UPDATE gangs_data SET gps = @gps WHERE gang_name = @gang', {
                ['@gang'] = GangName,
                ['@gps'] = 1,
            })
            local aPlayers = ESX.GetPlayers()
            for i=1, #aPlayers, 1 do
                local GangMember = ESX.GetPlayerFromId(aPlayers[i])
                if GangMember.gang.name == GangName then
                    GangMember.setGang(GangName, GangMember.gang.grade)
                    GangMember.addMoney(10000)
                    TriggerClientEvent('chatMessage', aPlayers[i], "[ Gang Level ] :", {255, 0, 0}, " ^0Gang Shoma Be Rank ^210 ^0Resid. ^1Yek Slot ^0Va ^33 Mashin Visione Va Caracara2 Va Mgt ^0Be Gang Ezafe Shod. Armor Gang Shoma ^8Rayegan ^0Shod. Shoma ^410000$ Pool Naghd ^0Jahate Rank Up Shodan Daryaft Kardid")
                    if not Gived then
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'visione', GangName)
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'caracara2', GangName)
                        TriggerClientEvent('addGangCarXP', aPlayers[i], 'Mgt', GangName)
                        Gived = true
                    end
                end
            end
        end
    end
end)


function ChangeVest(gang, bulletproof, price)
    MySQL.Async.execute('UPDATE gangs_data SET bulletproof = @bulletproof, price = @price WHERE gang_name = @gang', {
        ['@gang'] = gang,
        ['@bulletproof'] = bulletproof,
        ['@price'] = price
    })
end

