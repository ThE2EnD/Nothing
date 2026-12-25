-- From repository root: lua vehicle_entry_guard/tests/entry_guard_mock.lua
dofile('vehicle_entry_guard/config.lua')
dofile('vehicle_entry_guard/entry_guard.lua')
local guard = VehicleEntryGuard.new(Config)
local function sample(t, vehicle, speed, vz, controlled, eligible)
    return guard({now=t, vehicle=vehicle, speed=speed, vz=vz, controlled=controlled ~= false, eligible=eligible ~= false})
end
assert(not sample(0, 1, 0, 0))
assert(not sample(100, 1, 10, 4))
assert(sample(200, 1, 22, 18)) -- stationary entry followed by launch
assert(not sample(300, 1, 22, 20)) -- once per entry
assert(not sample(400, nil, 0, 0, true, false))
assert(not sample(500, 2, 15, 0)) -- moving entry never arms
assert(not sample(600, 2, 20, 18))
assert(not sample(700, nil, 0, 0, true, false))
assert(not sample(800, 3, 0, 0))
assert(not sample(900, 3, 20, 18, false)) -- no control: never change ownership
assert(sample(1000, 3, 20, 18, true)) -- correct only after control is already present
assert(not sample(1100, nil, 0, 0, true, false))
assert(not sample(1200, 4, 0, 0))
assert(not sample(7000, 4, 20, 20)) -- window expired
assert(not sample(7100, 4, 0, 0)) -- cannot rearm until exit
assert(not sample(7200, nil, 0, 0, true, false))
assert(not sample(7300, 5, 0, 0))
assert(not sample(7400, 5, 15, 14)) -- below launch speed
assert(not sample(7500, nil, 0, 0, true, false))
assert(not sample(7600, 6, 0, 0, true, false)) -- excluded vehicle
print('Vehicle entry guard tests passed')
