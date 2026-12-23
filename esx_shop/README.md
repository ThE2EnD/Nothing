# Modern ESX shop

A restyled version of the uploaded shop resource, matching the dark purple-and-blue menus. The player shop and shop-owner supply menu allow **one item per purchase**. The interface sends a quantity of one, and both retail and supply purchase handlers reject any other quantity on the server. Separate purchases are still possible; shop-owner inventory transfers are unchanged.

Back up your current `esx_shop`, replace it with this folder and restart the resource. Keep the original ESX, mysql-async, database and inventory dependencies configured; `data.sql` is from the supplied archive. Item images use the existing `esx_inventoryhud` item image path and fall back to initials if unavailable. Update the server name in `ui/index.html` if desired. The interface no longer requires external fonts, jQuery or Mustache CDNs.

This resource targets the original legacy ESX API and its existing shop data. Retail purchases now check cash, inventory capacity, shop stock and item validity before completing. Test purchases, stock and owner supply flows on your FiveM server before deployment; FiveM and the server dependencies are not available here.
