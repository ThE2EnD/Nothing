ESX = nil
local rcount = 1
local reqs = {}

TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)

AddEventHandler('esx:playerLoaded', function(source)
	local identifier = GetPlayerIdentifier(source)
	for k,v in pairs(reqs) do
		if v.owner.identifier == identifier then
			v.owner.id = source
		end
	end
end)

RegisterServerEvent("hekson_mecano:addreq")
AddEventHandler("hekson_mecano:addreq", function(reason)
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer then
		local identifier = GetPlayerIdentifier(source)
		if doesHaveReq(identifier) then
			TriggerClientEvent("pNotify:SendNotification", source, {text = "Shoma Az Qabl Darkhast Darid Lotfan Shakiba Bashid!", type = "error", timeout = 4000, layout = "centerRight"})
			return
		end
		local name = string.gsub(xPlayer.name, "_", " ")
		reqs[tostring(rcount)] = {
			owner = {
			identifier = identifier,
			name = name,
			coord = GetEntityCoords(GetPlayerPed(source))
		},
		respond = {
			name = "none",
			identifier = "none"
		},
			reason = reason,
			status = "open",
			time = os.time()
		}
		local xPlayers = ESX.GetPlayers()
		for i=1, #xPlayers do
			local xPlayer = ESX.GetPlayerFromId(xPlayers[i])
			if xPlayer.job.name == 'mecano' then
				TriggerClientEvent("pNotify:SendNotification", xPlayer.source, {text = "DarKhast Jadid mecano Sabt Shod!", type = "success", timeout = 4000, layout = "centerRight"})
			end
		end
		rcount = rcount + 1
		TriggerClientEvent("pNotify:SendNotification", source, {text = "Darkhast Shoma Baraye mecano Ersal Shod!", type = "success", timeout = 4000, layout = "centerRight"})
	end
end)

RegisterServerEvent("hekson_mecano:creqs")
AddEventHandler("hekson_mecano:creqs", function(id)
	local reqid = id
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.job.name == "mecano" then
		if reqs[reqid] then
			local req = reqs[reqid]
			TriggerClientEvent("pNotify:SendNotification", source, {text = "Shoma Reqs Ra Bastid!", type = "success", timeout = 4000, layout = "centerRight"})
			xPlayer = ESX.GetPlayerFromIdentifier(req.owner.identifier)
			if xPlayer then
				TriggerClientEvent("pNotify:SendNotification", xPlayer.source, {text = "Reqs Shoma Baste Shod!", type = "success", timeout = 4000, layout = "centerRight"})
				TriggerClientEvent("hekson_mecano:delblip", xPlayer.source)
			end
			reqs[reqid] = nil
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " Req Mored Nazar Vojod Nadarad!")
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma Dastresi Kafi Baraye Estefade Az In Dastor Ra Nadarid")
	end
end)

RegisterServerEvent("hekson_mecano:areqs")
AddEventHandler("hekson_mecano:areqs", function(id)
	local reqid = id
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.job.name == "mecano" then
		local identifier = GetPlayerIdentifier(source)
		local coord = GetEntityCoords(GetPlayerPed(source))
		if not canRespond(identifier) then
			TriggerClientEvent("pNotify:SendNotification", source, {text = "Shoma Reqs Accept Shode Darid!", type = "error", timeout = 4000, layout = "centerRight"})
			return
		end
		if reqs[reqid] then
			if reqs[reqid].status == "open" then
				local req = reqs[reqid]
				local name = string.gsub(xPlayer.name, "_", " ")
				req.status = "pending"
				req.respond.name = name
				req.respond.identifier = identifier
				TriggerClientEvent("pNotify:SendNotification", source, {text = "Shoma req " .. req.owner.name .. " Ra Ghabol Kardid!", type = "success", timeout = 4000, layout = "centerRight"})
				TriggerClientEvent("hekson_mecano:acceptreq", source, req.owner.coord)
				xPlayer = ESX.GetPlayerFromIdentifier(req.owner.identifier)
				if xPlayer then
					TriggerClientEvent("pNotify:SendNotification", xPlayer.source, {text = "Darkhast mecano Shoma Ghabool Shod", type = "success", timeout = 4000, layout = "centerRight"})
					TriggerClientEvent("hekson_mecano:addblip", xPlayer.source, source, coord)
				end
			else
				TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " In Reqs Ghablan Tavasot Kasi Javab Dade Shode Ast!")
			end
		else
			TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " Reqs Mored Nazar Vojod Nadarad!")
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma Dastresi Kafi Baraye Estefade Az In Dastor Ra Nadarid")
	end
