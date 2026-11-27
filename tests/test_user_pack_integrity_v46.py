import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACK = ROOT / "assets/models/user_pack"

class UserPackIntegrityV46Tests(unittest.TestCase):
    def test_catalog_has_78_existing_glb_assets_and_license_files(self):
        catalog = json.loads((PACK / "USER_ASSET_CATALOG.json").read_text(encoding="utf-8"))
        self.assertEqual(catalog["count"], 78)
        self.assertEqual(len(catalog["assets"]), 78)
        for item in catalog["assets"]:
            model = ROOT / item["project_path"].replace("res://", "")
            license_file = ROOT / item["license_path"].replace("res://", "")
            self.assertTrue(model.is_file(), item["project_path"])
            self.assertTrue(license_file.is_file(), item["license_path"])
            self.assertEqual(model.read_bytes()[:4], b"glTF", item["project_path"])

    def test_all_27_user_vehicles_have_license_references(self):
        manifest = json.loads((PACK / "user_vehicle_manifest.json").read_text(encoding="utf-8"))
        self.assertEqual(manifest["count"], 27)
        self.assertEqual(len(manifest["vehicles"]), 27)
        ids = [item["id"] for item in manifest["vehicles"]]
        self.assertEqual(len(ids), len(set(ids)))
        for item in manifest["vehicles"]:
            model = ROOT / item["path"].replace("res://", "")
            license_file = ROOT / item["source_license"].replace("res://", "")
            self.assertTrue(model.is_file(), item["path"])
            self.assertTrue(license_file.is_file(), item["source_license"])

if __name__ == "__main__":
    unittest.main()
