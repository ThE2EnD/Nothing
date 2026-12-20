# Modern street label

A compact, translucent GPS/location overlay styled to match the other HUDs. It displays compass direction, street and crossing/district, player ID and the existing NCZ indicator. It hides during the pause menu and responds to the original load, GPS and NCZ events. Without GPS, only the player ID remains visible.

## Install and configure

Back up your existing `S_streetlabel` resource, replace it with this folder, and ensure it after legacy ESX in your server configuration. The default position is above the standard minimap, with the player ID to the right of the location. It adjusts for the screen safe zone. Tune `Config.GapPercent`, `Config.MinimapTopPercent` and `Config.AnchorLeftPercent` in `config.lua` if needed. For a custom minimap, set `Config.AnchorToMinimap = false` and set `Config.LeftPercent` and `Config.BottomPercent` manually. It does not rely on the nonstandard `ESX.Game.MiniMapPos()` helper.

By default the server checks for the `phone` item on spawn and handles the original ESX inventory events. Set `Config.PhoneItem` to your item name or set `Config.RequirePhone = false` for GPS without an item. Servers using a different inventory API/events need to adapt `server.lua`. GPS add/remove events still control the GTA radar as in the original resource, so coordinate them with other minimap resources.

The original `streetlabel:changeLoadStatus`, `loading:Loaded`, `Cx_streetlabel:addGPS`, `Cx_streetlabel:removeGPS`, `Cx_streetlabel:spawned`, `Cx_streetlabel:inNCZ` and global `Hide`/`changeGpsStatus` hooks are retained. Standard spawn and ESX player-loaded events also initialize the label. NCZ state must still be provided by your safe-zone resource; this resource does not detect zones or manage combat restrictions.

Test on your FiveM server before deployment; this workspace does not include FiveM or your server-specific ESX/inventory resources.