end)

ESX.RegisterServerCallback('hekson_mecano:getReqs', function(source, cb)
	local treqs = {}
	local xPlayer = ESX.GetPlayerFromId(source)
	if xPlayer.job.name == "mecano" then
		local status
		local accept
		if TableLength(reqs) > 0 then
			for k,v in pairs(reqs) do
				if v.status == "open" then
					status = "❌"
					accept = "open"
				else
					status = "✔️"
					accept = "Accepted"
				end
				table.insert(treqs, {
					name		= v.owner.name,
					phone		= getNumberPhone(v.owner.identifier),
					coord		= v.owner.coord,
					reqid	    = k,
					reason		= v.reason,
					status		= status,
					id		    = v.owner.id,
					accept		= accept,
				})
			end
			cb(treqs)
		else
			TriggerClientEvent("pNotify:SendNotification", source, {text = "DarKhasti Vojod nadarad!", type = "error", timeout = 4000, layout = "centerRight"})
		end
	else
		TriggerClientEvent('chatMessage', source, "[SYSTEM]", {255, 0, 0}, " ^0Shoma Dastresi Kafi Baraye Estefade Az In Dastor Ra Nadarid")
	end
end)

ESX.RegisterServerCallback('hekson_mecano:getcoord', function(source, cb, id)
	local coord = GetEntityCoords(GetPlayerPed(id))
	cb(coord)
end)

ESX.RegisterServerCallback('hekson_mecano:acceptername', function(source, cb, id)
	local reqid = id
	local req = reqs[reqid]
	local acceptername = req.respond.name
	cb(acceptername)
end)

ESX.RegisterServerCallback('hekson_mecano:icname', function(source, cb)
	local _source = source
	local xPlayer = ESX.GetPlayerFromId(_source)
	local name = string.gsub(xPlayer.name, "_", " ")
	cb(name)
end)

function canRespond(identifier)
	for k,v in pairs(reqs) do
		if v.respond.identifier == identifier then
			return false
		end
	end

	return true
end

function doesHaveReq(identifier)
	for k,v in pairs(reqs) do
		if v.owner.identifier == identifier then
			return true
		end
	end

	return false
end

function TableLength(table)
	local count = 0
	for _ in pairs(table) do
		count = count + 1
	end
	return count
end

function CheckReqs()
	if TableLength(reqs) > 0 then
		for k,v in pairs(reqs) do
			if os.time() - v.time >= 600 and v.respond.name == "none" then
				local xPlayer = ESX.GetPlayerFromIdentifier(reqs[k].owner.identifier)
				if xPlayer then
					TriggerClientEvent("pNotify:SendNotification", xPlayer, {text = "DarKhast mecano Shoma Bedalil Adam Pasokhgoyi Baste Shod!", type = "error", timeout = 4000, layout = "centerRight"})
				end
				reqs[k] = nil
			end
		end
	end
	SetTimeout(5000, CheckReqs)
end
CheckReqs()

function getNumberPhone(identifier)
    local result = MySQL.Sync.fetchAll("SELECT users.phone_number FROM users WHERE users.identifier = @identifier", {
        ['@identifier'] = identifier
    })
    if result[1] ~= nil then
        return result[1].phone_number
    end
    return nil
end