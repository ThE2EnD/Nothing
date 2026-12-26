# Gang XP after robberies

A gang member who finishes a robbery must return to their gang's **existing map blip** before the deadline. GangLevel checks their server-side position once per second and adds XP to that gang's `gangs_data` row, using its existing XP cap, rank thresholds, rank-up effects and UI updates.

| Robbery | XP | Return deadline |
| --- | ---: | ---: |
| Shop | 50 | 15 minutes |
| Bank | 400 | 30 minutes |
| Bime | 200 | 25 minutes |
| Vangelico | 150 | 25 minutes |

The clock begins when the robbery is completed, not when it starts. Multiple successful robberies can have separate pending deliveries. The player must remain in the gang they belonged to at completion, and the gang must be active and have a valid `blip` saved in `gangs_data`. Return is automatic within 15 metres of the current blip; the player must be alive and in routing bucket 0. OneSync server-side player coordinates are required. Each delivery is paid once, with a compare-and-swap database update to avoid lost concurrent gang XP. The rank/XP limit and return radius are configurable in `GangLevel/config.lua`.

## Installation

Back up the database and your installed resources first. These integration files are based **only** on the exact `robs.zip` supplied with this request. If your live resources have other changes, merge the changes instead of overwriting them, or those changes will be lost.

1. Deploy the updated `[Gang]/GangLevel` resource, retaining the resource name `GangLevel`.
2. For each directory here named `esx_shoprobbery`, `esx_robberybank`, `esx_robberybime`, or `esx_vangelicorobbery`, copy its files over the matching paths in the existing resource. These are replacement files, **not complete resources**. Keep each resource's original `config.lua`, manifest, other files and dependencies. In particular, both Vangelico client and server files and both bank/bime client and server files must be updated together.
3. Replace **both** shop locale files `locales/fi.lua` and `locales/pl.lua` with the supplied cleaned replacements. The supplied archive's Finnish locale contained an obfuscated remote-code loader and its Polish locale contained an obfuscated network-triggered code loader. The replacement locale files remove those payloads. This is not a complete security audit of the archive or your server.
4. Start `GangLevel` after its dependencies and before the four robbery resources. Keep their exact names above; the export checks the invoking resource name. Restart all affected resources after installation. Confirm active gangs have correct blips and test every robbery with real players and police.

No SQL migration is needed. The server scripts use `gangs_data.blip`, `gang_name`, `expire_time`, `xp` and `rank`.

## Important compatibility and limitations

- The old `GangXPSys:setXP`, `GangXPSys:addXP`, `GangXPSys:removeXP` and client-triggered `GangXPSys:getNewLevel` paths allowed clients to manipulate gang XP or ranks. They are disabled rather than trusted. Any other scripts using those paths need a separately authenticated server-side integration; the old client-side XP mutation functions no longer write XP. Gang rank-up effects and the existing XP UI are retained.
- The adapters start deliveries only from the server-side robbery completion timers. They additionally require a valid player, proximity at robbery start, and continued sampled proximity until completion. The original bank and Bime clients sent cancellation events that did not match their servers; their supplied client files correct those event names. Existing robbery cash/inventory/door logic has not been comprehensively audited.
- Vangelico originally never set its `robbers` state and trusted a client completion event. The replacement validates a started robbery, required police, each distinct case, location, and minimum time between cases. Its client must send the case index. The first case in the supplied client is outside Vangelico and is excluded; the remaining 20 match the supplied `MaxWindows = 20`. Adjust the server case list if your live case positions or configuration differ. Test with actual latency and inventory systems.
- Pending deliveries live in server memory and are lost if the player disconnects, changes gang, or `GangLevel` restarts. This avoids source-ID reuse and duplicate payouts; they do not survive a restart. The deadline is checked at one-second intervals, so return slightly before it expires. An arrival accepted before expiry can finish its asynchronous database write afterward. A failed write is retried while time remains; an uncertain database/network failure cannot provide durable exactly-once processing without a transaction-backed delivery ledger.
- Rank-up side effects are the existing GangLevel behavior and are not transactional with XP. The supplied legacy robbery and gang resources have other trust/security issues outside this integration. Review them before production use.

## Tests

From the repository root, using Lua 5.4:

```
lua '[Gang]/GangLevel/tests/robbery_xp_mock.lua'
lua '[Gang]/GangLevel/tests/vangelico_mock.lua'
```

These mock FiveM and MySQL. They cover delayed return, timeout, gang changes, forging the resource caller, duplicate payout, concurrent XP update retry, rank progression and Vangelico case counting. They do not replace live FiveM, MySQL, OneSync or multiplayer testing.
