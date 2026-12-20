Config = {}

-- Retain the original phone-gated GPS/radar behavior. Set false to enable GPS
-- without a phone; existing addGPS/removeGPS events still work.
Config.RequirePhone = true
Config.PhoneItem = 'phone'
Config.UpdateInterval = 500

-- Position beside the standard minimap, accounting for aspect ratio and safe zone.
-- For a custom minimap, set AnchorToMinimap to false and use manual percentages.
Config.AnchorToMinimap = true
Config.MinimapWidthPercent = 15.0 -- Standard minimap width at 16:9.
Config.GapPercent = 0.7
Config.LeftPercent = 17.0 -- Used when AnchorToMinimap is false.
Config.BottomPercent = 4.0 -- Offset from the safe-zone edge when anchored.
