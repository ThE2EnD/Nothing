local visible = false

local function clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

local function getFuel(vehicle)
    local resource = Config.FuelResource
    if resource and resource ~= 'native' and GetResourceState(resource) == 'started' then
        local ok, value = pcall(function()
            return exports[resource]:GetFuel(vehicle)
        end)
        if ok and type(value) == 'number' then
            return clamp(value, 0.0, 100.0)
        end
    end
    return clamp(GetVehicleFuelLevel(vehicle), 0.0, 100.0)
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        local shouldShow = vehicle ~= 0 and not IsPauseMenuActive()

        if shouldShow then
            local speed = GetEntitySpeed(vehicle)
            local unit = Config.SpeedUnit == 'mph' and 'mph' or 'kmh'
            local gear = GetVehicleCurrentGear(vehicle)
            if GetEntitySpeedVector(vehicle, true).y < -0.5 then
                gear = 'R'
            elseif gear == 0 then
                gear = 'N'
            end

            SendNUIMessage({
                action = 'update',
                speed = math.floor(speed * (unit == 'mph' and 2.236936 or 3.6) + 0.5),
                unit = unit,
                gear = tostring(gear),
                rpm = clamp(GetVehicleCurrentRpm(vehicle) * 100.0, 0.0, 100.0),
                fuel = getFuel(vehicle),
                engine = clamp(GetVehicleEngineHealth(vehicle) / 10.0, 0.0, 100.0),
                body = clamp(GetVehicleBodyHealth(vehicle) / 10.0, 0.0, 100.0),
                engineRunning = GetIsVehicleEngineRunning(vehicle)
            })
            visible = true
        elseif visible then
            SendNUIMessage({action = 'hide'})
            visible = false
        end

        Wait(shouldShow and math.max(50, tonumber(Config.UpdateInterval) or 150) or 500)
    end
end)
