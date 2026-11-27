#!/usr/bin/env python3
"""Static release gate for V35 police unit/uniform assignment wiring."""
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]

class V35PoliceTeamAssignment(unittest.TestCase):
    def test_client_registry_accepts_server_assigned_specialist_units(self):
        source = (ROOT / "scripts/systems/police_uniform_registry.gd").read_text(encoding="utf-8")
        for token in ['"fto"', '"swat"', '"ufs"', '"light_green"', '"green"']:
            with self.subTest(token=token):
                self.assertIn(token, source)
        self.assertIn('if safe_rank > 0 and safe_rank <= 8: return "patrol"', source)
        self.assertIn('"general", "":', source)

    def test_visual_cache_key_includes_assignment_and_leadership(self):
        source = (ROOT / "scripts/character_visual.gd").read_text(encoding="utf-8")
        self.assertIn('uniform.unit_id', source)
        self.assertIn('leadership_role.strip_edges().to_lower()', source)

    def test_backend_allows_and_validates_specialist_units(self):
        source = (ROOT / "backend/app/factions_v27.py").read_text(encoding="utf-8")
        self.assertIn('"fto","swat","ufs"', source)
        self.assertIn('"fto": {5, 6}', source)
        self.assertIn('"swat": {7, 8}', source)
        self.assertIn('"ufs": {9}', source)
        self.assertIn('رتبة العضو لا تسمح بالتعيين في هذه الوحدة', source)

    def test_membership_returns_authoritative_unit_and_client_normalizes_rank(self):
        backend = (ROOT / "backend/app/main.py").read_text(encoding="utf-8")
        client = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
        self.assertIn('"unit_id":unit.unit_id if unit else "general"', backend)
        self.assertIn('int(payload.get("rank", 1)) - 1', client)
        self.assertIn('GameCore.profile.police_unit = str(payload.get("unit_id", "general"))', client)

if __name__ == "__main__":
    unittest.main(verbosity=2)
