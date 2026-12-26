local handlers, now, pos, awards = {}, 0, {x=-622.19,y=-230.9,z=38.06}, 0
local cop={identifier='cop',job={name='police'}}
local player={identifier='robber',job={name='civilian'},addInventoryItem=function() end}
ESX={GetPlayerFromId=function(id) if id==1 then return player elseif id==2 then return cop end end,
 GetPlayers=function() return {1,2} end, RegisterServerCallback=function() end}
local sharedESX=ESX
function TriggerEvent(name,fn) if name=='esx:getSharedObject' then fn(sharedESX) end end
function AddEventHandler(name,fn) handlers[name]=fn end
function RegisterServerEvent() end
function TriggerClientEvent() end
function GetPlayerRoutingBucket() return 0 end
function GetPlayerPed() return 1 end
function DoesEntityExist() return true end
function GetEntityHealth() return 200 end
function GetEntityCoords() return pos end
function GetGameTimer() return now end
function GetResourceState() return 'started' end
function GetPlayerName() return 'player' end
function CancelEvent() end
function SetTimeout() end
function _U(x) return x end
Citizen={CreateThread=function() end,Wait=function() end}
exports={GangLevel={RecordRobbery=function(_,id,kind) assert(id==1 and kind=='vangelico'); awards=awards+1 end}}
Stores={jewelry={position={x=-622.19,y=-230.9,z=38.06},nameofstore='jewelry',lastrobbed=0}}
Config={SecBetwNextRob=2000,RequiredCopsRob=1,MaxWindows=20,MinJewels=1,MaxJewels=1}
assert(loadfile('robbery_xp_integration/esx_vangelicorobbery/server/esx_vangelico_robbery_sv.lua'))()
source=1
handlers['esx_vangelico_robbery:endrob']('jewelry'); assert(awards==0)
handlers['esx_vangelico_robbery:rob']('jewelry')
handlers['esx_vangelico_robbery:endrob']('jewelry'); assert(awards==0)
local cases={
 {-626.735,-238.545},{-625.697,-237.877},{-626.825,-235.347},{-625.77,-234.563},
 {-627.957,-233.918},{-626.971,-233.134},{-624.433,-231.161},{-623.045,-232.969},
 {-620.265,-234.502},{-619.225,-233.677},{-620.025,-233.354},{-617.487,-230.605},
 {-618.304,-229.481},{-619.741,-230.32},{-619.686,-227.753},{-620.481,-226.59},
 {-621.098,-228.495},{-623.855,-227.051},{-624.977,-227.884},{-624.056,-228.228}}
for i,v in ipairs(cases) do
 now=now+5000; pos={x=v[1],y=v[2],z=38.057}; handlers['esx_vangelico_robbery:gioielli'](i+1)
 if i==1 then now=now+5000; handlers['esx_vangelico_robbery:gioielli'](i+1) end
 if i==19 then handlers['esx_vangelico_robbery:endrob']('jewelry'); assert(awards==0,'duplicate case counted') end
end
handlers['esx_vangelico_robbery:endrob']('jewelry'); assert(awards==1)
handlers['esx_vangelico_robbery:endrob']('jewelry'); assert(awards==1,'duplicate completion')
print('vangelico mock tests passed')
