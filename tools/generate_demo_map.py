"""Optional editor-time asset generator; never mapped into Roblox runtime.

Re-running replaces Demo.rbxmx: preserve any Studio-authored changes first.
Normal builds consume the checked-in asset without running this generator.
"""
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
document = ET.Element("roblox", version="4")


def prop(parent, kind, name, value):
    element = ET.SubElement(parent, kind, name=name)
    if isinstance(value, dict):
        for key, component in value.items():
            ET.SubElement(element, key).text = str(component)
    else:
        element.text = str(value)
    return element


def item(parent, class_name, name):
    node = ET.SubElement(parent, "Item", {"class": class_name})
    properties = ET.SubElement(node, "Properties")
    prop(properties, "string", "Name", name)
    return node, properties


def part(parent, class_name, name, size, position, color):
    node, properties = item(parent, class_name, name)
    prop(properties, "bool", "Anchored", "true")
    prop(properties, "bool", "CanCollide", "true")
    prop(properties, "Vector3", "size", dict(zip("XYZ", size)))
    matrix = dict(zip("XYZ", position))
    matrix.update({f"R{r}{c}": int(r == c) for r in range(3) for c in range(3)})
    prop(properties, "CoordinateFrame", "CFrame", matrix)
    prop(properties, "Color3", "Color", dict(zip("RGB", color)))
    prop(properties, "token", "TopSurface", 0)
    prop(properties, "token", "BottomSurface", 0)
    return node, properties


demo, _ = item(document, "Model", "Demo")
part(demo, "Part", "Baseplate", (100, 1, 100), (0, -0.5, 0), (0.43, 0.47, 0.49))
spawn, spawn_props = part(demo, "SpawnLocation", "Spawn", (6, 1, 6), (0, 0.5, 14), (0.35, 0.65, 0.85))
prop(spawn_props, "bool", "Neutral", "true")
prop(spawn_props, "float", "Duration", 0)
station, _ = part(demo, "Part", "PracticeStation", (5, 3, 4), (0, 1.5, 0), (0.9, 0.67, 0.25))
prompt, prompt_props = item(station, "ProximityPrompt", "PracticePrompt")
prop(prompt_props, "string", "ObjectText", "Practice Station")
prop(prompt_props, "string", "ActionText", "Practice")
prop(prompt_props, "bool", "Enabled", "false")
prop(prompt_props, "float", "HoldDuration", 0)
prop(prompt_props, "float", "MaxActivationDistance", 10)
prop(prompt_props, "bool", "RequiresLineOfSight", "false")
prop(prompt_props, "bool", "ClickablePrompt", "true")
prop(prompt_props, "token", "KeyboardKeyCode", 101)
prop(prompt_props, "token", "GamepadKeyCode", 1000)
board, board_props = item(station, "BillboardGui", "StationLabel")
prop(board_props, "bool", "AlwaysOnTop", "true")
prop(board_props, "float", "MaxDistance", 70)
prop(board_props, "Vector3", "StudsOffset", {"X": 0, "Y": 3, "Z": 0})
prop(board_props, "UDim2", "Size", {"XS": 0, "XO": 220, "YS": 0, "YO": 44})
label, label_props = item(board, "TextLabel", "Title")
prop(label_props, "UDim2", "Size", {"XS": 1, "XO": 0, "YS": 1, "YO": 0})
prop(label_props, "string", "Text", "PRACTICE STATION")
prop(label_props, "float", "TextSize", 20)
prop(label_props, "Color3", "TextColor3", {"R": 1, "G": 1, "B": 1})
prop(label_props, "Color3", "BackgroundColor3", {"R": 0.09, "G": 0.12, "B": 0.16})
prop(label_props, "float", "BackgroundTransparency", 0.1)
prop(label_props, "int", "BorderSizePixel", 0)
ET.indent(document, space="  ")
destination = ROOT / "assets/maps/Demo.rbxmx"
ET.ElementTree(document).write(destination, encoding="utf-8", xml_declaration=True)
print(f"Wrote {destination}")
