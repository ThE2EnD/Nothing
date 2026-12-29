-- Simulates match start, forged restore, normal exit, and disconnect.
local events, callbacks, emitted, dropped = {}, {}, {}, {}
ESX, Users = {}, {}
local function player(id)
    local p={source=id,identifier='license:'..id,name='P'..id,permission_level=id==1 and 20 or 0,
        loadout={{name=id==1 and 'WEAPON_PISTOL' or 'WEAPON_CARBINERIFLE',ammo=id*10,components={'clip_default'}}}}
    p.set=function(key,value) p[key]=value end
    Users[id]=p
    return p
end
player(1);player(2)
ESX.GetPlayerFromId=function(id) return Users[id] end
ESX.RegisterServerCallback=function(name,fn) callbacks[name]=fn end
function AddEventHandler(name,fn) events[name]=fn end
function RegisterServerEvent() end
function TriggerEvent(name,cb) if name=='esx:getSharedObject' then cb(ESX) end end
function TriggerClientEvent(name,target,...)
    emitted[#emitted+1]={name=name,target=target,args={...}}
end
function exports() end
function GetPlayerName(id) return 'P'..id end
function SetPlayerRoutingBucket() end
function SetTimeout() end
function Wait() end
function DropPlayer(id) dropped[id]=true end
function GetCurrentResourceName() return 'esx_paintball' end
MapData={bank={}}; AuthorizedMaps={'bank'}
assert(loadfile('esx_paintball/integration/paintball_loadout_guard.lua'))()
assert(loadfile('esx_paintball/server.lua'))()
local function count(name,target)
    local n=0; for _,e in ipairs(emitted) do if e.name==name and (not target or e.target==target) then n=n+1 end end; return n
end
local id=CreateLobby({source=1,identifier='license:1',name='P1'}, {roundNum=1,lobbyName='Test',Password='',mapName='bank',weaponModel='pistol'})
JoinLobby(id,1); JoinLobby(id,2); SwitchTeam(id,0,1,1); SwitchTeam(id,0,2,2)
ToggleReadyPlayer(id,1,true,1); ToggleReadyPlayer(id,2,true,2)
local begin=ESX.BeginPaintballLoadout
ESX.BeginPaintballLoadout=nil
StartMatch(id,1)
assert(count('esx_paintball:StartMatch')==0, 'match started without guard')
ESX.BeginPaintballLoadout=begin
local calls=0
ESX.BeginPaintballLoadout=function(src)
    calls=calls+1
    if calls==2 then return nil end
    return begin(src)
end
StartMatch(id,1)
assert(not ESX.IsPaintballLoadoutProtected(1) and not ESX.IsPaintballLoadoutProtected(2), 'partial setup was not rolled back')
ESX.BeginPaintballLoadout=begin
StartMatch(id,1)
assert(ESX.IsPaintballLoadoutProtected(1) and ESX.IsPaintballLoadoutProtected(2))
assert(count('esx_paintball:StartMatch')==2)
source=1; events['esx_paintball:StartRound'](id)
assert(count('esx:addPBWeapon',1)==1)
events['esx_paintball:RestoreLoadout'](); events['esx_paintball:RestoreComplete']()
assert(ESX.IsPaintballLoadoutProtected(1) and count('esx_paintball:RLO',1)==0, 'early restore accepted')
-- Disconnect on the same weapon model: restored original stays intact.
source=2; ESX.FinishPaintballLoadoutOnDrop(2); events['playerDropped']()
assert(Users[2].loadout[1].name=='WEAPON_CARBINERIFLE' and Users[2].loadout[1].ammo==20)
assert(count('esx_paintball:QuitPaintBall',1)==1, 'opponent not exited')
source=1; events['esx_paintball:RestoreLoadout']()
assert(count('esx_paintball:RLO',1)==1 and ESX.IsPaintballLoadoutProtected(1))
events['esx_paintball:RestoreComplete']()
assert(not ESX.IsPaintballLoadoutProtected(1) and Users[1].loadout[1].ammo==10)
events['esx_paintball:RestoreComplete']()
assert(Users[1].loadout[1].ammo==10)
print('paintball server lifecycle tests passed')
