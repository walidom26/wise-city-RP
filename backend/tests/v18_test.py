import os, tempfile
fd, dbpath = tempfile.mkstemp(suffix='.db'); os.close(fd)
os.environ['DATABASE_URL'] = 'sqlite:///' + dbpath
os.environ['JWT_SECRET'] = 'test-secret-v18-only'
from fastapi.testclient import TestClient
from app.main import app, SessionLocal, Account, WorldZone, PlayerState, ZoneSecurityLog
c=TestClient(app)
def register(email,name):
 r=c.post('/auth/register',json={'email':email,'password':'StrongPass123!','display_name':name}); assert r.status_code==200,r.text
 return r.json()['access_token'],r.json()['account_id']
def h(token): return {'Authorization':'Bearer '+token}
a,aid=register('zonea@example.com','ZoneA'); b,bid=register('zoneb@example.com','ZoneB'); adm,adid=register('zoneadmin@example.com','ZoneAdmin')
with SessionLocal() as db: db.get(Account,adid).role='owner'; db.commit()
# Admin defines safe/public/red zones; player cannot create or mutate zones.
assert c.post('/admin/world-zones',headers=h(a),json={'zone_key':'city_safe','display_name':'مركز المدينة الآمن','zone_type':'safe','x':0,'y':0,'z':0,'radius':100}).status_code==403
safe=c.post('/admin/world-zones',headers=h(adm),json={'zone_key':'city_safe','display_name':'مركز المدينة الآمن','zone_type':'safe','x':0,'y':0,'z':0,'radius':100}); assert safe.status_code==200,safe.text
red=c.post('/admin/world-zones',headers=h(adm),json={'zone_key':'old_harbor_red','display_name':'الميناء القديم','zone_type':'red','x':500,'y':0,'z':500,'radius':100}); assert red.status_code==200,red.text
# Save authoritative server-side state; no coordinates are accepted by combat authorize.
for token in (a,b): assert c.put('/player/position',headers=h(token),json={'x':0,'y':0,'z':0,'heading':0}).status_code==200
assert c.post('/combat/authorize',headers=h(a),json={'target_account_id':bid}).status_code==403
for token in (a,b): assert c.put('/player/position',headers=h(token),json={'x':500,'y':0,'z':500,'heading':0}).status_code==200
r=c.post('/combat/authorize',headers=h(a),json={'target_account_id':bid}); assert r.status_code==200,r.text
assert c.get('/world-zones/me',headers=h(a)).json()['combat_allowed'] is True
# Mixed-zone target is blocked.
assert c.put('/player/position',headers=h(b),json={'x':0,'y':0,'z':0,'heading':0}).status_code==200
assert c.post('/combat/authorize',headers=h(a),json={'target_account_id':bid}).status_code==403
assert len(c.get('/admin/world-zones/security-log',headers=h(adm)).json()) >= 3
assert len(c.get('/world-zones').json()['zones'])==2
print('PASS: V18 zone CRUD authorization, safe-zone denial, same-red-zone PvP allow, mixed-zone denial and security audit')
os.unlink(dbpath)
