Config = {
    ChanceToGetItem = 23,
    Objects = {
        ['pickaxe'] = 'prop_tool_pickaxe',
    },
    MiningPositions = {
        {coords = vector3(2970.76,2774.81,38.23), heading = 269.42},
        {coords = vector3(2914.27, 2802.41, 44.25), heading = 75.52},
        {coords = vector3(2910.7, 2782.29,35.65), heading = 45.65},
        {coords = vector3(2935.46,2744.67,43.55), heading = 92.67},
        {coords = vector3(2929.19,2758.97,45.10), heading = 149.84},
        {coords = vector3(2977.08,2741.48,44.56), heading = 251.01}
    },
    IronPosition = {
        {coords = vector3(2418.55,3088.74,48.89), heading = 280.03},
        {coords = vector3(2399.79,3080.70,49.29), heading = 179.69},
        {coords = vector3(2392.25,3067.79,48.63), heading = 188.28},
        {coords = vector3(2400.01,3054.71,48.15), heading = 5.7}
    },
    shopItems = {
        iron = 600,
        stone = 500
    },
    Uniforms = {
        work_wear = {
            male = {
                ['tshirt_1'] = 17,  
                ['tshirt_2'] = 0,
                ['torso_1'] = 5,  
                ['torso_2'] = 0,
                ['decals_1'] = 0,   
                ['decals_2'] = 0,
                ['arms'] = 9,   
                ['pants_1'] = 23,  
                ['pants_2'] = 0,
                ['shoes_1'] = 24, 
                ['shoes_2'] = 0,
                ['helmet_1'] = 0, 
                ['helmet_2'] = 0,
                ['chain_1'] = 0,   
                ['chain_2'] = 0,
                ['ears_1'] = 0,    
                ['ears_2'] = 0
            },
            female = {
                ['tshirt_1'] = 17,  
                ['tshirt_2'] = 0,
                ['torso_1'] = 19,  
                ['torso_2'] = 0,
                ['decals_1'] = 0,   
                ['decals_2'] = 0,
                ['arms'] = 0,
                ['pants_1'] = 38,  
                ['pants_2'] = 5,
                ['shoes_1'] = 16, 
                ['shoes_2'] = 0,
                ['helmet_1'] = -1, 
                ['helmet_2'] = 0,
                ['chain_1'] = 0,   
                ['chain_2'] = 0,
                ['ears_1'] = 0,    
                ['ears_2'] = 0
            }
        },
    },
    Blips = {
        {title="Stone Miner", colour= 5, id= 67, x = 2942.93, y = 2775.1, z = 39.22	},
        {title="Iron Miner", colour= 5, id= 67, x = 2404.57, y = 3098.08, z = 48.15	},
        {title="RakhtKan", colour= 5, id= 67, x = 859.98, y = -2117.04, z = 31.67	},
        {title="Kooreh Zob", colour= 5, id= 67, x =1108.61, y = -2007.33, z = 30.9	},
        {title="Forosh Scrap", colour= 5, id= 67, x =182.4, y = -1319.21, z = 29.32	}
    },
    SellLoc = vector3(182.82,-1319.45,29.32),
    ClackLoc = vector3(854.56,-2113.67,30.58),
    VehLoc = vector3(856.52,-2116.56,30.66),
    VehSpawn = vector3(865.78,-2122.39,29.51),
    VehDelLoc = vector3(865.78,-2122.39,29.51)
}

Strings = {
    ['press_mine'] = 'Press ~INPUT_CONTEXT~ to mine.',
    ['mining_info'] = 'Press ~INPUT_ATTACK~ to chop, ~INPUT_FRONTEND_RRIGHT~ to stop.',
    ['you_sold'] = 'You sold %sx %s for %s',
    ['someone_close'] = 'There is a player too close to you!',
    ['mining'] = 'Mine',
}
-- Server-side validation. Keep OneSync/server-side player coordinates enabled.
Config.ProcessLoc = vector3(1109.82, -2008.06, 31.05)
Config.InteractionDistance = 3.0
Config.MiningDistance = 3.0
Config.MiningCooldownMs = 800
Config.ProcessingTimeMs = 30000
Config.MaxTransaction = 1000
