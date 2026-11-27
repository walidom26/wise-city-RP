# V27.1.3 — Asset Quality Gate

- Added `tools/asset_quality_gate.py` to inventory GLB models and flag low-detail prototypes.
- Added `test-results/asset_quality_gate.json` with the measured inventory.
- Added `docs/AUDIT_V27.1.3_ASSET_QUALITY_AR.md`.
- Existing vehicle, integrity, and V20 static tests still pass.
- The new quality gate intentionally fails because 27 assets are prototype-only and character/clothing/interior categories are missing.
- No claim of OneState-level visual quality, Godot runtime validation, or Android APK readiness.
