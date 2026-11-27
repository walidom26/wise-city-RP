from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
main = (ROOT / 'scripts/main.gd').read_text(encoding='utf-8')
factory = (ROOT / 'scripts/vehicle_visual_factory.gd').read_text(encoding='utf-8')
for model in ('sport_coupe', 'compact_sedan', 'family_suv', 'economy_hatch'):
    assert (ROOT / f'assets/models/vehicles/{model}.glb').is_file(), model
    assert f'"{model}"' in main, model
assert 'VEHICLE_VISUAL_FACTORY.apply_model(parked, model_id, paint_hex)' in main
assert 'ParkedCarBody' not in main
assert 'ParkedCarCabin' not in main
assert 'CylinderMesh.new()' not in main[main.index('func _parked_car'):main.index('func _make_landmark')]
assert 'ASSET_ROOT + safe_id + ".glb"' in factory
print('PASS: four parked traffic vehicles now load distinct fleet GLBs')
print('PASS: old box-body and cylinder-wheel parked-car placeholders removed')
print('NOTE: visual import/runtime validation requires Godot')
