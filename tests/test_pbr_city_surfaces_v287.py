from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
main = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")

assert 'const MATERIAL_QUALITY = preload("res://scripts/material_quality.gd")' in main
assert 'func _box_surface_profile(label: String)' in main
assert '"Street", "Boulevard", "Highway", "Runway", "OuterBoulevard", "AirportRunway": return "asphalt"' in main
assert '"Sidewalk", "Plaza", "Footpath": return "paving"' in main
assert '"Terrain", "ParkGround", "Grass", "Park": return "grass"' in main
assert 'MATERIAL_QUALITY.configure_surface(' in main
assert 'mesh_instance.material_override = _box_material_for_surface(label, color)' in main
assert 'var _pbr_texture_cache: Dictionary = {}' in main
for asset in (
    "Asphalt012_Color.jpg", "Asphalt012_NormalGL.jpg", "Asphalt012_Roughness.jpg",
    "PavingStones138_Color.jpg", "Grass004_Color.jpg",
):
    assert (ROOT / "assets/textures/pbr" / asset).is_file(), asset
print("PASS: city streets, sidewalks and terrain select cached PBR material profiles")
print("PASS: asphalt, paving and grass source maps remain present")
print("NOTE: visual quality and Android performance still require real-device review")
