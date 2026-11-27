import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "backend"))

from app.main import official_uniform_payload  # noqa: E402


def test_four_factions_have_distinct_uniform_ids():
    payloads = [
        official_uniform_payload("police", 5, "fto", "trainer", "training", True, False),
        official_uniform_payload("army", 5, "infantry", "field_team", "field", True, False),
        official_uniform_payload("ems", 2, "ambulance", "paramedic", "ambulance", True, False),
        official_uniform_payload("republican_guard", 10, "ceremonial", "state_ceremony", "ceremonial", True, False),
    ]
    assert all(row["official"] for row in payloads)
    assert len({row["id"] for row in payloads}) == 4
    assert payloads[1]["assignment"] == "field_team"
    assert payloads[3]["mission_profile"] == "ceremonial"


def test_duty_and_leave_are_authoritative_uniform_gates():
    off_duty = official_uniform_payload("army", 5, "infantry", on_duty=False)
    on_leave = official_uniform_payload("army", 5, "infantry", on_duty=True, on_leave=True)
    assert off_duty["id"] == "civilian" and not off_duty["official"]
    assert on_leave["id"] == "civilian" and not on_leave["official"] and on_leave["on_leave"]


def test_unknown_unit_is_still_namespaced_to_faction():
    row = official_uniform_payload("ems", 3, "unknown_unit", on_duty=True)
    assert row["official"]
    assert row["id"].startswith("ems:unknown_unit:")
