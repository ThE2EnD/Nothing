Config = {}

-- Retain the original phone-gated GPS/radar behavior. Set false to enable GPS
-- without a phone; existing addGPS/removeGPS events still work.
Config.RequirePhone = true
Config.PhoneItem = 'phone'
Config.UpdateInterval = 500

-- Position above the standard minimap, accounting for the screen safe zone.
-- For a custom minimap, set AnchorToMinimap to false and use manual percentages.
Config.AnchorToMinimap = true
Config.MinimapTopPercent = 21.5 -- Standard map's top edge at the default safe zone.
Config.GapPercent = 0.5
Config.AnchorLeftPercent = 1.5 -- Horizontal offset from the safe-zone edge.
Config.LeftPercent = 1.5 -- Used when AnchorToMinimap is false.
Config.BottomPercent = 22.0 -- Used when AnchorToMinimap is false.
