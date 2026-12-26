local rob = false
local robbers = {}
PlayersCrafting    = {}
local CopsConnected  = 0
ESX = nil

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

-- Validate each unique case and its position on the server, not the client's count.
local cases = {
	{x = 147.085, y = -1048.612, z = 29.346, heading = 70.326, isOpen = false},--
	{x = -626.735, y = -238.545, z = 38.057, heading = 214.907, isOpen = false},--
	{x = -625.697, y = -237.877, z = 38.057, heading = 217.311, isOpen = false},--
	{x = -626.825, y = -235.347, z = 38.057, heading = 33.745, isOpen = false},--
	{x = -625.77, y = -234.563, z = 38.057, heading = 33.572, isOpen = false},--
	{x = -627.957, y = -233.918, z = 38.057, heading = 215.214, isOpen = false},--
	{x = -626.971, y = -233.134, z = 38.057, heading = 215.532, isOpen = false},--
	{x = -624.433, y = -231.161, z = 38.057, heading = 305.159, isOpen = false},--
	{x = -623.045, y = -232.969, z = 38.057, heading = 303.496, isOpen = false},--
	{x = -620.265, y = -234.502, z = 38.057, heading = 217.504, isOpen = false},--
	{x = -619.225, y = -233.677, z = 38.057, heading = 213.35, isOpen = false},--
	{x = -620.025, y = -233.354, z = 38.057, heading = 34.18, isOpen = false},--
	{x = -617.487, y = -230.605, z = 38.057, heading = 309.177, isOpen = false},--
	{x = -618.304, y = -229.481, z = 38.057, heading = 304.243, isOpen = false},--
	{x = -619.741, y = -230.32, z = 38.057, heading = 124.283, isOpen = false},--
	{x = -619.686, y = -227.753, z = 38.057, heading = 305.245, isOpen = false},--
	{x = -620.481, y = -226.59, z = 38.057, heading = 304.677, isOpen = false},--
	{x = -621.098, y = -228.495, z = 38.057, heading = 127.046, isOpen = false},--
	{x = -623.855, y = -227.051, z = 38.057, heading = 38.605, isOpen = false},--
	{x = -624.977, y = -227.884, z = 38.057, heading = 48.847, isOpen = false},--
	{x = -624.056, y = -228.228, z = 38.057, heading = 216.443, isOpen = false},--
}
local sessions = {}
local function closeTo(src, pos, radius)
    local ped=GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) or GetEntityHealth(ped) <= 0 then return false end
    local p=GetEntityCoords(ped)
    local x,y,z=p.x-pos.x,p.y-pos.y,p.z-pos.z
    return x*x+y*y+z*z <= radius*radius
end
local function validSession(src, session)
    local player=ESX.GetPlayerFromId(src)
    return player and player.identifier == session.identifier and GetPlayerRoutingBucket(src) == 0 and closeTo(src,Stores[session.store].position,13.0)
end
AddEventHandler('playerDropped', function()
    if sessions[source] then sessions[source]=nil; rob=false end
end)


function get3DDistance(x1, y1, z1, x2, y2, z2)
	return math.sqrt(math.pow(x1 - x2, 2) + math.pow(y1 - y2, 2) + math.pow(z1 - z2, 2))
end

function CountCops()

	local xPlayers = ESX.GetPlayers()

	CopsConnected = 0

	for i=1, #xPlayers, 1 do
		local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
	if xPlayer.job.name == 'police' or xPlayer.job.name == 'sheriff' then
			CopsConnected = CopsConnected + 1
		end
	end

	SetTimeout(120 * 1000, CountCops)
end

CountCops()

RegisterServerEvent('esx_vangelico_robbery:toofar')
AddEventHandler('esx_vangelico_robbery:toofar', function(robb)
    local session=sessions[source]
    if not session or session.store ~= robb then return end
    sessions[source]=nil; rob=false
    TriggerClientEvent('esx_vangelico_robbery:toofarlocal',source)
    for _,id in ipairs(ESX.GetPlayers()) do TriggerClientEvent('esx_vangelico_robbery:killblip',id) end
end)

RegisterServerEvent('esx_vangelico_robbery:endrob')
AddEventHandler('esx_vangelico_robbery:endrob', function(robb)
    local src=source
    local session=sessions[src]
    if not session or session.store ~= robb or session.count < Config.MaxWindows or not validSession(src,session) then return end
    sessions[src]=nil; rob=false
    TriggerClientEvent('esx_vangelico_robbery:robberycomplete',src)
    TriggerClientEvent('esx:showNotification',src,_U('robbery_has_ended') .. Stores[robb].nameofstore)
    for _,id in ipairs(ESX.GetPlayers()) do TriggerClientEvent('esx_vangelico_robbery:killblip',id) end
    TriggerEvent('SetRobberyCoolDown','Javahery')
    if GetResourceState('GangLevel') == 'started' then exports['GangLevel']:RecordRobbery(src,'vangelico') end
end)

