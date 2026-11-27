from pathlib import Path

source = (Path(__file__).resolve().parents[1] / "scripts/vehicle_visual_factory.gd").read_text(encoding="utf-8")
assert 'material_name.begins_with("paint")' in source
assert 'mesh_instance.set_surface_override_material(surface, paint)' in source
assert 'for surface in range(mesh_instance.mesh.get_surface_count())' in source
assert 'paint.clearcoat_enabled = true' in source
print("PASS: catalog paint material names (including paintC/paintD) are matched per surface")
