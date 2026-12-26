-- Run with Lua 5.4 from the repository root.
local now, handler, exported, thread = 1000, {}, {}, nil
os.time = function() return now end
Config = {Ranks={0,1000,2500}, RobberyReturnRadius=15,
    RobberyXP={shop={xp=50,seconds=900,resource='esx_shoprobbery'},bank={xp=400,seconds=1800,resource='esx_robberybank'},bime={xp=200,seconds=1500,resource='esx_robberybime'},vangelico={xp=150,seconds=1500,resource='esx_vangelicorobbery'}}}
function LimitXP(x) return math.max(0,math.min(2500,x)) end
function GetRank(x) if x>=2500 then return 3 elseif x>=1000 then return 2 else return 1 end end
local db={alpha={xp=0,rank=1,blip='base'}, beta={xp=0,rank=1,blip='base'}}
local players={[1]={identifier='a',gang={name='alpha'}},[2]={identifier='b',gang={name='beta'}}}
local coords={[1]={x=100,y=0,z=0},[2]={x=100,y=0,z=0}}
local conflict=false
ESX={GetPlayerFromId=function(id) return players[id] end,GetPlayers=function() return {1,2} end}
json={decode=function(s) if s=='base' then return {x=0,y=0,z=0} end error('bad json') end}
MySQL={Async={}}
function MySQL.Async.fetchAll(query,args,cb)
    local r=db[args['@gang']]
    if not r then cb({}) elseif query:find('SELECT blip',1,true) then cb({{blip=r.blip}}) else cb({{xp=r.xp,rank=r.rank}}) end
end
function MySQL.Async.execute(query,args,cb)
    local r=db[args['@gang']]
    if conflict then r.xp=100; conflict=false; cb(0); return end
    if r and r.xp==args['@oldxp'] and r.rank==args['@oldrank'] then r.xp=args['@xp']; r.rank=args['@rank']; cb(1) else cb(0) end
end
Citizen={CreateThread=function(f) thread=coroutine.create(f) end,Wait=function() coroutine.yield() end}
function exports(name,fn) exported[name]=fn end
function AddEventHandler(name,fn) handler[name]=fn end
function TriggerClientEvent(...) end
local levels={}
function TriggerEvent(name, rank, gang) if name=='GangXPSys:getNewLevel' then levels[#levels+1]={rank,gang} end end
function GetPlayerRoutingBucket(id) return 0 end
function GetPlayerPed(id) return players[id] and id or 0 end
function DoesEntityExist(id) return id~=0 end
function GetEntityHealth(id) return 200 end
function GetEntityCoords(id) return coords[id] end
local invoking='esx_shoprobbery'
function GetInvokingResource() return invoking end
local function tick(seconds) now=now+(seconds or 1); local ok,err=coroutine.resume(thread); assert(ok,err) end
assert(loadfile('[Gang]/GangLevel/server/robbery.lua'))()
tick(0)
assert(exported.RecordRobbery(1,'shop'))
tick(); assert(db.alpha.xp==0, 'XP awarded before return')
coords[1]={x=1,y=1,z=0}; tick(); assert(db.alpha.xp==50)
tick(); assert(db.alpha.xp==50, 'duplicate delivery')
coords[1]={x=100,y=0,z=0}; assert(exported.RecordRobbery(1,'shop')); tick(900)
coords[1]={x=0,y=0,z=0}; tick(); assert(db.alpha.xp==50,'expired delivery paid')
invoking='esx_robberybank'; coords[1]={x=100,y=0,z=0}; assert(exported.RecordRobbery(1,'bank'))
players[1].gang.name='beta'; coords[1]={x=0,y=0,z=0}; tick(); assert(db.alpha.xp==50 and db.beta.xp==0,'changed gang paid')
players[1].gang.name='alpha'; invoking='forged'; assert(not exported.RecordRobbery(1,'shop'))
invoking='esx_robberybank'; coords[1]={x=100,y=0,z=0}; assert(exported.RecordRobbery(1,'bank')); conflict=true
coords[1]={x=0,y=0,z=0}; tick(); assert(db.alpha.xp==500,'CAS conflict did not retry against current XP')
invoking='esx_robberybime'; assert(exported.RecordRobbery(1,'bime')); tick(); assert(db.alpha.xp==700)
invoking='esx_vangelicorobbery'; assert(exported.RecordRobbery(1,'vangelico')); tick(); assert(db.alpha.xp==850)
invoking='esx_robberybank'; assert(exported.RecordRobbery(1,'bank')); tick(); assert(db.alpha.xp==1250 and db.alpha.rank==2 and #levels==1)
players[1].gang.name='nogang'; assert(not exported.RecordRobbery(1,'bank'))
players[1].gang.name='alpha'; db.alpha.blip='invalid'; assert(exported.RecordRobbery(1,'bank')); tick(); assert(db.alpha.xp==1250)
print('robbery XP mock tests passed')