RegisterServerEvent('esx_vangelico_robbery:rob')
AddEventHandler('esx_vangelico_robbery:rob', function(robb)
	if GetPlayerRoutingBucket(source) ~= 0 then
		return
	end
	local source = source
	local xPlayer = ESX.GetPlayerFromId(source)
	local xPlayers = ESX.GetPlayers()
	
	if Stores[robb] then
        if rob or not xPlayer or not xPlayer.identifier or not closeTo(source,Stores[robb].position,13.0) then return end
        local cops=0
        for _,id in ipairs(xPlayers) do
            local p=ESX.GetPlayerFromId(id)
            if p and p.job and (p.job.name == 'police' or p.job.name == 'sheriff') then cops=cops+1 end
        end
        if cops < Config.RequiredCopsRob then return end


		local store = Stores[robb]

		if (os.time() - store.lastrobbed) < Config.SecBetwNextRob and store.lastrobbed ~= 0 then

            TriggerClientEvent('esx_vangelico_robbery:togliblip', source)
			TriggerClientEvent('esx:showNotification', source, _U('already_robbed') .. (Config.SecBetwNextRob - (os.time() - store.lastrobbed)) .. _U('seconds'))
			return
		end

		--if rob == false then

        sessions[source]={store=robb, identifier=xPlayer.identifier, count=0, cases={}, last=GetGameTimer()}
        local session=sessions[source]
        Citizen.CreateThread(function()
            while sessions[source] == session do
                Citizen.Wait(1000)
                if not validSession(source,session) then sessions[source]=nil; rob=false; break end
            end
        end)
			rob = true
			for i=1, #xPlayers, 1 do
				local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
			if xPlayer.job.name == 'police' or xPlayer.job.name == 'sheriff' or xPlayer.job.name == 'fbi' then
					TriggerClientEvent('esx:showNotification', xPlayers[i], _U('rob_in_prog') .. store.nameofstore)
					TriggerClientEvent('esx_vangelico_robbery:setblip', xPlayers[i], Stores[robb].position)
				end
			end

			TriggerClientEvent('esx:showNotification', source, _U('started_to_rob') .. store.nameofstore .. _U('do_not_move'))
			TriggerClientEvent('esx:showNotification', source, _U('alarm_triggered'))
			TriggerEvent('DiscordBot:ToDiscord', 'robbery', "Rob Log", GetPlayerName(source) .. ' Rob Javahery Ro Start Kard' ,'user', true, source, false)
			TriggerClientEvent('esx:showNotification', source, _U('hold_pos'))
			TriggerClientEvent('esx_vangelico_robbery:currentlyrobbing', source, robb)
            CancelEvent()
			Stores[robb].lastrobbed = os.time()
		--else
			--TriggerClientEvent('esx:showNotification', source, _U('robbery_already'))
		--end
	end
end)

RegisterServerEvent('esx_vangelico_robbery:gioielli')
AddEventHandler('esx_vangelico_robbery:gioielli', function(index)
    local src=source
    local session=sessions[src]
    index=tonumber(index)
    if not session or not index or index % 1 ~= 0 or index < 2 or not cases[index] or session.cases[index] or session.count >= Config.MaxWindows then return end
    if not validSession(src,session) or not closeTo(src,cases[index],2.5) or GetGameTimer()-session.last < 4000 then return end
    session.last=GetGameTimer(); session.cases[index]=true; session.count=session.count+1
    local player=ESX.GetPlayerFromId(src)
    player.addInventoryItem('jewels', math.random(Config.MinJewels,Config.MaxJewels))
end)

RegisterServerEvent('lester:vendita')
AddEventHandler('lester:vendita', function()

	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	local reward = math.floor(Config.PriceForOneJewel * Config.MaxJewelsSell)
	local item = xPlayer.getInventoryItem('jewels')
	if item.count >= Config.MaxJewelsSell then
		xPlayer.removeInventoryItem('jewels', Config.MaxJewelsSell)
		xPlayer.addMoney(reward)
	end
end)

ESX.RegisterServerCallback('esx_vangelico_robbery:conteggio', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)

	cb(CopsConnected)
end)

