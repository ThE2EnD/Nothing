# Paintball: prevent temporary weapons being saved

The supplied resource gives the paintball weapon directly to the player's ped. The supplied EssentialMode scans the ped every 10 seconds and copies those weapons into the normal server loadout. If a player disconnects before paintball's client cleanup, the paintball weapon can therefore be saved as their real weapon.

This version snapshots each participant's real loadout **on the server before the match starts**. A small EssentialMode integration blocks client loadout updates during paintball, including periodic saves, and restores the snapshot directly before either disconnect-save path. At a normal match end, the client removes the temporary weapons and restores the saved loadout (including recognized components and ammo), then acknowledges the restoration before the guard is released. If the same gun was owned before the match, the original gun and its original ammo are retained. A match refuses to start if the integration is missing or cannot protect every participant.

## Installation

1. Back up your server files and database. Do not replace your complete EssentialMode resource with the reference archive.
2. Replace your existing `esx_paintball` with this folder (merge any server-specific modifications first). The two missing duplicate `OVERWOLF.lua` manifest entries have been removed.
3. Install the guard into **your actual running EssentialMode resource**, which must match the `essentialmode.zip` version supplied for this server. On a machine with Python 3, run:

   ```sh
   python3 /path/to/esx_paintball/integration/install_guard.py /path/to/essentialmode
   ```

   The installer copies `server/paintball_loadout_guard.lua`, adds it after `server/functions.lua` in `fxmanifest.lua`, and makes three small changes in `server/main.lua`: it blocks `updateLoadout` while guarded and restores the original before the normal and fake disconnect saves. It preserves original files as `fxmanifest.lua.before-paintball.bak` and `server/main.lua.before-paintball.bak` (existing backups are not overwritten). It is safe to run twice. If the relevant source differs, it refuses to patch: compare and merge the changes manually rather than forcing it. **Copying only the paintball folder is not sufficient.**
4. Restart EssentialMode and then `esx_paintball`, following your normal dependency/start order. Matches are deliberately disabled if the guard is unavailable. Keep the resource name `esx_paintball`.
5. Test with at least two players: disconnect during a match, reconnect and verify the paintball gun is gone; repeat with a player who already owns the same weapon, verifying their original ammo and components; also finish a normal match, use `/quitpb` as an admin, and verify normal weapon changes save after leaving.

No database schema change is required. A pre-existing paintball gun already saved **before this fix** cannot safely be distinguished from a legitimate weapon; review affected players individually instead of deleting that weapon from everyone.

## Operational notes

- The protection applies to the supplied EssentialMode `Users[source].loadout` and its `updateLoadout` / disconnect save handlers. An independent inventory or weapon resource with its own persistence must be integrated separately. The original loadout is the authoritative one throughout paintball; avoid granting/removing real weapons during an active match because they may be overwritten by the snapshot.
- If `esx_paintball` stops while players have protected loadouts, those players are disconnected so EssentialMode can safely save their original weapons; they can then reconnect. If normal client restoration fails or its acknowledgement is lost, the original remains protected until disconnect. A full server crash cannot guarantee a final save, although ordinary EssentialMode autosaves during the protected match see the original loadout, not the paintball gun.
- The snapshot is held in EssentialMode memory, not in a durable transaction ledger. Restarting EssentialMode independently while a match is active is unsupported; end matches or restart the server using your normal maintenance procedure.
- The original `config.lua` contained an obfuscated network-triggered code-execution payload. It has been removed from this copy. This is not a full security audit. The original EssentialMode archive also contains unrelated security concerns; this installer does not deploy or repair that archive.

## Tests

From the repository root:

```sh
python3 esx_paintball/tests/test_installer.py
lua esx_paintball/tests/guard_mock.lua
lua esx_paintball/tests/server_mock.lua
```

These are mocked tests for the targeted EssentialMode version; they do not replace live FiveM/ESX, reconnect and database testing.
