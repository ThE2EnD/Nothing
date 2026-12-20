Config = {}

-- Retain the original phone-gated GPS/radar behavior. Set false to enable GPS
-- without a phone; existing addGPS/removeGPS events still work.
Config.RequirePhone = true
Config.PhoneItem = 'phone'
Config.UpdateInterval = 500

-- Location card placement as percentages of the screen. Defaults place it above
-- the standard minimap. Adjust these to match custom minimaps/safe zones.
Config.LeftPercent = 1.5
Config.BottomPercent = 21.5
