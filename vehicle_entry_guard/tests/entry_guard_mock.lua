-- From repository root: lua vehicle_entry_guard/tests/entry_guard_mock.lua
dofile('vehicle_entry_guard/config.lua')
dofile('vehicle_entry_guard/entry_guard.lua')
local guard = VehicleEntryGuard.new(Config)
local function sample(t, vehicle, speed, vx, vy, vz, spin, controlled, eligible)
    return guard({now=t, vehicle=vehicle, speed=speed, vx=vx or 0, vy=vy or 0, vz=vz or 0,
        spin=spin or 0, controlled=controlled ~= false, eligible=eligible ~= false})
end
local function leave(t) assert(not sample(t,nil,0,0,0,0,0,true,false)) end
assert(not sample(0,1,0))
local ok, reason = sample(100,1,22,0,0,18); assert(ok and reason=='upward')
assert(not sample(200,1,0))
ok,reason=sample(500,1,20,18); assert(ok and reason=='sideways') -- repeated instability
leave(600)
assert(not sample(700,2,15)) -- moving entry never arms
assert(not sample(800,2,20,20))
leave(900)
assert(not sample(1000,3,0))
assert(not sample(1100,3,20,18,0,0,0,false)) -- no network control
ok,reason=sample(1200,3,20,18); assert(ok and reason=='sideways')
leave(1300)
assert(not sample(1400,4,0))
ok,reason=sample(1500,4,0,0,0,0,5); assert(ok and reason=='rotation')
leave(1600)
assert(not sample(1700,5,0))
assert(not sample(2400,5,20,20)) -- sample gap too long
assert(not sample(7100,5,0)) -- window expired, cannot rearm until exit
leave(7200)
assert(not sample(7300,6,0))
for n=1,10 do assert(not sample(7300+n*100,6,n*2,n*2)) end -- ordinary gradual acceleration
leave(8500)
assert(not sample(8600,7,0,0,0,0,0,true,false)) -- excluded vehicle
print('Vehicle entry guard tests passed')
