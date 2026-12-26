-- From repository root: lua vehicle_entry_guard/tests/client_mock.lua
local worker, now, velocity, rotation, controlled, corrected, angular = nil, 0, {x=0,y=0,z=0}, {x=0,y=0,z=0}, true, {}, 0
Citizen={InvokeNative=function(hash, entity, x, y, z) angular=angular+1 end}
function CreateThread(fn) worker=coroutine.create(fn) end
function Wait(ms) coroutine.yield() end
function PlayerPedId() return 1 end
function GetVehiclePedIsIn() return 10 end
function GetVehiclePedIsTryingToEnter() return 0 end
function DoesEntityExist() return true end
function IsEntityAVehicle() return true end
function GetVehicleClass() return 0 end
function NetworkGetEntityIsNetworked() return true end
function NetworkHasControlOfEntity() return controlled end
function GetEntityVelocity() return velocity end
function GetEntityRotationVelocity() return rotation end
function GetEntityRotation() return {x=0,y=0,z=0} end
function GetEntitySpeed() return math.sqrt(velocity.x^2+velocity.y^2+velocity.z^2) end
function GetGameTimer() return now end
function SetEntityVelocity(entity,x,y,z) corrected[#corrected+1]={entity,x,y,z} end
dofile('vehicle_entry_guard/config.lua')
dofile('vehicle_entry_guard/entry_guard.lua')
dofile('vehicle_entry_guard/spin_guard.lua')
dofile('vehicle_entry_guard/client.lua')
local function step() local ok,err=coroutine.resume(worker); assert(ok,err) end
step() -- stationary entry
now=100; velocity={x=18,y=-6,z=0}; controlled=false; step(); assert(#corrected==0)
now=200; controlled=true; step(); assert(#corrected==1 and angular==1)
assert(corrected[1][1]==10 and corrected[1][2]==0 and corrected[1][3]==0 and corrected[1][4]==0)
-- Persistent spin is corrected after the entry-only window has expired.
velocity={x=0,y=0,z=0}; rotation={x=0,y=0,z=6}; now=6000; step()
now=6100; step(); now=6200; step(); assert(#corrected==2 and angular==2)
print('Vehicle entry client mock tests passed')
