Config = {}

-- Factions shown even when nobody is online. Use kind = 'job' or 'gang' and
-- set name to the exact ESX job/gang name. Other active jobs/gangs also appear.
Config.Factions = {
    {kind = 'job', name = 'police', label = 'Police'},
    {kind = 'job', name = 'ambulance', label = 'Medical'},
    {kind = 'job', name = 'mechanic', label = 'Mechanic'},
    {kind = 'job', name = 'taxi', label = 'Taxi'},
    {kind = 'job', name = 'weazel', label = 'Weazel News'},
    {kind = 'job', name = 'sheriff', label = 'Sheriff'}
}

-- Display thresholds only: these do not read robbery cooldowns or eligibility.
-- Add your other robberies here; labels can be customized below.
Config.PoliceRequirements = {shop = 2, car = 2, jewelry = 4, bank = 6, life = 8, cbank = 8}
Config.RobberyLabels = {shop = 'Store robbery', car = 'Car robbery', jewelry = 'Jewelry store', bank = 'Bank robbery', life = 'Lifeinvader', cbank = 'Central bank'}
Config.RefreshInterval = 60000
