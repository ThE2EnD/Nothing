-- Run from repository root: lua esx_minerjob/tests/deposits_mock.lua
function vector3(x, y, z) return {x=x, y=y, z=z} end
dofile('esx_minerjob/config.lua')
assert(Config.Mines.stone.item == 'washed_stone')
assert(Config.Mines.iron.item == 'iron')
assert(Config.Mines.copper.item == 'copper')
assert(Config.Markers.copper and Config.Prices.copper)
assert(Config.Recipes.copper == nil)
assert(#Config.Mines.stone.positions >= 10 and #Config.Mines.iron.positions >= 10 and #Config.Mines.copper.positions >= 10)
-- One geographic area per material: quarry stone, desert iron and Chaparral copper.
for _, p in ipairs(Config.Mines.stone.positions) do assert(p.x > 2850 and p.x < 3050 and p.y > 2700 and p.y < 2850) end
for _, p in ipairs(Config.Mines.iron.positions) do assert(p.x > 2350 and p.x < 2450 and p.y > 3000 and p.y < 3150) end
for _, p in ipairs(Config.Mines.copper.positions) do assert(p.x > -650 and p.x < -550 and p.y > 2050 and p.y < 2150) end
local points = {}
for kind, mine in pairs(Config.Mines) do
    for _, pos in ipairs(mine.positions) do
        for _, previous in ipairs(points) do
            local dx, dy, dz = pos.x-previous.x, pos.y-previous.y, pos.z-previous.z
            assert(dx*dx + dy*dy + dz*dz >= 25, 'Deposits are less than 5 units apart')
        end
        points[#points+1] = pos
    end
end
print('Deposit configuration tests passed')
