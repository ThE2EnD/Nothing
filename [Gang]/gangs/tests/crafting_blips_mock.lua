-- Run from repository root with Lua 5.4. Client FiveM APIs are mocked.
local handlers, pending, timeouts, live, nextId = {}, {}, {}, {}, 0
local pos = {x=1,y=2,z=3}
local info = {grade=6, access=2, location=pos,
    shared={location=pos}, sharedSmg={location=pos}, sharedRifle={location=pos}, sharedEquipment={location=pos}}
ESX = {TriggerServerCallback=function(name,cb) pending[#pending+1]=cb end}
Citizen = {CreateThread=function() end, SetTimeout=function(ms,cb) timeouts[#timeouts+1]=cb end}
function RegisterNetEvent() end
function AddEventHandler(name,cb) handlers[name]=cb end
function GetCurrentResourceName() return 'gangprop' end
function AddBlipForCoord() nextId=nextId+1; live[nextId]=true; return nextId end
function RemoveBlip(id) live[id]=nil end
function SetBlipSprite() end; function SetBlipDisplay() end; function SetBlipScale() end
function SetBlipColour() end; function SetBlipAsShortRange() end
function BeginTextCommandSetBlipName() end; function AddTextComponentString() end; function EndTextCommandSetBlipName() end
local function count() local n=0; for _ in pairs(live) do n=n+1 end; return n end
dofile('[Gang]/gangprop/client/crafting.lua')
handlers['esx:playerLoaded'](); table.remove(timeouts,1)(); table.remove(pending,1)(info); assert(count()==5)
handlers['gangs:craftUpdated'](); table.remove(pending,1)(info); assert(count()==5) -- no duplicates
handlers['gangs:craftUpdated'](); local stale=table.remove(pending,1)
handlers['esx:setGang'](); assert(count()==0); stale(info); assert(count()==0) -- ignore stale callback
table.remove(timeouts,1)(); table.remove(pending,1)(nil); assert(count()==0)
handlers['gangs:craftUpdated'](); info.grade=0; table.remove(pending,1)(info); assert(count()==4) -- no per-gang permission
handlers['onResourceStop']('gangprop'); assert(count()==0)
print('Crafting blip mock tests passed')
