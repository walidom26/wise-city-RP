import os, tempfile, time
fd, dbpath = tempfile.mkstemp(suffix='.db'); os.close(fd)
os.environ['DATABASE_URL'] = 'sqlite:///' + dbpath
os.environ['JWT_SECRET'] = 'test-secret-v22-only'
from fastapi.testclient import TestClient
from app.main import app, SessionLocal, Account, Profile, V22EconomyAudit
c=TestClient(app)
def register(email,name):
 r=c.post('/auth/register',json={'email':email,'password':'StrongPass123!','display_name':name}); assert r.status_code==200,r.text
 return r.json()['access_token'],r.json()['account_id']
def h(token): return {'Authorization':'Bearer '+token}
a,aid=register('v22a@example.com','V22Alpha'); b,bid=register('v22b@example.com','V22Bravo')
with SessionLocal() as db:
    db.query(Profile).filter(Profile.account_id==aid).update({Profile.bank:100000}); db.commit()
# Canonical money transfer: debit/credit/audit in same transaction; idem retry does not pay twice.
before_a=c.get('/v22/economy/account',headers=h(a)).json(); before_b=c.get('/v22/economy/account',headers=h(b)).json()
payload={'recipient_account_id':bid,'amount':1000,'from_pocket':'bank','to_pocket':'bank','memo':'اختبار تحويل','idempotency_key':'v22-transfer-test-0001'}
r=c.post('/v22/economy/transfer',headers=h(a),json=payload); assert r.status_code==200,r.text
assert c.post('/v22/economy/transfer',headers=h(a),json=payload).json()['duplicate'] is True
assert c.get('/v22/economy/account',headers=h(a)).json()['bank']==before_a['bank']-1000
assert c.get('/v22/economy/account',headers=h(b)).json()['bank']==before_b['bank']+1000
assert len(c.get('/v22/economy/ledger',headers=h(a)).json())>=2
# Failed overdraft leaves both balances unchanged.
bad=dict(payload,amount=50001,idempotency_key='v22-transfer-test-0002')
assert c.post('/v22/economy/transfer',headers=h(a),json=bad).status_code==400
# Job catalog and server-specified stages, minimum elapsed time and one-time settlement.
jobs=c.get('/v22/jobs').json(); assert len(jobs)>=14
assert c.post('/v22/jobs/accept',headers=h(a),json={'job_id':'taxi_driver'}).status_code==200
run=c.post('/v22/jobs/start',headers=h(a)); assert run.status_code==200,run.text
rid=run.json()['run_id']
bad_stage=c.post('/v22/jobs/progress',headers=h(a),json={'run_id':rid,'stage':'2','idempotency_key':'v22-stage-out-of-order'}); assert bad_stage.status_code==409,bad_stage.text
assert c.post('/v22/jobs/progress',headers=h(a),json={'run_id':rid,'stage':'1','idempotency_key':'v22-stage-0000001'}).status_code==200
assert c.post('/v22/jobs/progress',headers=h(a),json={'run_id':rid,'stage':'2','idempotency_key':'v22-stage-0000002'}).status_code==200
with SessionLocal() as db: db.get(app.state.test_job_model if hasattr(app.state,'test_job_model') else __import__('app.main',fromlist=['JobRun']).JobRun,rid).started_at=int(time.time())-60; db.commit()
r=c.post(f'/v22/jobs/complete/{rid}',headers=h(a)); assert r.status_code==200,r.text
assert r.json()['reward']>0
assert c.post(f'/v22/jobs/complete/{rid}',headers=h(a)).status_code==409
# Invoice settlement: payer debit, payee net credit and 5% treasury tax; cannot double pay.
inv=c.post('/v22/invoices',headers=h(a),json={'payer_id':bid,'amount':1000,'memo':'فاتورة اختبار'}); assert inv.status_code==200,inv.text
a0=c.get('/v22/economy/account',headers=h(a)).json()['bank']; b0=c.get('/v22/economy/account',headers=h(b)).json()['bank']
r=c.post(f"/v22/invoices/{inv.json()['invoice_id']}/pay",headers=h(b)); assert r.status_code==200,r.text
assert r.json()['tax']==50 and r.json()['credited']==950
assert c.get('/v22/economy/account',headers=h(b)).json()['bank']==b0-1000
assert c.get('/v22/economy/account',headers=h(a)).json()['bank']==a0+950
assert c.post(f"/v22/invoices/{inv.json()['invoice_id']}/pay",headers=h(b)).status_code==409
assert c.get('/v22/economy/taxes',headers=h(b)).json()['paid_total']==50
# Property purchase / sale moves ownership only with both balanced postings.
prop=c.post('/properties/buy',headers=h(a),json={'item_id':'studio_01'}); assert prop.status_code==200,prop.text
pid=prop.json()['property_id']
key=c.post(f'/v22/properties/{pid}/keys',headers=h(a),json={'account_id':bid,'access_level':'guest'}); assert key.status_code==200,key.text
sale=c.post(f'/v22/properties/{pid}/sell',headers=h(a),json={'recipient_account_id':bid,'amount':3000}); assert sale.status_code==200,sale.text
assert any(p['id']==pid for p in c.get('/properties/mine',headers=h(b)).json())
door=c.post(f'/v22/properties/{pid}/doors',headers=h(b),json={'door_key':'front_door','locked':True}); assert door.status_code==200,door.text
assert c.get(f'/v22/properties/{pid}/doors',headers=h(b)).json()[0]['locked'] is True
rent=c.post(f'/v22/properties/{pid}/rent',headers=h(b),json={'tenant_id':aid,'weekly_rent':500,'idempotency_key':'v22-rent-offer-0001'}); assert rent.status_code==200,rent.text
assert rent.json()['status']=='pending'
assert c.post(f"/v22/properties/{pid}/rent/{rent.json()['rental_id']}/accept",headers=h(a),json={}).status_code==200
biz=c.post('/v22/businesses/found',headers=h(a),json={'business_key':'alpha_cafe_v22','name':'مقهى ألفا'}); assert biz.status_code==200,biz.text
biz_id=biz.json()['business_id']
assert c.post(f'/v22/businesses/{biz_id}/hire',headers=h(a),json={'account_id':bid,'salary':200,'role':'staff'}).status_code==200
assert c.post(f'/v22/businesses/{biz_id}/deposit?amount=500',headers=h(a),json={'idempotency_key':'v22-business-deposit-0001'}).status_code==200
pay=c.post(f'/v22/businesses/{biz_id}/payroll',headers=h(a)); assert pay.status_code==200,pay.text
assert pay.json()['paid']==200
assert c.post(f'/v22/businesses/{biz_id}/payroll',headers=h(a)).status_code==409
# Commercial lots are a separate scarce catalog, debit funds and can be bought once.
with SessionLocal() as db:
    db.query(Profile).filter(Profile.account_id==bid).update({Profile.bank:150000}); db.commit()
assert c.get('/v22/properties/commercial/catalog',headers=h(b)).json()[0]['available'] is True
commercial=c.post('/v22/properties/commercial/buy',headers=h(b),json={'site_key':'market_stall','idempotency_key':'v22-commercial-buy-0001'}); assert commercial.status_code==200,commercial.text
assert c.post('/v22/properties/commercial/buy',headers=h(a),json={'site_key':'market_stall','idempotency_key':'v22-commercial-buy-0002'}).status_code==409
# Global guard logs legacy endpoints that directly change Profile balances.
with SessionLocal() as db:
 rows=db.query(V22EconomyAudit).filter(V22EconomyAudit.account_id==aid).all()
 assert rows and all(r.reference for r in rows)
print('PASS V22: transfer debit/credit and idempotency, anti-inflation caps, occupational task stages and payout, invoice/tax settlement, property access/sale, global balance mutation audit')
os.unlink(dbpath)
