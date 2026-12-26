Config = {}

Config.Enabled      = true 
Config.Width        = 400
Config.Timeout      = 3000
Config.BarSegments  = 10
Config.UIKey        = 20

Config.Leaderboard = {
    Enabled     = true,
    ShowPing    = false,
    Order       = "xp",
    PerPage     = 3
}

Config.Ranks = { 0, 1000, 2500, 6000, 9500, 12000, 15000, 19500, 24000, 28500, 33000}

Config.RobberyXP = {
    shop = {xp = 50, seconds = 15 * 60, resource = 'esx_shoprobbery'},
    bank = {xp = 400, seconds = 30 * 60, resource = 'esx_robberybank'},
    bime = {xp = 200, seconds = 25 * 60, resource = 'esx_robberybime'},
    vangelico = {xp = 150, seconds = 25 * 60, resource = 'esx_vangelicorobbery'}
}
Config.RobberyReturnRadius = 15.0
