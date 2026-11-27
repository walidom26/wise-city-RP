#!/usr/bin/env python3
"""V34 release-gate checks. Static checks only; Godot runtime is a separate gate."""
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class V35InheritedReleaseGate(unittest.TestCase):
    def test_project_metadata_no_longer_claims_v28(self):
        text = (ROOT / "project.godot").read_text(encoding="utf-8")
        self.assertIn('config/name="WISE CITY RP"', text)
        self.assertIn("WISE CITY RP V47", text)
        self.assertIn("four independent factions", text)
        self.assertIn('run/main_scene="res://scenes/main.tscn"', text)

    def test_character_models_are_included(self):
        paths = [
            "assets/models/characters/wise_realistic_citizen_rigged.glb",
            "assets/models/characters/wise_realistic_citizen.glb",
            "assets/models/player_humanoid.glb",
            "assets/models/wise_city_patrol_officer_rigged.glb",
            "assets/models/wise_city_patrol_officer_generated.glb",
        ]
        for rel in paths:
            with self.subTest(asset=rel):
                p = ROOT / rel
                self.assertTrue(p.is_file())
                self.assertGreater(p.stat().st_size, 100_000)
                self.assertEqual(p.read_bytes()[:4], b"glTF")

    def test_existing_character_and_uniform_integration_files_exist(self):
        for rel in [
            "scripts/character_visual.gd",
            "scripts/systems/police_uniform_registry.gd",
            "scenes/police_uniform_preview.tscn",
            "tests/test_police_uniform_runtime.gd",
            "tests/test_police_uniform_runtime.tscn",
        ]:
            with self.subTest(path=rel):
                self.assertTrue((ROOT / rel).is_file())

    def test_vehicle_catalog_and_manifest_agree(self):
        manifest = json.loads((ROOT / "assets/models/vehicles/vehicle_asset_manifest.json").read_text())
        catalog = json.loads((ROOT / "data/vehicles_catalog.json").read_text())
        self.assertEqual(manifest["count"], 25)
        self.assertEqual({x["id"] for x in manifest["vehicles"]},
                         {x["id"] for x in catalog["models"]})

    def test_no_civil_protection_faction(self):
        world = json.loads((ROOT / "data/world_catalog.json").read_text())
        ids = {str(x.get("id")) for x in world.get("factions", [])}
        self.assertNotIn("civil_protection", ids)
        self.assertIn("police", ids)
        self.assertIn("republican_guard", ids)

if __name__ == "__main__":
    unittest.main(verbosity=2)
