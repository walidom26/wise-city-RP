#!/usr/bin/env python3
"""Structural validation for the original WISE CITY RP vehicle GLB pack."""
import ast, hashlib, json, unittest
from pathlib import Path
import trimesh

ROOT=Path(__file__).resolve().parents[1]
class VehicleAssetTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest=json.loads((ROOT/'assets/models/vehicles/vehicle_asset_manifest.json').read_text())
        cls.records=cls.manifest['vehicles']
    def test_exactly_25_models(self):
        self.assertEqual(self.manifest['count'],25)
        self.assertEqual(len(self.records),25)
    def test_unique_ids_and_paths(self):
        ids=[r['id'] for r in self.records]
        paths=[r['path'] for r in self.records]
        self.assertEqual(len(ids),len(set(ids)))
        self.assertEqual(len(paths),len(set(paths)))
    def test_all_glbs_exist_and_parse(self):
        for r in self.records:
            p=ROOT/r['path'].replace('res://','')
            self.assertTrue(p.is_file(),r['id'])
            scene=trimesh.load(p,force='scene')
            self.assertGreater(len(scene.geometry),5,r['id'])
            self.assertGreater(sum(len(g.faces) for g in scene.geometry.values()),300,r['id'])
    def test_sedan_silhouettes_are_distinct(self):
        ids=['compact_sedan','family_sedan','luxury_sedan','police_sedan','taxi_sedan','electric_sedan']
        rec={r['id']:r for r in self.records}
        dims=[tuple(round(float(v),2) for v in rec[i]['dimensions_m']) for i in ids]
        self.assertGreaterEqual(len(set(dims)),5)
    def test_faction_fleet_assets_exist(self):
        faction_ids={'police_sedan','police_suv','swat_van','army_transport','army_suv','guard_suv','guard_armored','ems_van','fire_engine','mechanic_tow','taxi_minivan'}
        found={r['id'] for r in self.records}
        self.assertTrue(faction_ids.issubset(found))
    def test_original_asset_license_is_documented(self):
        for r in self.records:
            self.assertIn('Original WISE CITY RP',r['license'])

    def test_matches_backend_vehicle_catalog(self):
        source=(ROOT/'backend/app/main.py').read_text(encoding='utf-8')
        tree=ast.parse(source)
        values={}
        for node in tree.body:
            if isinstance(node,ast.Assign) and len(node.targets)==1 and isinstance(node.targets[0],ast.Name) and node.targets[0].id in ('VEHICLE_CATALOG','FACTION_FLEET'):
                values[node.targets[0].id]=ast.literal_eval(node.value)
        self.assertIn('VEHICLE_CATALOG',values)
        self.assertEqual(set(values['VEHICLE_CATALOG']),{r['id'] for r in self.records})
        fleet_ids={model_id for models in values['FACTION_FLEET'].values() for model_id in models}
        self.assertTrue(fleet_ids.issubset({r['id'] for r in self.records}))

    def test_matches_client_purchase_catalog(self):
        catalog=json.loads((ROOT/'data/vehicles_catalog.json').read_text(encoding='utf-8'))
        self.assertEqual({m['id'] for m in catalog['models']},{r['id'] for r in self.records})

    def test_files_have_distinct_hashes(self):
        hashes=[]
        for r in self.records:
            p=ROOT/r['path'].replace('res://','')
            hashes.append(hashlib.sha256(p.read_bytes()).hexdigest())
        self.assertEqual(len(hashes),len(set(hashes)))

if __name__=='__main__': unittest.main(verbosity=2)
