import pathlib
import subprocess
import sys
import tempfile

installer = pathlib.Path(__file__).resolve().parents[1] / 'integration' / 'install_guard.py'
manifest = "server_scripts {\n\t'server/functions.lua',\n\t'server/main.lua',\n}\n"
main = """RegisterServerEvent('updateLoadout')
AddEventHandler('updateLoadout', function(loadout)
\tlocal Source = source
\tif(Users[Source])then
\t\tUsers[Source].set("loadout", loadout)
\tend
end)
AddEventHandler('playerDropped', function(resoan)
\tlocal Source = source
\tif(Users[Source])then
\tend
end)
AddEventHandler('playerDroppedFake', function(source)
\tlocal Source = source
\tif(Users[Source])then
\tend
end)
"""
for newline in ('\n', '\r\n'):
    with tempfile.TemporaryDirectory() as d:
        root = pathlib.Path(d); (root / 'server').mkdir()
        m = root / 'fxmanifest.lua'; s = root / 'server' / 'main.lua'
        m.write_bytes(manifest.replace('\n',newline).encode()); s.write_bytes(main.replace('\n',newline).encode())
        original_m, original_s = m.read_bytes(), s.read_bytes()
        subprocess.run([sys.executable,str(installer),str(root)],check=True,capture_output=True)
        installed_m, installed_s = m.read_bytes(), s.read_bytes()
        assert installed_m.count(b"'server/paintball_loadout_guard.lua'")==1
        assert installed_s.count(b'ESX.IsPaintballLoadoutProtected(Source)')==1
        assert installed_s.count(b'ESX.FinishPaintballLoadoutOnDrop(Source)')==2
        assert (root/'fxmanifest.lua.before-paintball.bak').read_bytes()==original_m
        assert (root/'server'/'main.lua.before-paintball.bak').read_bytes()==original_s
        subprocess.run([sys.executable,str(installer),str(root)],check=True,capture_output=True)
        assert m.read_bytes()==installed_m and s.read_bytes()==installed_s
        assert (root/'server'/'paintball_loadout_guard.lua').is_file()
with tempfile.TemporaryDirectory() as d:
    root = pathlib.Path(d); (root / 'server').mkdir()
    m = root / 'fxmanifest.lua'; s = root / 'server' / 'main.lua'
    m.write_text(manifest); s.write_text('-- different framework\n')
    result=subprocess.run([sys.executable,str(installer),str(root)],capture_output=True)
    assert result.returncode != 0 and m.read_text()==manifest
    assert not (root/'server'/'paintball_loadout_guard.lua').exists()
print('paintball installer tests passed')
