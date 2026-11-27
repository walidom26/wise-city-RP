"""Integration gate for approved faction leave and civilian appearance locking."""
import os, tempfile, time
from pathlib import Path
_tmp = tempfile.TemporaryDirectory()
os.environ["DATABASE_URL"] = "sqlite:///" + str(Path(_tmp.name) / "leave.db")
os.environ["JWT_SECRET"] = "test-only-v36-faction-leave-secret-000000000000"
from fastapi.testclient import TestClient
from sqlalchemy import select
from app.main import app, SessionLocal, Account, FactionMembership, CharacterAppearance, FactionLeave

client = TestClient(app)
def register(email, name):
    r = client.post("/auth/register", json={"email": email, "password": "StrongPass!12345", "display_name": name})
    assert r.status_code == 200, r.text
    return {"Authorization": "Bearer " + r.json()["access_token"]}

member_h = register("member-v36@rp.test", "Member")
leader_h = register("leader-v36@rp.test", "Leader")
with SessionLocal() as db:
    member = db.scalar(select(Account).where(Account.email == "member-v36@rp.test"))
    leader = db.scalar(select(Account).where(Account.email == "leader-v36@rp.test"))
    db.add_all([
        FactionMembership(account_id=member.id, faction_id="police", rank=2, on_duty=False),
        FactionMembership(account_id=leader.id, faction_id="police", rank=12, on_duty=False),
        CharacterAppearance(account_id=member.id, outfit_json='{"top":"official_police","bottom":"uniform_trousers"}')
    ])
    db.commit()

# Civilian customization is forbidden outside approved leave.
assert client.put("/character/appearance", headers=member_h, json={
    "gender":"male", "skin_tone":"medium", "hair_style":"short", "hair_color":"black",
    "outfit":{"top":"civilian_hoodie"}
}).status_code == 403

r = client.post("/factions/leave/request", headers=member_h,
    json={"reason":"إجازة شخصية معتمدة للاختبار", "duration_hours": 24})
assert r.status_code == 200, r.text
leave_id = r.json()["leave_id"]
assert client.get("/factions/leave/pending", headers=member_h).status_code == 403
assert client.post(f"/factions/leave/{leave_id}/review", headers=leader_h,
    json={"decision":"approve"}).status_code == 200
status = client.get("/factions/membership", headers=member_h)
assert status.status_code == 200 and status.json()["on_leave"] is True

# Civilian look is editable only during approved leave.
r = client.put("/character/appearance", headers=member_h, json={
    "gender":"male", "skin_tone":"medium", "hair_style":"curly", "hair_color":"brown",
    "outfit":{"top":"civilian_hoodie", "bottom":"jeans"}
})
assert r.status_code == 200, r.text
# A member cannot clock in before leave expires.
assert client.post("/factions/duty", headers=member_h).status_code == 403

# Force expiry and verify the official appearance snapshot is restored server-side.
with SessionLocal() as db:
    leave = db.get(FactionLeave, leave_id)
    leave.ends_at = int(time.time()) - 1
    db.commit()
assert client.get("/factions/leave", headers=member_h).json()["status"] == "ended"
with SessionLocal() as db:
    member = db.scalar(select(Account).where(Account.email == "member-v36@rp.test"))
    appearance = db.get(CharacterAppearance, member.id)
    assert appearance.outfit_json == '{"top": "official_police", "bottom": "uniform_trousers"}'
membership_after = client.get("/factions/membership", headers=member_h).json()
assert membership_after["on_leave"] is False and membership_after["on_duty"] is True
assert client.put("/character/appearance", headers=member_h, json={
    "gender":"male", "skin_tone":"medium", "hair_style":"short", "hair_color":"black",
    "outfit":{"top":"civilian_hoodie"}
}).status_code == 403
# Client exposes the same workflow through typed API bridge methods.
client_api = (Path(__file__).resolve().parents[1] / "scripts/systems/api_client.gd").read_text(encoding="utf-8")
for token in ["request_faction_leave", "fetch_faction_leave_status", "fetch_pending_faction_leaves", "review_faction_leave"]:
    assert token in client_api, token
main_script = (Path(__file__).resolve().parents[1] / "scripts/main.gd").read_text(encoding="utf-8")
assert 'payload.get("on_leave", false)' in main_script
for token in ["_show_faction_leave_requests", "إرسال طلب إجازة للقيادة", "طلبات الإجازة المعلقة (للقيادة)"]:
    assert token in main_script, token
print("PASS: faction leave request, command approval, leave-only civilian customization, duty lock, timed expiry, official outfit restoration and Godot API bridge")
