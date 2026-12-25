-- Pure state machine; native calls are confined to client.lua.
VehicleEntryGuard = {}

function VehicleEntryGuard.new(config)
    local active, closedVehicle = nil, nil
    return function(sample)
        local vehicle = sample.vehicle
        if not vehicle or vehicle == 0 or not sample.eligible then
            active, closedVehicle = nil, nil
            return false
        end
        if closedVehicle and closedVehicle ~= vehicle then closedVehicle = nil end
        if active and active.vehicle ~= vehicle then active = nil end
        if closedVehicle == vehicle then return false end
        local vx, vy, vz = sample.vx or 0, sample.vy or 0, sample.vz or 0
        local spin = sample.spin or 0
        if not active then
            if sample.speed > config.MaxEntrySpeed then
                closedVehicle = vehicle
                return false
            end
            active = {vehicle=vehicle, start=sample.now, prevTime=sample.now, vx=vx, vy=vy, vz=vz, initialVertical=vz,
                spin=spin, fixes=0, lastFix=nil, pending=nil}
            return false
        end
        local elapsed, deltaTime = sample.now - active.start, sample.now - active.prevTime
        if elapsed < 0 or elapsed > config.WatchDurationMs then
            active, closedVehicle = nil, vehicle
            return false
        end
        if deltaTime > 0 and deltaTime <= config.MaxSampleGapMs then
            local dx, dy = vx - active.vx, vy - active.vy
            local lateralChange = math.sqrt(dx * dx + dy * dy)
            local horizontalSpeed = math.sqrt(vx * vx + vy * vy)
            local vertical = vz >= config.MinUpwardSpeed and vz - active.initialVertical >= config.MinUpwardGain
            local sideways = horizontalSpeed >= config.MinHorizontalSpeed and lateralChange >= config.MinHorizontalGain
            local rotation = spin >= config.MinRotationSpeed and spin - active.spin >= config.MinRotationGain
            if vertical or sideways or rotation then
                active.pending = vertical and 'upward' or (sideways and 'sideways' or 'rotation')
            end
        end
        active.vx, active.vy, active.vz, active.spin, active.prevTime = vx, vy, vz, spin, sample.now
        -- Do not apply a stale correction if the vehicle has already settled.
        if active.pending and math.sqrt(vx * vx + vy * vy) < config.MinHorizontalSpeed
            and vz < config.MinUpwardSpeed and spin < config.MinRotationSpeed then
            active.pending = nil
        end
        if active.pending and not sample.controlled then return false, 'no_control' end
        if active.pending and sample.controlled
            and (not active.lastFix or sample.now - active.lastFix >= config.CorrectionCooldownMs) then
            local reason = active.pending
            active.fixes = active.fixes + 1
            active.lastFix, active.pending = sample.now, nil
            if active.fixes >= config.MaxCorrectionsPerEntry then active, closedVehicle = nil, vehicle end
            return true, reason
        end
        return false
    end
end
