local isLoaded = false
local gpsEnabled = false
local isHidden = false
local isInsideNCZ = false
local lastMessage = nil
local directions = {'N', 'NW', 'W', 'SW', 'S', 'SE', 'E', 'NE'}

local function directionForHeading(heading)
    return directions[math.floor(((heading % 360) + 22.5) / 45) % 8 + 1]
end

local function setGpsStatus(enabled)
    gpsEnabled = enabled == true
    DisplayRadar(gpsEnabled)
    lastMessage = nil
end

-- Kept for resources that use the original global helper.
function changeGpsStatus(status)
    setGpsStatus(status)
end

function Hide(status)
    isHidden = status == true
    lastMessage = nil
end

RegisterNetEvent('streetlabel:changeLoadStatus')
AddEventHandler('streetlabel:changeLoadStatus', function(status)
    if type(status) == 'boolean' then
        isLoaded = status
        lastMessage = nil
    end
end)

AddEventHandler('loading:Loaded', function()
    isLoaded = true
    lastMessage = nil
end)

-- Standard FiveM/ESX spawn flows work even without a custom loading resource.
AddEventHandler('playerSpawned', function()
    isLoaded = true
    lastMessage = nil
    if Config.RequirePhone then
        TriggerServerEvent('Cx_streetlabel:spawned')
    else
        setGpsStatus(true)
    end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function()
    isLoaded = true
    lastMessage = nil
    if Config.RequirePhone then TriggerServerEvent('Cx_streetlabel:spawned') end
end)

-- Initialize after a resource restart, when playerSpawned may not fire again.
CreateThread(function()
    while not NetworkIsSessionStarted() or not NetworkIsPlayerActive(PlayerId()) do
        Wait(500)
    end
    if not isLoaded then
        isLoaded = true
        lastMessage = nil
        if Config.RequirePhone then TriggerServerEvent('Cx_streetlabel:spawned') end
    end
end)

RegisterNetEvent('Cx_streetlabel:addGPS')
AddEventHandler('Cx_streetlabel:addGPS', function() setGpsStatus(true) end)
RegisterNetEvent('Cx_streetlabel:removeGPS')
AddEventHandler('Cx_streetlabel:removeGPS', function() setGpsStatus(false) end)
AddEventHandler('Cx_streetlabel:inNCZ', function(state)
    isInsideNCZ = state == true
    lastMessage = nil
end)

CreateThread(function()
    local lastPosition = nil
    if not Config.RequirePhone then setGpsStatus(true) end
    while true do
        local left = tonumber(Config.LeftPercent) or 17.0
        local bottom = tonumber(Config.BottomPercent) or 4.0
        if Config.AnchorToMinimap ~= false then
            local aspect = GetAspectRatio(false)
            if not aspect or aspect <= 0 then aspect = 16.0 / 9.0 end
            local safeMargin = (1.0 - GetSafeZoneSize()) * 50.0
            local mapWidth = (tonumber(Config.MinimapWidthPercent) or 15.0) * (16.0 / 9.0) / aspect
            left = safeMargin + mapWidth + (tonumber(Config.GapPercent) or 0.7)
            bottom = safeMargin + bottom
        end
        local position = string.format('%.3f:%.3f', left, bottom)
        if position ~= lastPosition then
            SendNUIMessage({type = 'configure', left = left, bottom = bottom})
            lastPosition = position
        end
        local active = isLoaded and not IsPauseMenuActive() and not isHidden
        local message = {type = 'streetLabel:MSG', active = active}
        if active then
            message.time = GetPlayerServerId(PlayerId())
            message.gps = gpsEnabled
            message.ncz = gpsEnabled and isInsideNCZ
            if gpsEnabled then
                local ped = PlayerPedId()
                local coords = GetEntityCoords(ped)
                local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
                local street = streetHash and GetStreetNameFromHashKey(streetHash) or ''
                local crossing = crossingHash and GetStreetNameFromHashKey(crossingHash) or ''
                local zoneName = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
                if zoneName == 'NULL' then zoneName = '' end
                message.direction = directionForHeading(GetEntityHeading(ped))
                message.zone = street ~= '' and street or 'Unknown street'
                message.street = crossing ~= '' and (zoneName ~= '' and crossing .. ', ' .. zoneName or crossing) or zoneName
            end
        end
        -- Only update the NUI when content or visibility changes.
        local serialized = json.encode(message)
        if serialized ~= lastMessage then
            SendNUIMessage(message)
            lastMessage = serialized
        end
        Wait(math.max(100, tonumber(Config.UpdateInterval) or 500))
    end
end)
