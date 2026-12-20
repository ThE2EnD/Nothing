# Modern ESX menus

These four resources are based on the `esx_menu.zip` supplied with this project. Their dark panels, purple/blue accents and rounded controls are styled after the included `nx_lists` interface. `nx_lists` itself is not required to run them.

## Installation

1. Back up your existing `esx_menu_default`, `esx_menu_dialog`, `esx_menu_list` and `esx_menu_question` resource folders.
2. Copy the four folders from this repository into your FiveM resources directory, replacing the existing versions. Keep the folder names unchanged.
3. Restart the four resources (or restart the server). Keep your existing ESX/essentialmode startup order and dependencies.

The original Lua clients, ESX menu types, NUI messages and callbacks are retained. The original archive referenced a missing `NKvqf.lua` in three manifests; those dangling references have been removed. Test menus and input on your server before deploying to players, as this repository does not include a FiveM runtime.
