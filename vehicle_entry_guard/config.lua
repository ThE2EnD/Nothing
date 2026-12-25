Config = {
    -- Arm only when an entering/just-seated player is in a nearly stationary vehicle.
    SampleIntervalMs = 100,
    WatchDurationMs = 5000,
    MaxEntrySpeed = 4.0,            -- metres per second (~14 km/h)
    MinUpwardSpeed = 15.0,          -- metres per second
    MinUpwardGain = 12.0,           -- gain from the entry baseline, metres per second
    MaxHorizontalAfterFix = 8.0,   -- clamp only after detecting an entry launch
    CorrectedVerticalSpeed = 0.0,
    ResetAngularVelocity = true,
    Debug = false,
    -- Bikes, bicycles, boats, aircraft and trains need different physics.
    ExcludedClasses = {[8]=true, [13]=true, [14]=true, [15]=true, [16]=true, [21]=true}
}
