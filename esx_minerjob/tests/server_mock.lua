-- Run from the repository root: lua esx_minerjob/tests/server_mock.lua
local handlers, timers, notices = {}, {}, {}
local stock = {washed_stone=10, cuched_iron=2, stone=0, iron=0, copper=0}
local coords, limit, money, alive = {x=0,y=0,z=0}, 100, 0, true
local player = {identifier='miner-1', job={name='miner'}}
player.getInventoryItem = function(name)
    if stock[name] == nil then return nil end
    return {count=stock[name], limit=limit, label=name}
end
player.removeInventoryItem = function(name,n) stock[name]=stock[name]-n end
player.addInventoryItem = function(name,n) stock[name]=stock[name]+n end
player.addMoney = function(n) money=money+n end
Config = {Job='miner', ServerDistance=3, MiningDuration=1000, ProcessingDuration=1000,
    MiningChance=100, BonusChance=0, NodeCooldown=8000, MaxAmount=1000, Locker={x=0,y=0,z=0}, Furnace={x=0,y=0,z=0}, Buyer={x=0,y=0,z=0},
    Mines={stone={label='Stone',item='washed_stone',positions={{x=0,y=0,z=0}}},
        iron={label='Iron',item='iron',positions={{x=10,y=0,z=0}}},
        copper={label='Copper',item='copper',positions={{x=20,y=0,z=0}}}},
    Recipes={stone={label='Stone',input='washed_stone',output='stone'}}, Prices={stone=500,copper=650}}
local esx = {GetPlayerFromId=function() return player end}
function TriggerEvent(n, cb) if n == 'esx:getSharedObject' then cb(esx) end end
function RegisterNetEvent() end
function AddEventHandler(n, cb) handlers[n] = cb end
function TriggerClientEvent(...) notices[#notices+1] = {...} end
function GetPlayerPed() return 1 end
function DoesEntityExist() return true end
function GetEntityHealth() return alive and 100 or 0 end
function GetEntityCoords() return coords end
local now=1000
function GetGameTimer() return now end
function SetTimeout(ms, cb) timers[#timers+1] = cb end
local function tick() local cb = table.remove(timers,1); assert(cb); cb() end
source = 1
dofile('esx_minerjob/server.lua')
handlers['esx_minerjob:mine']('stone',1); assert(#timers==0) -- off duty
handlers['esx_minerjob:setDuty'](true)
handlers['esx_minerjob:mine']('iron',1); assert(#timers==0) -- wrong mine
coords.x=10; handlers['esx_minerjob:mine']('iron',1); assert(#timers==1)
tick(); tick(); assert(stock.iron==1 and stock.cuched_iron==2) -- direct iron
coords.x=20; handlers['esx_minerjob:mine']('copper',1); assert(#timers==1)
tick(); tick(); assert(stock.copper==1) -- direct copper
coords.x=0; handlers['esx_minerjob:process']('copper',1); assert(#timers==0) -- no copper recipe
handlers['esx_minerjob:process']('iron',1); assert(#timers==0) -- no iron recipe
handlers['esx_minerjob:mine']('stone',1); assert(#timers==1 and stock.washed_stone==10)
handlers['esx_minerjob:mine']('stone',1); assert(#timers==1) -- concurrency
handlers['esx_minerjob:sell']('stone',1); assert(money==0) -- busy
tick(); assert(stock.washed_stone==10); tick(); assert(stock.washed_stone==11)
handlers['esx_minerjob:mine']('stone',1); assert(#timers==0) -- node cooldown
now=10000; handlers['esx_minerjob:mine']('stone',1); assert(#timers==1); tick(); tick(); assert(stock.washed_stone==12)
stock.washed_stone=11
handlers['esx_minerjob:process']('stone',-1); assert(#timers==0)
handlers['esx_minerjob:process']('stone',0/0); assert(#timers==0)
handlers['esx_minerjob:process']('bogus',2); assert(#timers==0)
limit=1; handlers['esx_minerjob:process']('stone',2); assert(#timers==0)
limit=100; handlers['esx_minerjob:process']('stone',2); assert(#timers==1 and stock.stone==0)
tick(); tick(); assert(stock.stone==2 and stock.washed_stone==9)
handlers['esx_minerjob:sell']('stone',-1); handlers['esx_minerjob:sell']('stone',1.5); assert(money==0)
handlers['esx_minerjob:sell']('stone',2); assert(money==1000 and stock.stone==0)
handlers['esx_minerjob:sell']('copper',1); assert(money==1650 and stock.copper==0)
handlers['esx_minerjob:process']('stone',2); coords.x=10; tick(); assert(#timers==0 and stock.stone==0)
coords.x=0; handlers['esx_minerjob:process']('stone',2); handlers['esx_minerjob:cancel'](); tick(); assert(stock.stone==0)
handlers['esx_minerjob:process']('stone',2); stock.washed_stone=0; tick(); tick(); assert(stock.stone==0)
stock.washed_stone=10; handlers['esx_minerjob:process']('stone',2); alive=false; tick(); assert(stock.stone==0); alive=true
handlers['esx_minerjob:process']('stone',2); player.identifier='other'; tick(); assert(stock.stone==0)
player.identifier='miner-1'; now=20000; Config.BonusChance=100; stock.washed_stone=0; limit=100
handlers['esx_minerjob:mine']('stone',1); tick(); tick(); assert(stock.washed_stone==2) -- bonus
now=30000; stock.washed_stone=0; limit=1
handlers['esx_minerjob:mine']('stone',1); tick(); tick(); assert(stock.washed_stone==1) -- bonus cannot overflow
-- Empty inventory: registered ore with count zero and a valid legacy limit.
now=40000; Config.BonusChance=0; stock.washed_stone=0; limit=100
handlers['esx_minerjob:mine']('stone',1); assert(#timers==1); tick(); tick(); assert(stock.washed_stone==1)
-- Full capacity, absent definition and missing limit must have distinct diagnostics.
local getItem = player.getInventoryItem
now=50000; stock.washed_stone=1; limit=1
handlers['esx_minerjob:mine']('stone',1); assert(#timers==0 and notices[#notices][3]:find('space'))
esx.Items={washed_stone={limit=100}}
stock.washed_stone=nil
handlers['esx_minerjob:mine']('stone',1); assert(#timers==0 and notices[#notices][3]:find('unavailable'))
esx.Items.washed_stone=nil
handlers['esx_minerjob:mine']('stone',1); assert(#timers==0 and notices[#notices][3]:find('not registered'))
stock.washed_stone=0; esx.Items.washed_stone={}; limit=nil
handlers['esx_minerjob:mine']('stone',1); assert(#timers==0 and notices[#notices][3]:find('No inventory limit'))
-- Inventories omitting zero-count entries can still use their capacity API.
esx.Items.washed_stone={limit=100}; limit=100
player.getInventoryItem=function(name) if name=='washed_stone' and stock[name]==0 then return nil end return getItem(name) end
player.canCarryItem=function(name, n) return stock[name] + n <= limit end
handlers['esx_minerjob:mine']('stone',1); assert(#timers==1); tick(); tick(); assert(stock.washed_stone==1)
player.canCarryItem=nil; player.getInventoryItem=getItem
player.job.name='other'; handlers['esx_minerjob:mine']('stone',1); assert(#timers==0)
print('Miner server mock tests passed')
