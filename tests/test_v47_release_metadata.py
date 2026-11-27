#!/usr/bin/env python3
"""V47 metadata and faction architecture regression checks (static only)."""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
project = (ROOT / 'project.godot').read_text(encoding='utf-8')
assert 'config/name="WISE CITY RP"' in project
assert 'WISE CITY RP V47' in project
assert 'four independent factions' in project
assert 'run/main_scene="res://scenes/main.tscn"' in project
for rel in ['scripts/police_headquarters.gd','scripts/army_headquarters.gd','scripts/republican_guard_facilities.gd']:
    src = (ROOT / rel).read_text(encoding='utf-8')
    assert 'static func build' in src or 'static func build_headquarters' in src, rel
    assert 'facade' in src.lower(), rel
world = json.loads((ROOT / 'data/world_catalog.json').read_text(encoding='utf-8'))
factions = {str(x.get('id')) for x in world.get('factions', [])}
assert {'police','army','ems','republican_guard'} <= factions
assert 'civil_protection' not in factions
print('PASS: V47 metadata, four independent factions and three headquarters facade builders')
