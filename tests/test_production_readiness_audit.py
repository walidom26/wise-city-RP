import json, subprocess, sys, unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
class ProductionAuditTests(unittest.TestCase):
 def test_audit_is_honest_and_reproducible(self):
  subprocess.run([sys.executable, str(ROOT/"tools/production_readiness_audit.py")], check=True)
  d=json.loads((ROOT/"docs/PRODUCTION_READINESS_AUDIT_V27.5_AR.json").read_text(encoding="utf-8"))
  self.assertEqual(d["release_decision"], "NOT_PRODUCTION_READY")
  self.assertEqual(d["summary"]["vehicle_glb_count"], 25)
  self.assertEqual(d["summary"]["character_glb_count"], 2)
  self.assertEqual(d["summary"]["clothing_glb_count"], 0)
  self.assertGreaterEqual(len(d["production_blockers"]), 5)
if __name__ == "__main__": unittest.main()
