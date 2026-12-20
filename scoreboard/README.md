# Modern ESX scoreboard

A redesigned version of the uploaded scoreboard, using the same dark, purple-and-blue styling as the HUDs. It displays player and admin counts, time since the UI resource started, service counts and police requirements for activities. Press **F10** to toggle it (the FiveM key binding can be changed in game settings); it hides while the pause menu is open.

## Install

Back up your existing `scoreboard` resource, replace it with this folder and restart it. This version targets the original legacy ESX shared-object event, player data and server callback API. Start ESX before this resource. The server name in `html/ui.html` is editable. No remote fonts, scripts or styles are required.

Edit `config.lua` to set refresh timing and police thresholds to match your server. Activity indicators only compare the police count against these thresholds: they do **not** check cooldowns, eligibility or the actual state of your robbery resources. Admin counts use the original `permission_level` field and may need adapting for your ESX/admin system. Session time resets when the NUI resource restarts and is not persistent playtime.

The original `A-Dev_scoreboard` callbacks and player-update event are retained. Test in your FiveM server before deployment; FiveM and your server-specific resources are not available in this workspace.
