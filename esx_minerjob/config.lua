-- Adjust prices, durations and locations to your server. Item names match the original resource.
Config = {
    Job = 'miner',
    InteractionDistance = 2.5,
    ServerDistance = 3.0,
    MiningDuration = 3000,
    ProcessingDuration = 30000,
    MiningChance = 23, -- percentage per completed attempt
    MaxAmount = 1000,
    Locker = vector3(854.56, -2113.67, 30.58),
    Furnace = vector3(1109.82, -2008.06, 31.05),
    Buyer = vector3(182.82, -1319.45, 29.32),
    Garage = vector3(856.52, -2116.56, 30.66),
    VehicleSpawn = vector3(865.78, -2122.39, 29.51),
    VehicleHeading = 174.54,
    VehicleModel = 'utillitruck3',
    PickaxeModel = 'prop_tool_pickaxe',
    Mines = {
        stone = {label = 'Stone', item = 'washed_stone', positions = {
            vector3(2970.76,2774.81,38.23), vector3(2914.27,2802.41,44.25),
            vector3(2910.7,2782.29,35.65), vector3(2935.46,2744.67,43.55),
            vector3(2929.19,2758.97,45.10), vector3(2977.08,2741.48,44.56)
        }},
        iron = {label = 'Iron', item = 'cuched_iron', positions = {
            vector3(2418.55,3088.74,48.89), vector3(2399.79,3080.70,49.29),
            vector3(2392.25,3067.79,48.63), vector3(2400.01,3054.71,48.15)
        }}
    },
    Recipes = {
        stone = {label = 'Stone', input = 'washed_stone', output = 'stone'},
        iron = {label = 'Iron', input = 'cuched_iron', output = 'iron'}
    },
    Prices = {stone = 500, iron = 600},
    Uniforms = {
        male = {tshirt_1=17,tshirt_2=0,torso_1=5,torso_2=0,decals_1=0,decals_2=0,arms=9,pants_1=23,pants_2=0,shoes_1=24,shoes_2=0,helmet_1=0,helmet_2=0,chain_1=0,chain_2=0,ears_1=0,ears_2=0},
        female = {tshirt_1=17,tshirt_2=0,torso_1=19,torso_2=0,decals_1=0,decals_2=0,arms=0,pants_1=38,pants_2=5,shoes_1=16,shoes_2=0,helmet_1=-1,helmet_2=0,chain_1=0,chain_2=0,ears_1=0,ears_2=0}
    },
    Blips = {
        {label='Stone mine', pos=vector3(2942.93,2775.10,39.22)},
        {label='Iron mine', pos=vector3(2404.57,3098.08,48.15)},
        {label='Miner locker', pos=vector3(859.98,-2117.04,31.67)},
        {label='Miner furnace', pos=vector3(1108.61,-2007.33,30.90)},
        {label='Miner buyer', pos=vector3(182.40,-1319.21,29.32)}
    }
}
