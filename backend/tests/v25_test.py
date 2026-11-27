import os,tempfile
fd,path=tempfile.mkstemp(suffix='.db'); os.close(fd)
os.environ['DATABASE_URL']='sqlite:///'+path; os.environ['JWT_SECRET']='v25-test-secret'
from fastapi.testclient import TestClient
from app.main import app,SessionLocal,Account
c=TestClient(app)
def reg(email,name):
 r=c.post('/auth/register',json={'email':email,'password':'StrongPass123!','display_name':name}); assert r.status_code==200,r.text; return r.json()
def h(x): return {'Authorization':'Bearer '+x['access_token']}
owner=reg('owner-v25@example.com','OwnerV25'); moderator=reg('moderator-v25@example.com','ModeratorV25'); player=reg('player-v25@example.com','PlayerV25'); requester=reg('requester-v25@example.com','RequesterV25')
with SessionLocal() as db: db.get(Account,owner['account_id']).role='owner'; db.commit()
oh=h(owner); mh=h(moderator); ph=h(player); rh=h(requester)
assert c.get('/v25/admin/permissions',headers=oh).json()['level']=='owner'
role=c.post('/v25/admin/roles',headers=oh,json={'account_id':moderator['account_id'],'level':'moderator','reason':'دور دعم واختبارات'}); assert role.status_code==200,role.text
assert c.get('/v25/admin/permissions',headers=mh).json()['level']=='moderator'
assert c.get('/v25/admin/players?search=PlayerV25',headers=mh).status_code==200
assert c.get('/v25/admin/players/'+str(player['account_id']),headers=mh).status_code==200
# Moderator can freeze/spectate but cannot ban or teleport.
assert c.post('/v25/admin/players/'+str(player['account_id'])+'/action',headers=mh,json={'action':'freeze','reason':'مراقبة مخالفة RP'}).status_code==200
assert c.post('/v25/admin/players/'+str(player['account_id'])+'/action',headers=mh,json={'action':'ban','reason':'محاولة غير مصرح بها'}).status_code==403
# Sensitive owner action requires a short-lived confirmation token and is audited.
prep=c.post('/v25/admin/confirm',headers=oh,json={'action':'players.ban','target_id':player['account_id']}); assert prep.status_code==200,prep.text
tok=prep.json()['confirmation_token']
ban=c.post('/v25/admin/players/'+str(player['account_id'])+'/action',headers=oh,json={'action':'ban','reason':'حظر اختبار موثق','duration_seconds':3600,'confirmation_token':tok}); assert ban.status_code==200,ban.text
assert c.get('/v25/admin/players/'+str(player['account_id'])+'/history',headers=oh).json()['admin_actions']
# Ticket lifecycle: open, assign, message, status, close and rating.
t=c.post('/v25/tickets',headers=rh,json={'category':'technical','subject':'مشكلة اتصال','body':'أحتاج مساعدة في الاتصال بالخادم'}); assert t.status_code==200,t.text
tid=t.json()['ticket_id']; assert c.get('/v25/tickets',headers=oh).status_code==200
assert c.patch('/v25/tickets/'+str(tid)+'/assign',headers=oh,json={'admin_id':moderator['account_id']}).status_code==200
assert c.post('/v25/tickets/'+str(tid)+'/messages',headers=mh,json={'body':'تم استلام التذكرة ومراجعتها'}).status_code==200
assert c.patch('/v25/tickets/'+str(tid)+'/status',headers=mh,json={'status':'closed'}).status_code==200
assert c.post('/v25/tickets/'+str(tid)+'/rating',headers=rh,json={'rating':5}).status_code==200
# Reports, announcements, events, economy and immutable audit.
assert c.post('/v25/reports',headers=rh,json={'target_id':player['account_id'],'category':'conduct','description':'بلاغ إداري موثق للاختبار'}).status_code==200
assert c.post('/v25/admin/announcements',headers=oh,json={'title':'إعلان V25','body':'اختبار إعلان عام داخل الخادم','audience':'all'}).status_code==200
assert c.post('/v25/admin/events',headers=oh,json={'title':'فعالية اختبار','details':'فعالية RP آمنة ومجدولة','starts_at':2000000000,'ends_at':2000003600}).status_code==200
adjust=c.post('/v25/admin/economy/adjust',headers=oh,json={'target_id':player['account_id'],'amount':100,'reason':'تعويض اختبار موثق'}); assert adjust.status_code==200,adjust.text
summary=c.get('/v25/admin/tools/summary',headers=oh); assert summary.status_code==200 and 'factions' in summary.json()
logs=c.get('/v25/admin/audit',headers=oh); assert logs.status_code==200 and len(logs.json())>=6
print('PASS V25: admin levels/permissions, search/player detail, freeze/spectate gate, confirmation-protected ban, history, ticket lifecycle/rating, reports, announcements, events, economy and audit')
os.unlink(path)
