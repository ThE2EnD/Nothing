-- Watches excessive spin while the local player is seated in a road vehicle.
VehicleSpinGuard = {}

function VehicleSpinGuard.new(config)
    local state
    local function angleDelta(a, b)
        return math.abs(((a - b + 180.0) % 360.0) - 180.0)
    end
    return function(sample)
        if not sample.vehicle or not sample.seated or not sample.eligible then state = nil; return false end
        if not state or state.vehicle ~= sample.vehicle then
            state = {vehicle=sample.vehicle, lastTime=sample.now, angles=sample.angles, lastFix=nil, dangerSince=nil}
        end
        local dt = sample.now - state.lastTime
        local degreesPerSecond = 0
        if dt > 0 and dt <= config.MaxSampleGapMs then
            local a, b = sample.angles, state.angles
            degreesPerSecond = math.max(angleDelta(a.x,b.x), angleDelta(a.y,b.y), angleDelta(a.z,b.z)) * 1000 / dt
        end
        state.lastTime, state.angles = sample.now, sample.angles
        local spinning = degreesPerSecond >= config.SustainedDegreesPerSecond
            or sample.spin >= config.SustainedRotationSpeed
        if not spinning then state.dangerSince = nil; return false end
        state.dangerSince = state.dangerSince or sample.now
        if sample.now - state.dangerSince < config.SpinConfirmMs then return false end
        if not sample.controlled then return false, 'no_control' end
        if state.lastFix and sample.now - state.lastFix < config.SpinCooldownMs then return false end
        state.lastFix = sample.now
        state.dangerSince = nil
        return true, 'sustained_rotation'
    end
end
