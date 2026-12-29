#!/usr/bin/env python3
"""Surgically integrate the guard into the supplied EssentialMode version.

Run on the server: python3 install_guard.py /path/to/essentialmode
The script fails closed if either file differs at the targeted locations.
"""
import pathlib, shutil, sys

if len(sys.argv) != 2:
    raise SystemExit('Usage: python3 install_guard.py /path/to/essentialmode')
root = pathlib.Path(sys.argv[1]).resolve()
manifest = root / 'fxmanifest.lua'
main = root / 'server' / 'main.lua'
guard = root / 'server' / 'paintball_loadout_guard.lua'
source = pathlib.Path(__file__).with_name('paintball_loadout_guard.lua')
for path in (manifest, main, source):
    if not path.is_file():
        raise SystemExit('Missing file: ' + str(path))

manifest_data = manifest.read_bytes()
main_data = main.read_bytes()
manifest_old = b"\t'server/functions.lua',"
manifest_new = manifest_old + (b'\r\n' if b'\r\n' in manifest_data else b'\n') + b"\t'server/paintball_loadout_guard.lua',"
main_old = b"\tif(Users[Source])then"
line_end = b'\r\n' if b'\r\n' in main_data else b'\n'
main_new = b"\tif ESX.IsPaintballLoadoutProtected and ESX.IsPaintballLoadoutProtected(Source) then return end" + line_end + main_old
anchor = b"AddEventHandler('updateLoadout', function(loadout)" + line_end + b"\tlocal Source = source" + line_end
if b'server/paintball_loadout_guard.lua' in manifest_data:
    if manifest_new not in manifest_data:
        raise SystemExit('Guard is already referenced in an unexpected manifest location; merge manually.')
    new_manifest = manifest_data
elif manifest_data.count(manifest_old) == 1:
    new_manifest = manifest_data.replace(manifest_old, manifest_new, 1)
else:
    raise SystemExit('EssentialMode manifest differs from the supplied version; merge manually.')
if anchor + main_new in main_data:
    new_main = main_data
elif main_data.count(anchor + main_old) == 1:
    new_main = main_data.replace(anchor + main_old, anchor + main_new, 1)
else:
    raise SystemExit('updateLoadout handler differs from the supplied version; merge manually.')
# Restore and clear protection directly before both logout save paths. This
# avoids ordering dependencies between separate playerDropped event handlers.
for signature in (b"AddEventHandler('playerDropped', function(resoan)",
                  b"AddEventHandler('playerDroppedFake', function(source)"):
    drop_anchor = signature + line_end + b"\tlocal Source = source" + line_end + b"\tif(Users[Source])then"
    drop_new = drop_anchor + line_end + b"\t\tif ESX.FinishPaintballLoadoutOnDrop then ESX.FinishPaintballLoadoutOnDrop(Source) end"
    if drop_new in new_main:
        continue
    if new_main.count(drop_anchor) != 1:
        raise SystemExit('EssentialMode disconnect handler differs from the supplied version; merge manually.')
    new_main = new_main.replace(drop_anchor, drop_new, 1)
# Validate both edits before writing either. Do not overwrite original backups.
for path in (manifest, main):
    backup = path.with_name(path.name + '.before-paintball.bak')
    if not backup.exists(): shutil.copy2(path, backup)
guard.write_bytes(source.read_bytes())
manifest.write_bytes(new_manifest)
main.write_bytes(new_main)
print('Paintball loadout guard installed. Restart essentialmode and esx_paintball.')
