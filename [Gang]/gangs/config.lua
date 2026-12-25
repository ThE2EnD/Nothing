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
