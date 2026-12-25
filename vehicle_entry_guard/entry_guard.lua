-- Pure state machine. No native calls; client.lua applies the optional correction.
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
        if not active then
            if sample.speed > config.MaxEntrySpeed then
                -- Do not start watching later if this entry began in a moving car.
                closedVehicle = vehicle
                return false
            end
            active = {vehicle = vehicle, start = sample.now, initialVertical = sample.vz}
            return false
        end
        local elapsed = sample.now - active.start
        if elapsed < 0 or elapsed > config.WatchDurationMs then
            active, closedVehicle = nil, vehicle
            return false
        end
        if sample.vz >= config.MinUpwardSpeed and sample.vz - active.initialVertical >= config.MinUpwardGain then
            -- Never steal network control from the vehicle's current owner.
            if not sample.controlled then return false end
            active, closedVehicle = nil, vehicle
            return true
        end
        return false
    end
end
