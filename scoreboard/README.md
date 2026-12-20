# Modern ESX scoreboard

A redesigned scoreboard matching the HUDs. It displays player and admin counts, time since the UI started, faction counts and robbery police requirements. Press **F10** to open it with a mouse cursor. Scroll to see long lists; close with the **×** button, **Escape**, or **F10**. The FiveM key binding can be changed in game settings. The scoreboard releases NUI focus when closed, paused or stopped.

## Install

Back up your existing `scoreboard` resource, replace it with this folder and restart it. This version targets the original legacy ESX shared-object event, player data and server callback API. Start ESX before this resource. Edit the server name in `html/ui.html`. No remote fonts, scripts or styles are required.

## Factions and robberies

In `config.lua`, add every job or gang you want shown even when offline to `Config.Factions` using its exact ESX name and `kind = 'job'` or `kind = 'gang'`. Other jobs and gangs with online members are also shown automatically. The gang integration reads `xPlayer.gang` and the server-side `esx:setGang` event; if your gang resource uses another data structure or event, adapt `server/main.lua` to match it. Offline factions are not discoverable automatically without a server-specific registry.

Add every robbery to `Config.PoliceRequirements` and optionally give it a readable name in `Config.RobberyLabels`. The indicator compares **police job** count to the configured requirement only; it does not check cooldowns, eligibility or the actual state of robbery resources. Match the thresholds to your scripts or integrate those scripts separately.

Admin counts use the original `permission_level` field and may need adapting for your ESX/admin system. Session time resets on NUI resource restart and is not persistent playtime. The original `A-Dev_scoreboard` callbacks and player-update event are retained. Test in your FiveM server before deployment; FiveM and your server-specific resources are not available in this workspace.
