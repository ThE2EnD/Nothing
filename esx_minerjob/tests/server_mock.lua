-- Run with a Lua 5.4 interpreter from the repository root.
local handlers, timers, notices = {}, {}, {}
local stock = {washed_stone = 20, cuched_iron = 10, stone = 0, iron = 0}
local limit, coords, money, time = 100, {x = 0, y = 0, z = 0}, 0, 1000
local player = {identifier = 'test', job = {name = 'miner'}}
player.getInventoryItem = function(name)
    if stock[name] == nil then return nil end
    return {name = name, label = name, count = stock[name], limit = limit}
end
player.addInventoryItem = function(name, count) stock[name] = stock[name] + count end
player.removeInventoryItem = function(name, count) stock[name] = stock[name] - count end
player.addMoney = function(count) money = money + count end
Config = {ClackLoc = {x=0,y=0,z=0}, ProcessLoc = {x=0,y=0,z=0}, SellLoc = {x=0,y=0,z=0},
    MiningPositions = {{coords={x=0,y=0,z=0}}}, IronPosition = {{coords={x=10,y=0,z=0}}},
    MiningDistance=3, InteractionDistance=3, MiningCooldownMs=800, ProcessingTimeMs=30000,
    ChanceToGetItem=100, MaxTransaction=1000, shopItems={stone=500,iron=600}}
local esx = {GetPlayerFromId=function() return player end}
function TriggerEvent(name, cb) if name == 'esx:getSharedObject' then cb(esx) end end
function RegisterNetEvent() end
function AddEventHandler(name, cb) handlers[name] = cb end
function TriggerClientEvent(...) notices[#notices+1] = {...} end
function GetPlayerPed() return 1 end
function DoesEntityExist() return true end
function GetEntityCoords() return coords end
function GetGameTimer() return time end
function SetTimeout(ms, cb) timers[#timers+1] = cb end
source = 1
dofile('esx_minerjob/server.lua')
handlers['esx_mining:getItem'](); assert(stock.washed_stone==20) -- off duty
handlers['esx_mining:setDuty'](true)
handlers['esx_mining:getItem'](); assert(stock.washed_stone==21)
handlers['esx_mining:getItem'](); assert(stock.washed_stone==21) -- cooldown
time = 2000; handlers['esx_mining:getItem2'](); assert(stock.cuched_iron==10) -- wrong location
coords.x = 100; handlers['esx_mining:SellItems']('stone', 1); assert(money==0)
coords.x = 0
handlers['esx_mining:craftitem'](-10, 'washed_stone'); assert(#timers==0)
handlers['esx_mining:craftitem'](0/0, 'washed_stone'); assert(#timers==0)
handlers['esx_mining:craftitem'](2, 'invalid'); assert(#timers==0)
handlers['esx_mining:craftitem'](2, 'washed_stone'); assert(#timers==1 and stock.stone==0)
handlers['esx_mining:craftitem'](2, 'washed_stone'); assert(#timers==1)
timers[1](); assert(stock.stone==2 and stock.washed_stone==19)
handlers['esx_mining:SellItems']('stone', -1); assert(money==0)
handlers['esx_mining:SellItems']('stone', 1.5); assert(money==0)
handlers['esx_mining:SellItems']('stone', 2); assert(money==1000 and stock.stone==0)
limit=1; handlers['esx_mining:craftitem'](2, 'washed_stone'); assert(#timers==1)
limit=100; handlers['esx_mining:craftitem'](2, 'washed_stone'); coords.x=50; timers[2](); assert(stock.stone==0)
coords.x=0; player.job.name='other'; handlers['esx_mining:SellItems']('stone', 1); assert(money==1000)
print('Miner server mock tests passed')
