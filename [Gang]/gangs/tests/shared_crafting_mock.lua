-- Run from the repository root with Lua 5.4.
local callbacks, events, timers, responses = {}, {}, {}, {}
local stock = {iron=100, wood=100, copper=100}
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
print('Shared gang crafting mock tests passed')
