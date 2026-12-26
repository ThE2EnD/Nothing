local rob = false
local robbers = {}
ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- XP eligibility is tracked independently of the legacy client cancellation events.
local xpAttempts = {}
local function xpNear(src, position, radius)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) or GetEntityHealth(ped) <= 0 then return false end
    local p = GetEntityCoords(ped)
    local dx,dy,dz=p.x-position.x,p.y-position.y,p.z-position.z
    return dx*dx+dy*dy+dz*dz <= radius*radius
end
local function xpStart(src, position, radius)
    local player=ESX.GetPlayerFromId(src)
    if not player or not player.identifier or GetPlayerRoutingBucket(src) ~= 0 or not xpNear(src,position,3.0) then return nil end
    local attempt={identifier=player.identifier, position=position, radius=radius, valid=true}
    xpAttempts[src]=attempt
    Citizen.CreateThread(function()
        while xpAttempts[src] == attempt and attempt.valid do
            Citizen.Wait(1000)
            local current=ESX.GetPlayerFromId(src)
            if not current or current.identifier ~= attempt.identifier or GetPlayerRoutingBucket(src) ~= 0 or not xpNear(src,position,radius) then attempt.valid=false end
        end
    end)
    return attempt
end
local function xpComplete(src, attempt, kind)
    local player=ESX.GetPlayerFromId(src)
    local eligible = attempt and xpAttempts[src] == attempt and attempt.valid and player and player.identifier == attempt.identifier and GetPlayerRoutingBucket(src) == 0 and xpNear(src,attempt.position,attempt.radius)
    if attempt and xpAttempts[src] == attempt then xpAttempts[src]=nil end
    if eligible and GetResourceState('GangLevel') == 'started' then exports['GangLevel']:RecordRobbery(src,kind) end
end
AddEventHandler('playerDropped',function() xpAttempts[source]=nil end)


RegisterServerEvent('esx_holdup:tooFar')
AddEventHandler('esx_holdup:tooFar', function(currentStore)
	local _source = source
	local xPlayers = ESX.GetPlayers()
	if not robbers[_source] or robbers[_source] ~= currentStore or not Stores[currentStore] then return end
	xpAttempts[_source] = nil
	rob = false

	for i=1, #xPlayers, 1 do
		local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
		
		if xPlayer.job.name == 'police' or xPlayer.job.name == 'sheriff' then
			TriggerClientEvent('esx:showNotification', xPlayers[i], _U('robbery_cancelled_at', Stores[currentStore].nameOfStore))
			TriggerClientEvent('esx_holdup:killBlip', xPlayers[i])
		end
	end

	if robbers[_source] then
		TriggerClientEvent('esx_holdup:tooFar', _source)
		robbers[_source] = nil
		TriggerClientEvent('esx:showNotification', _source, _U('robbery_cancelled_at', Stores[currentStore].nameOfStore))
	end
end)

RegisterServerEvent('esx_holdup:robberyStarted')
AddEventHandler('esx_holdup:robberyStarted', function(currentStore)
	if GetPlayerRoutingBucket(source) ~= 0 then
		return
	end
	local _source  = source
	local xPlayer  = ESX.GetPlayerFromId(_source)
	local xPlayers = ESX.GetPlayers()

	if Stores[currentStore] then
		local store = Stores[currentStore]

		if (os.time() - store.lastRobbed) < Config.TimerBeforeNewRob and store.lastRobbed ~= 0 then
			TriggerClientEvent('esx:showNotification', _source, _U('recently_robbed', Config.TimerBeforeNewRob - (os.time() - store.lastRobbed)))
			return
		end

		local cops = 0
		for i=1, #xPlayers, 1 do
			local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
			if xPlayer.job.name == 'police' or xPlayer.job.name == 'sheriff' then
				cops = cops + 1
			end
		end

		if not rob then
			if cops >= Config.PoliceNumberRequired then
				rob = true

				for i=1, #xPlayers, 1 do
					local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
					if xPlayer.job.name == 'police' or xPlayer.job.name == 'sheriff' then
						TriggerClientEvent('esx:showNotification', xPlayers[i], _U('rob_in_prog', store.nameOfStore))
						TriggerClientEvent('esx_holdup:setBlip', xPlayers[i], Stores[currentStore].position)
					end
				end

				TriggerClientEvent('esx:showNotification', _source, _U('started_to_rob', store.nameOfStore))
				TriggerClientEvent('esx:showNotification', _source, _U('alarm_triggered'))
				
				TriggerClientEvent('esx_holdup:currentlyRobbing', _source, currentStore)
				TriggerClientEvent('esx_holdup:startTimer', _source)
				
				Stores[currentStore].lastRobbed = os.time()
				robbers[_source] = currentStore
                local xpAttempt = xpStart(_source, store.position, Config.MaxDistance + 2.0)

				SetTimeout(store.secondsRemaining * 1000, function()
					if robbers[_source] == currentStore then
                        xpComplete(_source, xpAttempt, 'shop')
                        robbers[_source] = nil
						rob = false
						if xPlayer then
							TriggerClientEvent('esx_holdup:robberyComplete', _source, store.reward)

							if Config.GiveBlackMoney then
								xPlayer.addMoney(store.reward)
							else
								xPlayer.addMoney(store.reward)
							end
							local xPlayers, xPlayer = ESX.GetPlayers(), nil
							for i=1, #xPlayers, 1 do
								xPlayer = ESX.GetPlayerFromId(xPlayers[i])

								if xPlayer.job.name == 'police' or xPlayer.job.name == 'sheriff' then
									TriggerClientEvent('esx:showNotification', xPlayers[i], _U('robbery_complete_at', store.nameOfStore))
									TriggerClientEvent('esx_holdup:killBlip', xPlayers[i])
								end
							end
						end
					end
				end)
			else
				TriggerClientEvent('esx:showNotification', _source, _U('min_police', Config.PoliceNumberRequired))
			end
		else
			TriggerClientEvent('esx:showNotification', _source, _U('robbery_already'))
		end
	end
end)