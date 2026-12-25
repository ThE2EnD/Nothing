# Davis Quartz miner job

A quarry-and-desert route for legacy ESX: begin a shift at the quarry office, collect a tipper truck, extract stone at the quarry, iron at the desert mine and copper at the separate Chaparral site, refine stone at the quarry and deliver the minerals to the desert buyer. The map uses distinct job-only blips and color-coded interaction markers. Backspace cancels mining or refining.

**Coordinates and clothing are provisional.** The copper deposit coordinates in particular are a placeholder layout near Great Chaparral, not verified against terrain or mine interiors; adjust every one before using the site. The new locations and outfits have not been verified in-game; ground heights, interiors/MLOs, collisions, truck spawn clearance and clothing component IDs can differ between servers. Verify each point and adjust `config.lua` on a staging server. Blip positions are separately configurable and should be moved with their corresponding stations.

## Installation and configuration

Install this folder as `esx_minerjob`, remove the previous version (including any old manifest and event handlers) and restart the resource; do not run two versions. Start after `essentialmode`, ESX menu resources, `esx_skin` and `skinchanger`. Server-side entity coordinates and health must be available (OneSync).

Your database must already define the `miner` job and inventory items `washed_stone`, `stone`, `iron` and `copper`. Iron and copper deposits give their items directly; neither requires refining. Existing `cuched_iron` items are not automatically converted or removed. No schema was supplied; use your server's job/item schema.

Defaults are examples: extraction takes 10 seconds and yields one item, with a 20% chance of a second unit if capacity permits. A deposit has an 8-second **per-player** cooldown after an attempt; mine another deposit while it recovers. Stone refining takes 15 seconds per batch at a one-to-one ratio; iron needs no refining. Finished stone sells for $450, iron for $700 and copper for $650 per unit; these are configurable example prices. Change chances, cooldown, prices, locations, marker/blip styles, vehicle and outfit in `config.lua` to fit your server economy. Duty and cooldowns reset on disconnect or resource restart.

Mining and refining are server-timed, with job, duty, identity, alive state and proximity checked every 500 ms. The server checks inventory, capacity, recipes, sale prices and integer quantities. Movement between checks is not monitored continuously. Only the work vehicle spawned in the current client session can be returned at the garage.

Inventory capacity uses `canCarryItem` or legacy item `limit`; unknown capacity fails closed. Inventory and money calls must be synchronous and reliable. Standard ESX operations are not transactional; a custom inventory that yields, rejects silently or persists differently needs a server-specific atomic adapter. Verify output and payment behavior before production.

## Testing

Run `lua esx_minerjob/tests/server_mock.lua` from the repository root with Lua 5.4. The mocks cover permissions, location, timed actions, cooldowns, bonus capacity, cancellation and sales. They do not simulate FiveM, networking, terrain, animations, clothing, vehicles or real inventory persistence. No live FiveM testing was available; run a full staging test before deployment.

### Empty inventory says it is full

In the supplied legacy essentialmode, an absent-but-registered item is returned with count zero. If mining fails with an empty inventory, check that the ore items exist in the `items` table and that their `limit` is `-1` (unlimited) or a positive number. A limit of `0` means no units can be carried. For example, inspect the existing records with:

```sql
SELECT `name`, `limit` FROM `items`
WHERE `name` IN ('washed_stone', 'stone', 'iron', 'copper');
```

Add any missing records using your server's items schema, then restart essentialmode so it reloads item definitions, and restart the miner resource. The resource now reports missing items, missing limits and actual full capacity separately. It also supports inventories that omit zero-count entries when they provide a working `canCarryItem` method. It deliberately does not guess that an unknown limit is unlimited.
