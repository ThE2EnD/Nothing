Config = {
    -- Arm only when an entering/just-seated player is in a nearly stationary vehicle.
    SampleIntervalMs = 100,
    WatchDurationMs = 5000,
    MaxEntrySpeed = 4.0,            -- metres per second (~14 km/h)
    MinUpwardSpeed = 15.0,          -- metres per second
    MinUpwardGain = 12.0,           -- gain from entry baseline, metres per second
    MinHorizontalSpeed = 12.0,     -- sideways/horizontal launch speed, metres per second
    MinHorizontalGain = 10.0,      -- abrupt horizontal velocity change between samples
    MinRotationSpeed = 4.0,        -- GTA rotation-velocity units (tune in staging)
    MinRotationGain = 3.0,         -- abrupt rotation-velocity increase between samples
    MaxSampleGapMs = 500,           -- ignore comparisons across long client stalls
    CorrectionCooldownMs = 300,    -- spacing between repeated corrections
    MaxCorrectionsPerEntry = 6,    -- bound repeated corrections to the entry window
    MaxHorizontalAfterFix = 0.0,   -- clamp only after detecting a violent impulse
    CorrectedVerticalSpeed = 0.0,
    ResetAngularVelocity = true,
    -- Continues monitoring while seated; high values reduce false positives.
    SustainedDegreesPerSecond = 300.0,
    SustainedRotationSpeed = 5.0,  -- native rotation-velocity units, tune in staging
    SpinConfirmMs = 200,
    SpinCooldownMs = 1000,
    StopLinearVelocityOnSpin = true, -- briefly stops motion after sustained extreme spin
    Debug = false,
    -- Bikes, bicycles, boats, aircraft and trains need different physics.
    ExcludedClasses = {[8]=true, [13]=true, [14]=true, [15]=true, [16]=true, [21]=true}
}
