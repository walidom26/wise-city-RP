import os, tempfile
from pathlib import Path
_tmp = tempfile.TemporaryDirectory()
os.environ['DATABASE_URL'] = 'sqlite:///' + str(Path(_tmp.name) / 'duty.db')
os.environ['JWT_SECRET'] = 'test-only-faction-duty-secret-000000000000000000'
from fastapi.testclient import TestClient
from sqlalchemy import select
from app.main import app, SessionLocal, Account, FactionMembership
client = TestClient(app)
r = client.post('/auth/register', json={'email':'duty-v279@test.invalid','password':'DutyPass!123','display_name':'DutyTester'})
assert r.status_code == 200, r.text
h = {'Authorization':'Bearer ' + r.json()['access_token']}
with SessionLocal() as db:
    a = db.scalar(select(Account).where(Account.email=='duty-v279@test.invalid'))
    db.add(FactionMembership(account_id=a.id, faction_id='police', rank=2, on_duty=False))
    db.commit()
assert client.get('/v27/factions/duty/status', headers=h).json()['on_duty'] is False
start = client.post('/v27/factions/duty/start', headers=h)
assert start.status_code == 200, start.text
assert start.json()['on_duty'] is True
assert client.post('/v27/factions/duty/start', headers=h).status_code == 409
status = client.get('/v27/factions/duty/status', headers=h)
assert status.status_code == 200 and status.json()['started_at'] is not None
end = client.post('/v27/factions/duty/end', headers=h)
assert end.status_code == 200 and end.json()['on_duty'] is False
assert client.post('/v27/factions/duty/end', headers=h).status_code == 409
print('PASS: duty start/status/end persists attendance, duplicate start/end rejected')
