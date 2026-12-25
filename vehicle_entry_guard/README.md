# Vehicle entry guard

A standalone client-side **mitigation**, not a universal fix for flying vehicles. It watches briefly when a player starts entering or sits in a nearly stationary road vehicle. If the vehicle suddenly gains a large upward velocity during that window, and this client already owns network control, it dampens the velocity and rotation once. It does not teleport vehicles, request/steal network ownership, modify vehicles on the server, or act on motorcycles, bicycles, boats, aircraft or trains.

Install the `vehicle_entry_guard` folder in your FiveM resources and add `ensure vehicle_entry_guard` to `server.cfg`. No ESX dependency or database is required. Thresholds and the watch window are adjustable in `config.lua`; set `Debug = true` to print corrections to the local client console.

The mitigation is deliberately limited: it may not catch a launch that occurs before the first sample, a primarily sideways launch, a vehicle entering while moving, or a vehicle controlled by another client. It cannot fix broken collision meshes, vehicle handling files, seat animations, entity-attachment scripts or OneSync/network ownership issues. Check the vehicle model, handling and scripts if the problem continues. It can also dampen an unusual legitimate upward launch soon after entry, so test and tune it in staging.

Test parked driver and passenger entries, vehicles with other players in them, both owner and non-owner clients, normal driving/jumps, moving-vehicle entry, exempt classes, resource restart and the specific affected vehicle. Pure state-machine mocks in `tests/entry_guard_mock.lua` can be run from the repository root with Lua 5.4; they cannot reproduce GTA physics or multiplayer ownership. No live FiveM testing was available.
