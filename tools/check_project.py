"""Static source/asset/build integrity checks. Does not run Luau or gameplay."""
from pathlib import Path
import hashlib
import json
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
project = json.loads((ROOT / "default.project.json").read_text(encoding="utf-8-sig"))


def check_paths(node):
    if isinstance(node, dict):
        for key, value in node.items():
            assert key not in {"placeId", "gameId", "placeIds", "servePlaceIds", "universeId"}, key
            if key == "$path":
                path = (ROOT / value).resolve()
                assert path.is_relative_to(ROOT) and path.exists(), value
            check_paths(value)
    elif isinstance(node, list):
        for value in node:
            check_paths(value)


def named(root, name):
    matches = [node for node in root.iter("Item")
               if node.findtext("Properties/string[@name='Name']") == name]
    assert len(matches) == 1, (name, len(matches))
    return matches[0]


check_paths(project)
asset = ET.parse(ROOT / "assets/maps/Demo.rbxmx").getroot()
built = ET.parse(ROOT / "build/Roblox-Starter-Blueprint.rbxlx").getroot()
for root in (asset, named(built, "Workspace")):
    demo = named(root, "Demo")
    assert demo.attrib["class"] == "Model"
    assert named(demo, "Spawn").attrib["class"] == "SpawnLocation"
    station = named(demo, "PracticeStation")
    assert station.findtext("Properties/bool[@name='Anchored']") == "true"
    assert named(station, "PracticePrompt").attrib["class"] == "ProximityPrompt"
    assert named(demo, "Baseplate") is not None
    assert not any(n.attrib["class"] in {"Script", "LocalScript", "ModuleScript"}
                   for n in demo.iter("Item")), "Map must not embed runtime code"

sources = list((ROOT / "src").rglob("*.luau"))
built_sources = [node.findtext("Properties/*[@name='Source']")
                 for node in built.iter("Item")
                 if node.attrib["class"] in {"Script", "LocalScript", "ModuleScript"}]
assert len(sources) == len(built_sources), "Missing or duplicate scripts in build"
for path in sources:
    source = path.read_text(encoding="utf-8")
    assert source.startswith("--!strict\n"), path
    assert source in built_sources, f"Built source differs: {path}"
assert named(built, "Server").attrib["class"] == "Script"
assert named(built, "Client").attrib["class"] == "LocalScript"
assert not any(n.attrib["class"] in {"RemoteEvent", "RemoteFunction"} for n in built.iter("Item"))
original = ROOT / "base.rbxl"
backup = ROOT / "docs/preserved/base-before-migration.rbxl"
if original.exists() and backup.exists():
    assert hashlib.sha256(original.read_bytes()).digest() == hashlib.sha256(backup.read_bytes()).digest()
print(f"PASS: mappings, cloud-binding absence, local demo asset, {len(sources)} exact built scripts,")
print("bootstrap classes, strict headers, no custom remotes, and original backup integrity.")
print("This is a structural check, not Luau type analysis or a gameplay test.")
