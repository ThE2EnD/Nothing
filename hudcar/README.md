# Compact vehicle HUD

A lightweight vehicle HUD styled to match the status resource. It appears in a vehicle and hides on exit or while the pause menu is open. Its instrument-cluster display shows speed, gear, an RPM arc, fuel, engine condition and body condition. Low fuel or condition (20% or below) turns red; the engine-off message reflects the vehicle's engine state.

## Installation

Copy the `hudcar` folder to your FiveM resources directory, replace the old `hudcar` resource, and `ensure hudcar` in your server configuration. No ESX dependency is required. Test in your own FiveM server before deploying.

## Configuration

Edit `config.lua` to choose `kmh` or `mph` and the update interval. Fuel defaults to the FiveM native vehicle fuel level. If your server uses a fuel script with a client export called `GetFuel(vehicle)` (such as LegacyFuel), set `Config.FuelResource` to that resource's exact name and start it before this HUD. If the resource or export is unavailable, the HUD falls back to native fuel. Other fuel systems may need an adapter in `getFuel`; the HUD reads fuel but does not consume or synchronize it.

Engine and body percentages represent the respective GTA vehicle health natives (1000 = 100%, 0 or below = 0%), not an assessment of individual broken parts. This HUD does not repair damage or implement a fuel system.
