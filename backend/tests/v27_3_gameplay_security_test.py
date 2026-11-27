"""V27.3 regression: hunger/thirst cannot be restored by client-supplied deltas."""
import os, tempfile
from pathlib import Path
from fastapi.testclient import TestClient

_tmp = tempfile.TemporaryDirectory()
os.environ["DATABASE_URL"] = "sqlite:///" + str(Path(_tmp.name) / "v27_3_needs.db")
os.environ["JWT_SECRET"] = "test-only-secret-for-v27-3-gameplay-security-000000000"
os.environ["APP_ENV"] = "test"
from app.main import app

client = TestClient(app)
reg = client.post("/auth/register", json={"email":"needs@example.test","password":"secure-password-123","display_name":"NeedsTester"})
assert reg.status_code == 200, reg.text
token = reg.json()["access_token"]
h = {"Authorization":"Bearer "+token}

# Initial state is full. A client cannot grant itself food or water through the update API.
for payload in ({"hunger_delta":100}, {"thirst_delta":100}, {"hunger_delta":100,"thirst_delta":100}):
    response = client.post("/needs/update", headers=h, json=payload)
    assert response.status_code == 422, (payload, response.status_code, response.text)

# Client-reported exertion can only reduce needs; server inventory use is the restoration path.
response = client.post("/needs/update", headers=h, json={"hunger_delta":-20,"thirst_delta":-30})
assert response.status_code == 200, response.text
state = client.get("/needs", headers=h).json()
assert state["hunger"] <= 80 and state["thirst"] <= 70, state

# Server-validated item consumption restores needs, and consumes an owned inventory item.
from app.main import SessionLocal, PlayerItem
with SessionLocal() as db:
    db.add(PlayerItem(account_id=1,item_id="water",quantity=1))
    db.commit()
response = client.post("/inventory/use", headers=h, json={"item_id":"water"})
assert response.status_code == 200, response.text
assert response.json()["thirst"] > state["thirst"], response.json()
print("PASS: client cannot mint hunger/thirst restoration; exertion decreases needs; inventory consumption restores needs")
