# Miner job

A fresh legacy-ESX miner resource: go on duty at the locker, mine stone or iron, process ore at the furnace, sell the finished minerals and use the work truck. Install this folder as `esx_minerjob`, remove the previous version (including its old manifest and event handlers), and restart the resource. Do not run both versions. Start after `essentialmode`, the ESX menu resources, `esx_skin` and `skinchanger`.

## Database and configuration

Your existing database must define the `miner` job and the inventory items `washed_stone`, `cuched_iron`, `stone` and `iron`. The spelling `cuched_iron` is intentional for compatibility with the original resource. No schema was supplied; use the job/item schema of your server. Edit `config.lua` for coordinates, item names, recipes, prices, work clothing, percentage chance and durations. Defaults preserve the original locations and prices, with a 3-second mining attempt and 30-second processing action. Recipes convert one raw item into one finished item. Duty resets on disconnect, job change or resource restart.

Server-side entity coordinates and health must be available (OneSync). Mining and processing are timed on the server, with job, duty, identity, alive state and proximity checked every 500 ms. Cancel using Backspace. The server also checks stock, capacity, allowed recipes, prices and integer amounts. Movement between checks is not monitored continuously. Only miner-owned work vehicles spawned in the current client session can be returned at the garage.

ESX inventories vary. Capacity uses `canCarryItem` or the legacy `limit` field; unknown capacity fails closed. Inventory and money methods must be synchronous and reliable. Their standard ESX operations are not a database transaction: custom inventories that yield, reject silently or persist differently need a server-specific atomic adapter. Confirm output and payment behavior on your server before production.

## Testing

`tests/server_mock.lua` can be run from the repository root with Lua 5.4. It exercises duty, location, action timing/cancellation, input validation, inventory and sales with mocks. It does not simulate FiveM, networking, animations, skins, vehicles, real persistence, or concurrency inside custom inventory methods. No FiveM runtime was available for this rewrite. Test all of those in a staging server before deployment; the tests cannot guarantee that the resource is bug-free.
