local checkEntry = VehicleEntryGuard.new(Config)
local checkSpin = VehicleSpinGuard.new(Config)
local lastControlWarning = nil

local function isControlled(vehicle)
    return not NetworkGetEntityIsNetworked(vehicle) or NetworkHasControlOfEntity(vehicle)
end

local function correctLaunch(vehicle, velocity, reason)
    local vx, vy = velocity.x, velocity.y
    local horizontal = math.sqrt(vx * vx + vy * vy)
    local maximum = math.max(0.0, tonumber(Config.MaxHorizontalAfterFix) or 8.0)
    if horizontal > maximum and horizontal > 0 then
        local scale = maximum / horizontal
        vx, vy = vx * scale, vy * scale
    end
    if reason ~= 'sustained_rotation' or Config.StopLinearVelocityOnSpin then
        SetEntityVelocity(vehicle, vx, vy, tonumber(Config.CorrectedVerticalSpeed) or 0.0)
    end
    if Config.ResetAngularVelocity then
        -- _SET_ENTITY_ANGULAR_VELOCITY; not available in older game builds.
        local ok = pcall(Citizen.InvokeNative, 0x8339643499D1222E, vehicle, 0.0, 0.0, 0.0)
        if not ok and Config.Debug then print('[vehicle_entry_guard] Angular-velocity native unavailable.') end
    end
    if Config.Debug then print(('[vehicle_entry_guard] Dampened %s.'):format(reason or 'unknown')) end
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
            local rotation = GetEntityRotationVelocity(vehicle)
            local spin = math.sqrt(rotation.x * rotation.x + rotation.y * rotation.y + rotation.z * rotation.z)
            local shouldCorrect, reason = checkEntry({
                vehicle = vehicle, eligible = true, controlled = isControlled(vehicle), now = GetGameTimer(),
                speed = GetEntitySpeed(vehicle), vx = velocity.x, vy = velocity.y, vz = velocity.z, spin = spin
            })
            if not shouldCorrect then
                local spinCorrection, spinReason = checkSpin({
                    vehicle = vehicle, seated = seated ~= 0, eligible = true, controlled = isControlled(vehicle),
                    now = GetGameTimer(), angles = GetEntityRotation(vehicle, 2), spin = spin
                })
                if spinCorrection or spinReason == 'no_control' then shouldCorrect, reason = spinCorrection, spinReason end
            end
            if shouldCorrect then
                correctLaunch(vehicle, velocity, reason)
            elseif Config.Debug and reason == 'no_control' then
                local now = GetGameTimer()
                if not lastControlWarning or now - lastControlWarning > 2000 then
                    print('[vehicle_entry_guard] Suspected excessive movement, but another client owns this vehicle.')
                    lastControlWarning = now
                end
            end
        else
            checkEntry({vehicle = nil, eligible = false})
            checkSpin({vehicle = nil, seated = false, eligible = false})
        end
        Wait(valid and math.max(25, Config.SampleIntervalMs) or 250)
    end
end)
