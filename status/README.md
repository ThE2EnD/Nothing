# Modern status HUD

This is the `status.zip` resource with a redesigned HUD matching the dark, purple-and-blue ESX menus. It retains the existing ESX events, job/gang data, cash, ping and status integrations. The HUD starts in a small, translucent compact view with health, armor, hunger and thirst. The existing HUD toggle (control 243, usually the tilde key) switches between compact and full views. Use `/hud` to hide or show the HUD completely; the pause menu and `sr:toggleHUD` still control visibility.

## Install

Back up your current `status` resource, replace it with this `status` folder, and restart the resource or server. Keep its existing ESX, essentialmode, database, status and gang integrations configured as on the original server. The server name in `ui/ui.html` can be changed from `NEXVAN RP`. No external CSS or JavaScript CDNs are required.

The archive's Lua expects an older ESX setup and server-specific callbacks/events. Test on your own server before deployment; the FiveM runtime is not included here.
