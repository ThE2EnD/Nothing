Config = {}

-- Use 'kmh' or 'mph'.
Config.SpeedUnit = 'kmh'

-- 'native' uses GetVehicleFuelLevel. For a fuel script exposing GetFuel(vehicle),
-- set this to its resource name (for example 'LegacyFuel'). If unavailable or
-- its export fails, the HUD falls back to the native vehicle fuel level.
Config.FuelResource = 'native'

-- How often to update while in a vehicle, in milliseconds.
Config.UpdateInterval = 150
