-- Run from the repository root with Lua 5.4.
local callbacks, events, timers, responses = {}, {}, {}, {}
local stock = {iron=100, wood=100, copper=100, net_cracker=0, c4_bank=0, blowtorch=0, lockpick=0}
local weapons, coords, activeGang = {}, {x=1510.1792,y=6326.0991,z=24.6071}, true
local player = {identifier='id', gang={name='mygang',grade=0}}
player.getInventoryItem = function(name) return stock[name] and {count=stock[name],limit=1000} end
player.removeInventoryItem = function(name,count) stock[name]=stock[name]-count end
player.addInventoryItem = function(name,count) stock[name]=stock[name]+count end
player.hasWeapon = function(name) return weapons[name] end
player.addWeapon = function(name) weapons[name]=true end
ESX = {RegisterServerCallback=function(n,f) callbacks[n]=f end, GetPlayerFromId=function() return player end}
MySQL = {Async={fetchAll=function(q,p,cb) cb(activeGang and {{craft='point',craft_access=6}} or {}) end}}
json = {decode=function() return {x=0,y=0,z=0} end}
function AddEventHandler(name, callback) events[name]=callback end
function GetPlayerPed() return 1 end
function DoesEntityExist() return true end
function GetEntityCoords() return coords end
function SetTimeout(ms,callback) timers[#timers+1]=callback end
function TriggerClientEvent() end
local function cb(result) responses[#responses+1]=result end
local function timer() local fn=table.remove(timers,1); assert(fn); fn() end
dofile('[Gang]/gangs/config.lua')
-- The crafting block is isolated to avoid running the rest of the resource.
local f = assert(io.open('[Gang]/gangs/server/main.lua', 'r'))
local code = f:read('*a'):gsub('\r\n', '\n'); f:close()
local start = assert(code:find('-- Gang crafting\ndo\n', 1, true))
assert(load(code:sub(start), 'crafting'))()
callbacks['gangs:getCraftingInfo'](1,cb)
assert(responses[#responses].shared.location.x==1510.1792 and #responses[#responses].shared.recipes==3)
callbacks['gangs:craftItem'](1,cb,'snspistol','shared'); assert(#timers==1 and stock.iron==100)
callbacks['gangs:craftItem'](1,cb,'pistol','shared'); assert(not responses[#responses].ok) -- concurrent
 timer(); assert(weapons.WEAPON_SNSPISTOL and stock.iron==92 and stock.wood==96 and responses[#responses].ok)
callbacks['gangs:craftItem'](1,cb,'snspistol','shared'); assert(not responses[#responses].ok and #timers==0) -- duplicate
callbacks['gangs:craftItem'](1,cb,'clip','shared'); assert(not responses[#responses].ok) -- wrong recipe
callbacks['gangs:craftItem'](1,cb,'pistol','forged'); assert(not responses[#responses].ok)
callbacks['gangs:craftItem'](1,cb,'pistol','gang'); assert(not responses[#responses].ok) -- rank/location enforced
callbacks['gangs:craftItem'](1,cb,'pistol','shared'); coords.x=0; timer(); assert(not responses[#responses].ok and not weapons.WEAPON_PISTOL)
coords.x=1510.1792; activeGang=false; callbacks['gangs:craftItem'](1,cb,'pistol','shared'); assert(not responses[#responses].ok and #timers==0)
activeGang=true; player.gang.name='nogang'; callbacks['gangs:craftItem'](1,cb,'pistol','shared'); assert(not responses[#responses].ok)
player.gang.name='mygang'; stock.iron=0; callbacks['gangs:craftItem'](1,cb,'pistol','shared'); assert(not responses[#responses].ok)
stock.iron=92; callbacks['gangs:craftItem'](1,cb,'pistol','shared'); player.gang.name='other'; timer(); assert(not responses[#responses].ok and not weapons.WEAPON_PISTOL and stock.iron==92)
player.gang.name='mygang'; callbacks['gangs:craftItem'](1,cb,'pistol','shared'); activeGang=false; timer(); assert(not responses[#responses].ok and not weapons.WEAPON_PISTOL and stock.iron==92)
-- The SMG station is separate and accepts all ranks of active gangs.
activeGang=true; stock.iron=92; stock.wood=96
callbacks['gangs:getCraftingInfo'](1,cb)
assert(responses[#responses].sharedSmg.location.x==1522.6163 and #responses[#responses].sharedSmg.recipes==1)
callbacks['gangs:craftItem'](1,cb,'smg','shared_smg'); assert(not responses[#responses].ok and #timers==0) -- wrong location
coords={x=1522.6163,y=6329.2085,z=24.6069}
callbacks['gangs:craftItem'](1,cb,'pistol','shared_smg'); assert(not responses[#responses].ok)
callbacks['gangs:craftItem'](1,cb,'smg','shared'); assert(not responses[#responses].ok)
callbacks['gangs:craftItem'](1,cb,'smg','shared_smg'); assert(#timers==1)
timer(); assert(responses[#responses].ok and weapons.WEAPON_SMG and stock.iron==67 and stock.wood==84)
callbacks['gangs:craftItem'](1,cb,'smg','shared_smg'); assert(not responses[#responses].ok and #timers==0)
weapons.WEAPON_SMG=nil; callbacks['gangs:craftItem'](1,cb,'smg','shared_smg'); coords.x=0; timer(); assert(not responses[#responses].ok and stock.iron==67)
coords.x=1522.6163; activeGang=false; callbacks['gangs:craftItem'](1,cb,'smg','shared_smg'); assert(not responses[#responses].ok and #timers==0)
-- Rifle station: exact allowlist and independent location.
activeGang=true; stock.iron=100; stock.wood=100
callbacks['gangs:getCraftingInfo'](1,cb)
assert(responses[#responses].sharedRifle.location.x==1538.9205 and #responses[#responses].sharedRifle.recipes==4)
callbacks['gangs:craftItem'](1,cb,'assaultrifle','shared_rifle'); assert(not responses[#responses].ok and #timers==0)
coords={x=1538.9205,y=6322.0615,z=24.8370}
callbacks['gangs:craftItem'](1,cb,'smg','shared_rifle'); assert(not responses[#responses].ok)
callbacks['gangs:craftItem'](1,cb,'assaultrifle','shared_smg'); assert(not responses[#responses].ok)
for _, r in ipairs({{'advancedrifle','WEAPON_ADVANCEDRIFLE',50,25}, {'carbinerifle','WEAPON_CARBINERIFLE',45,22}, {'bullpuprifle','WEAPON_BULLPUPRIFLE',45,20}, {'assaultrifle','WEAPON_ASSAULTRIFLE',40,20}}) do
    stock.iron,stock.wood=100,100
    callbacks['gangs:craftItem'](1,cb,r[1],'shared_rifle'); assert(#timers==1); timer()
    assert(responses[#responses].ok and weapons[r[2]] and stock.iron==100-r[3] and stock.wood==100-r[4])
    callbacks['gangs:craftItem'](1,cb,r[1],'shared_rifle'); assert(not responses[#responses].ok and #timers==0)
end
weapons.WEAPON_ASSAULTRIFLE=nil; stock.iron,stock.wood=100,100
callbacks['gangs:craftItem'](1,cb,'assaultrifle','shared_rifle'); coords.x=0; timer(); assert(not responses[#responses].ok and stock.iron==100)
coords.x=1538.9205; activeGang=false; callbacks['gangs:craftItem'](1,cb,'assaultrifle','shared_rifle'); assert(not responses[#responses].ok and #timers==0)
-- Equipment station can craft only its configured inventory items.
activeGang=true; stock.iron=100; stock.wood=100; stock.copper=100
callbacks['gangs:getCraftingInfo'](1,cb)
assert(responses[#responses].sharedEquipment.location.x==1504.4960 and #responses[#responses].sharedEquipment.recipes==4)
callbacks['gangs:craftItem'](1,cb,'lockpick','shared_equipment'); assert(not responses[#responses].ok and #timers==0)
coords={x=1504.4960,y=6324.8018,z=24.3793}
callbacks['gangs:craftItem'](1,cb,'smg','shared_equipment'); assert(not responses[#responses].ok)
callbacks['gangs:craftItem'](1,cb,'lockpick','shared_smg'); assert(not responses[#responses].ok)
for _, item in ipairs({'net_cracker','c4_bank','blowtorch','lockpick'}) do
    stock.iron,stock.wood,stock.copper=100,100,100
    callbacks['gangs:craftItem'](1,cb,item,'shared_equipment'); assert(#timers==1); timer()
    assert(responses[#responses].ok and stock[item]==1)
end
stock.iron=0; callbacks['gangs:craftItem'](1,cb,'lockpick','shared_equipment'); assert(not responses[#responses].ok and #timers==0)
stock.iron=100; stock.lockpick=1000; callbacks['gangs:craftItem'](1,cb,'lockpick','shared_equipment'); assert(not responses[#responses].ok and #timers==0) -- full
stock.lockpick=1; callbacks['gangs:craftItem'](1,cb,'lockpick','shared_equipment'); coords.x=0; timer(); assert(not responses[#responses].ok and stock.lockpick==1)
coords.x=1504.4960; activeGang=false; callbacks['gangs:craftItem'](1,cb,'lockpick','shared_equipment'); assert(not responses[#responses].ok)
print('Shared gang crafting mock tests passed')
