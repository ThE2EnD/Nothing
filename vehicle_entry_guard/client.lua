local checkEntry = VehicleEntryGuard.new(Config)

local function isControlled(vehicle)
    return not NetworkGetEntityIsNetworked(vehicle) or NetworkHasControlOfEntity(vehicle)
end

local function correctLaunch(vehicle, velocity)
    local vx, vy = velocity.x, velocity.y
    local horizontal = math.sqrt(vx * vx + vy * vy)
    local maximum = math.max(0.0, tonumber(Config.MaxHorizontalAfterFix) or 8.0)
    if horizontal > maximum and horizontal > 0 then
        local scale = maximum / horizontal
        vx, vy = vx * scale, vy * scale
    end
    SetEntityVelocity(vehicle, vx, vy, tonumber(Config.CorrectedVerticalSpeed) or 0.0)
    if Config.ResetAngularVelocity then SetEntityAngularVelocity(vehicle, 0.0, 0.0, 0.0) end
    if Config.Debug then print('[vehicle_entry_guard] Dampened a vehicle entry launch.') end
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local seated = GetVehiclePedIsIn(ped, false)
        local vehicle = seated ~= 0 and seated or GetVehiclePedIsTryingToEnter(ped)
        local valid = vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) and IsEntityAVehicle(vehicle)
        local eligible = valid and not Config.ExcludedClasses[GetVehicleClass(vehicle)]
        if eligible then
            local velocity = GetEntityVelocity(vehicle)
            local shouldCorrect = checkEntry({
                vehicle = vehicle, eligible = true, controlled = isControlled(vehicle), now = GetGameTimer(),
                speed = GetEntitySpeed(vehicle), vz = velocity.z
            })
            if shouldCorrect then correctLaunch(vehicle, velocity) end
        else
            checkEntry({vehicle = nil, eligible = false})
        end
        Wait(valid and math.max(25, Config.SampleIntervalMs) or 250)
    end
end)
