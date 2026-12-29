-- Run with Lua 5.4 from the repository root.
ESX, Users = {}, {}
local function player(id, identifier, loadout)
    local p={source=id,identifier=identifier,loadout=loadout}
    p.set=function(key,value) p[key]=value end
    Users[id]=p
    return p
end
assert(loadfile('esx_paintball/integration/paintball_loadout_guard.lua'))()
local function updateLoadout(id, loadout)
    -- Mirrors the installed EssentialMode updateLoadout hook.
    if ESX.IsPaintballLoadoutProtected(id) then return end
    if Users[id] then Users[id].set('loadout',loadout) end
end
local real={{name='WEAPON_PISTOL',ammo=41,components={'clip_extended'}}}
local a=player(1,'license:a',real)
local b=player(2,'license:b',{{name='WEAPON_SMG',ammo=7,components={}}})
local snap=assert(ESX.BeginPaintballLoadout(1))
assert(ESX.BeginPaintballLoadout(1)==nil, 'duplicate guard')
assert(ESX.BeginPaintballLoadout(2))
snap[1].ammo=999; snap[1].components[1]='changed'
updateLoadout(1,{{name='WEAPON_CARBINERIFLE',ammo=250,components={}}})
updateLoadout(2,{{name='WEAPON_SMG',ammo=250,components={}}})
assert(a.loadout[1].name=='WEAPON_PISTOL' and a.loadout[1].ammo==41)
assert(b.loadout[1].ammo==7, 'same-model paintball weapon overwrote original ammo')
-- Other code mutating the server table still cannot alter the snapshot.
a.loadout[1].ammo=1000; a.loadout[1].components[1]='wrong'
ESX.FinishPaintballLoadoutOnDrop(1)
assert(a.loadout[1].ammo==41 and a.loadout[1].components[1]=='clip_extended')
assert(not ESX.IsPaintballLoadoutProtected(1))
assert(ESX.EndPaintballLoadout(2))
assert(b.loadout[1].ammo==7 and not ESX.IsPaintballLoadoutProtected(2))
updateLoadout(2,{{name='WEAPON_SMG',ammo=3,components={}}})
assert(b.loadout[1].ammo==3, 'normal synchronization remained blocked')
-- Never apply a stale snapshot to a new player with a recycled source id.
assert(ESX.BeginPaintballLoadout(2)); local replacement=player(2,'license:new',{})
ESX.FinishPaintballLoadoutOnDrop(2); assert(#replacement.loadout==0)
print('paintball loadout guard tests passed')
