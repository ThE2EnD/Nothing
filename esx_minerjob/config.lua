-- Quarry redesign. Coordinates are provisional: verify ground height, access and
-- truck clearance in your map/MLO on a staging server before going live.
Config = {
    Job = 'miner',
    InteractionDistance = 2.5,
    ServerDistance = 3.0,
    MiningDuration = 10000,
    ProcessingDuration = 15000,
    MiningChance = 100,       -- each completed attempt yields one unit at 100%
    BonusChance = 20,         -- chance of a second unit if there is enough capacity
    NodeCooldown = 8000,      -- per player, after a completed mining attempt
    MaxAmount = 1000,
    Locker = vector3(2953.43, 2746.41, 43.40),
    Garage = vector3(2959.35, 2744.24, 43.39),
    VehicleSpawn = vector3(2966.65, 2740.35, 43.31),
    VehicleHeading = 200.0,
    Furnace = vector3(2940.32, 2794.23, 40.49),
    Buyer = vector3(2680.02, 3515.28, 52.71),
    VehicleModel = 'tiptruck',
    PickaxeModel = 'prop_tool_pickaxe',
    Mines = {
        stone = {label = 'Stone deposit', item = 'washed_stone', positions = {
            vector3(2968.90,2775.10,38.23), vector3(2915.35,2803.07,44.25),
            vector3(2911.82,2781.70,35.65), vector3(2934.24,2745.53,43.55),
            vector3(2963.60,2778.20,38.23), vector3(2974.35,2780.00,38.23),
            vector3(2921.15,2800.25,44.25), vector3(2906.05,2784.15,35.65),
            vector3(2939.65,2750.15,43.55), vector3(2909.55,2806.50,44.25)
        }},
        iron = {label = 'Iron vein', item = 'iron', positions = {
            vector3(2401.13,3054.02,48.15), vector3(2393.25,3068.31,48.63),
            vector3(2418.55,3088.74,48.89), vector3(2399.79,3080.70,49.29),
            vector3(2406.80,3051.30,48.15), vector3(2387.40,3071.20,48.63),
            vector3(2413.10,3084.40,48.89), vector3(2404.60,3085.20,49.29),
            vector3(2397.20,3074.50,48.63), vector3(2412.00,3055.10,48.15)
        }},
        -- Provisional Great Chaparral copper site: adjust all coordinates after
        -- checking access and terrain height on your server's map.
        copper = {label = 'Copper vein', item = 'copper', positions = {
            vector3(-595.00,2089.00,131.00), vector3(-601.00,2089.00,131.00),
            vector3(-607.00,2089.00,131.00), vector3(-613.00,2089.00,131.00),
            vector3(-619.00,2089.00,131.00), vector3(-595.00,2095.00,131.00),
            vector3(-601.00,2095.00,131.00), vector3(-607.00,2095.00,131.00),
            vector3(-613.00,2095.00,131.00), vector3(-619.00,2095.00,131.00)
        }}
    },
    Recipes = {
        stone = {label = 'Refined stone', input = 'washed_stone', output = 'stone'}
    },
    Prices = {stone = 450, iron = 700, copper = 650},
    Uniforms = {
        male = {tshirt_1=15,tshirt_2=0,torso_1=56,torso_2=0,decals_1=0,decals_2=0,arms=0,pants_1=36,pants_2=0,shoes_1=25,shoes_2=0,helmet_1=0,helmet_2=0,chain_1=0,chain_2=0,ears_1=-1,ears_2=0},
        female = {tshirt_1=14,tshirt_2=0,torso_1=49,torso_2=0,decals_1=0,decals_2=0,arms=14,pants_1=35,pants_2=0,shoes_1=25,shoes_2=0,helmet_1=0,helmet_2=0,chain_1=0,chain_2=0,ears_1=-1,ears_2=0}
    },
    Blips = {
        {label='Quarry | Shift office', pos=vector3(2953.43,2746.41,43.40), sprite=566, color=5, scale=0.75},
        {label='Quarry | Stone deposits', pos=vector3(2915.35,2803.07,44.25), sprite=67, color=47, scale=0.65},
        {label='Desert | Iron deposits', pos=vector3(2393.25,3068.31,48.63), sprite=67, color=17, scale=0.65},
        {label='Chaparral | Copper deposits', pos=vector3(-595.00,2089.00,131.00), sprite=67, color=51, scale=0.65},
        {label='Quarry | Refinery', pos=vector3(2940.32,2794.23,40.49), sprite=436, color=5, scale=0.65},
        {label='Quarry | Mineral buyer', pos=vector3(2680.02,3515.28,52.71), sprite=500, color=2, scale=0.65}
    },
    Markers = {
        locker = {type=2, r=255, g=190, b=55},
        garage = {type=36, r=255, g=190, b=55},
        furnace = {type=2, r=255, g=120, b=45},
        buyer = {type=2, r=80, g=210, b=140},
        stone = {type=1, r=180, g=190, b=200},
        iron = {type=1, r=205, g=125, b=80},
        copper = {type=1, r=205, g=105, b=45}
    }
}
