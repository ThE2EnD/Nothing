Config = {}

Config.Locale = 'en'
Config.EnableESXIdentity = false
Config.MaxSalary = 10000

Config.SellableWeapon = {
    WEAPON_SWITCHBLADE = 30000,
    WEAPON_COMBATPISTOL = 125000,
    WEAPON_PISTOL50 = 100000,
    WEAPON_MICROSMG = 350000,
    WEAPON_SMG = 400000,
    WEAPON_ASSAULTRIFLE = 500000,
    WEAPON_GUSENBERG = 2000000
}
-- Example amounts: adjust to your server economy and item definitions.
Config.Crafting = {
    durationMs = 10000,
    maxDistance = 2.5,
    recipes = {
        pistol = {label = 'Pistol', kind = 'weapon', item = 'WEAPON_PISTOL', count = 1, materials = {iron = 10, wood = 5}},
        combatpistol = {label = 'Combat pistol', kind = 'weapon', item = 'WEAPON_COMBATPISTOL', count = 1, materials = {iron = 15, wood = 8}},
        clip = {label = 'Clip', kind = 'item', item = 'clip', count = 1, materials = {iron = 5, wood = 2, copper = 2}},
        silencer = {label = 'Silencer', kind = 'item', item = 'silencer', count = 1, materials = {iron = 5, wood = 2, copper = 5}}
    }
}

-- Shared gang-only station. These amounts are editable examples, not agreed prices.
Config.SharedCrafting = {
    position = {x = 1510.1792, y = 6326.0991, z = 24.6071, heading = 59.8614},
    durationMs = 10000,
    recipes = {
        pistol = {label = 'Pistol', kind = 'weapon', item = 'WEAPON_PISTOL', count = 1, materials = {iron = 10, wood = 5}},
        combatpistol = {label = 'Combat pistol', kind = 'weapon', item = 'WEAPON_COMBATPISTOL', count = 1, materials = {iron = 15, wood = 8}},
        snspistol = {label = 'SNS pistol', kind = 'weapon', item = 'WEAPON_SNSPISTOL', count = 1, materials = {iron = 8, wood = 4}}
    }
}

-- Second shared station; example materials can be changed to match your economy.
Config.SharedSmgCrafting = {
    position = {x = 1522.6163, y = 6329.2085, z = 24.6069, heading = 330.0367},
    durationMs = 10000,
    recipes = {
        smg = {label = 'SMG', kind = 'weapon', item = 'WEAPON_SMG', count = 1, materials = {iron = 25, wood = 12}}
    }
}

-- Shared rifle station. Material quantities are editable examples.
Config.SharedRifleCrafting = {
    position = {x = 1538.9205, y = 6322.0615, z = 24.8370, heading = 270.8647},
    durationMs = 10000,
    recipes = {
        advancedrifle = {label = 'Advanced rifle', kind = 'weapon', item = 'WEAPON_ADVANCEDRIFLE', count = 1, materials = {iron = 50, wood = 25}},
        carbinerifle = {label = 'Carbine rifle', kind = 'weapon', item = 'WEAPON_CARBINERIFLE', count = 1, materials = {iron = 45, wood = 22}},
        bullpuprifle = {label = 'Bullpup rifle', kind = 'weapon', item = 'WEAPON_BULLPUPRIFLE', count = 1, materials = {iron = 45, wood = 20}},
        assaultrifle = {label = 'Assault rifle', kind = 'weapon', item = 'WEAPON_ASSAULTRIFLE', count = 1, materials = {iron = 40, wood = 20}}
    }
}

-- Shared equipment station. Material quantities are editable examples.
Config.SharedEquipmentCrafting = {
    position = {x = 1504.4960, y = 6324.8018, z = 24.3793, heading = 153.1705},
    durationMs = 10000,
    recipes = {
        net_cracker = {label = 'Net cracker', kind = 'item', item = 'net_cracker', count = 1, materials = {iron = 10, wood = 5, copper = 10}},
        c4_bank = {label = 'C4 bank', kind = 'item', item = 'c4_bank', count = 1, materials = {iron = 20, wood = 10, copper = 15}},
        blowtorch = {label = 'Blowtorch', kind = 'item', item = 'blowtorch', count = 1, materials = {iron = 15, wood = 5, copper = 8}},
        lockpick = {label = 'Lockpick', kind = 'item', item = 'lockpick', count = 1, materials = {iron = 5, wood = 2, copper = 3}}
    }
}
