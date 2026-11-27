#!/usr/bin/env python3
"""WISE CITY RP asset quality gate.

This is a conservative inventory gate, not a visual realism detector.
It prevents low-density procedural placeholders from being marked production-ready.
Usage: python tools/asset_quality_gate.py [project_root]
"""
from __future__ import annotations
import json, sys
from pathlib import Path

try:
    import trimesh
except ImportError:
    trimesh = None

ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]
MODEL_ROOT = ROOT / "assets" / "models"
CATEGORIES = ("characters", "clothing", "vehicles", "buildings", "props", "vegetation", "interiors")
PROTOTYPE_TRIANGLES = 5_000
PRODUCTION_CANDIDATE_TRIANGLES = 20_000

def mesh_stats(path: Path):
    if trimesh is None:
        return None, "trimesh_not_installed"
    try:
        scene = trimesh.load(str(path), force="scene", process=False)
        meshes = [g for g in scene.geometry.values() if hasattr(g, "faces")]
        tris = sum(len(g.faces) for g in meshes)
        materials = sum(1 for g in meshes if getattr(g.visual, "material", None) is not None)
        return {"triangles": tris, "mesh_count": len(meshes), "material_meshes": materials}, None
    except Exception as exc:
        return None, f"parse_error:{type(exc).__name__}:{exc}"

def main():
    rows = []
    missing = []
    for category in CATEGORIES:
        folder = MODEL_ROOT / category
        glbs = sorted(folder.rglob("*.glb")) if folder.exists() else []
        if not glbs:
            missing.append(category)
        for path in glbs:
            stats, error = mesh_stats(path)
            status = "UNVERIFIED"
            if error:
                status = "ERROR"
            elif stats:
                if stats["triangles"] < PROTOTYPE_TRIANGLES:
                    status = "PROTOTYPE_ONLY"
                elif stats["triangles"] < PRODUCTION_CANDIDATE_TRIANGLES:
                    status = "REVIEW_REQUIRED"
                else:
                    status = "PRODUCTION_CANDIDATE_NOT_APPROVED"
            rows.append({
                "category": category,
                "path": str(path.relative_to(ROOT)),
                "bytes": path.stat().st_size,
                "status": status,
                **(stats or {}),
                **({"error": error} if error else {})
            })

    by_status = {}
    for row in rows:
        by_status[row["status"]] = by_status.get(row["status"], 0) + 1

    result = {
        "schema": "wise-city-asset-quality-gate-v1",
        "project": ROOT.name,
        "note": "Triangle count is only a coarse screening metric. It cannot prove realism, topology quality, UV quality, animation, or in-engine appearance.",
        "thresholds": {
            "prototype_only_below_triangles": PROTOTYPE_TRIANGLES,
            "review_required_below_triangles": PRODUCTION_CANDIDATE_TRIANGLES,
            "production_candidate_still_requires": [
                "human visual review from multiple angles",
                "UV and PBR texture inspection",
                "collision and scale validation",
                "Godot import and in-engine lighting test",
                "mobile performance test",
                "license/provenance verification"
            ]
        },
        "missing_categories": missing,
        "status_counts": by_status,
        "assets": rows
    }
    out = ROOT / "test-results" / "asset_quality_gate.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Assets scanned: {len(rows)}")
    print("Status counts:", json.dumps(by_status, ensure_ascii=False))
    print("Missing model categories:", ", ".join(missing) if missing else "none")
    print(f"Report: {out}")
    # Exit non-zero when a category is missing or any model is only a prototype.
    if missing or by_status.get("PROTOTYPE_ONLY", 0) or by_status.get("ERROR", 0):
        return 2
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
