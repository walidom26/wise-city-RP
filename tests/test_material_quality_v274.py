#!/usr/bin/env python3
"""Static quality gate for the shipped PBR surface sets and material hookup."""
from pathlib import Path
import re, sys
ROOT = Path(__file__).resolve().parents[1]
pbr = ROOT / "assets/textures/pbr"
sets = {
    "Asphalt012": ("Color", "NormalGL", "Roughness"),
    "PavingStones138": ("Color", "NormalGL", "Roughness"),
    "Concrete034": ("Color", "NormalGL", "Roughness"),
    "Grass004": ("Color", "NormalGL", "Roughness"),
}
errors=[]
for name, maps in sets.items():
    for suffix in maps:
        f=pbr / f"{name}_{suffix}.jpg"
        if not f.is_file() or f.stat().st_size < 1024:
            errors.append(f"missing/invalid map: {f.relative_to(ROOT)}")
district=(ROOT/"scripts/district_builder.gd").read_text(encoding="utf8")
helper=(ROOT/"scripts/material_quality.gd").read_text(encoding="utf8")
for token in ("WiseMaterialQuality.configure_surface", "uv1_triplanar", "uv1_scale"):
    if token not in (district + helper): errors.append(f"material pipeline missing {token}")
for token in ("normal_scale", "TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC", "roughness_for"):
    if token not in helper: errors.append(f"material profile missing {token}")
if errors:
    print("FAIL")
    print("\n".join(errors))
    sys.exit(1)
print(f"PASS: {sum(len(v) for v in sets.values())} PBR maps across {len(sets)} surface families")
print("PASS: triplanar mapping, anisotropic mip filtering, normal strength and per-surface roughness profiles are wired")
print("NOTE: static audit only; Godot import/render validation is still required")
