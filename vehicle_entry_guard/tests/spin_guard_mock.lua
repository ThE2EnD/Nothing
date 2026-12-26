-- From repository root: lua vehicle_entry_guard/tests/spin_guard_mock.lua
dofile('vehicle_entry_guard/config.lua')
dofile('vehicle_entry_guard/spin_guard.lua')
local check = VehicleSpinGuard.new(Config)
local function s(t, vehicle, heading, spin, control, seated)
    return check({now=t, vehicle=vehicle, seated=seated~=false, eligible=true, controlled=control~=false,
        angles={x=0,y=0,z=heading}, spin=spin or 0})
end
assert(not s(0,1,0))
assert(not s(100,1,10)); assert(not s(200,1,20)); assert(not s(300,1,30)) -- normal steering
assert(not s(400,1,70)); assert(not s(500,1,110)); local ok,reason=s(600,1,150); assert(ok and reason=='sustained_rotation')
assert(not s(700,1,190)); assert(not s(800,1,230)); assert(not s(900,1,270)) -- correction cooldown
assert(not s(1000,nil,0,0,true,false))
assert(not s(1100,2,359)); assert(not s(1200,2,1)) -- heading wrap is only two degrees
assert(not s(1300,nil,0,0,true,false))
assert(not s(1400,3,0,6,false)); assert(not s(1500,3,0,6,false)); ok,reason=s(1600,3,0,6,false); assert(not ok and reason=='no_control')
ok,reason=s(1700,3,0,6,true); assert(ok and reason=='sustained_rotation')
assert(not s(1800,nil,0,0,true,false))
assert(not s(1900,4,0)); assert(not s(2600,4,120)) -- long sampling gap ignored
assert(not s(2700,4,120))
print('Vehicle sustained spin guard tests passed')
