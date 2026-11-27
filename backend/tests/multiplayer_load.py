#!/usr/bin/env python3
"""Local TCP WebSocket load probe for WISE CITY RP V21; not a public-capacity claim."""
import asyncio, json, os, pathlib, socket, statistics, subprocess, sys, tempfile, time, urllib.request
from datetime import datetime, timezone
import httpx, websockets

HERE=pathlib.Path(__file__).resolve().parent
BACKEND=HERE.parent
PORT=int(os.getenv("V21_LOAD_PORT","18765"))
BASE=f"http://127.0.0.1:{PORT}"
WS=f"ws://127.0.0.1:{PORT}"

def proc_stats(pid):
    try:
        stat=pathlib.Path(f"/proc/{pid}/stat").read_text().split()
        cpu=(int(stat[13])+int(stat[14]))/os.sysconf("SC_CLK_TCK")
        status=pathlib.Path(f"/proc/{pid}/status").read_text()
        rss=int(next(x.split()[1] for x in status.splitlines() if x.startswith("VmRSS:")))
        return {"cpu_seconds":cpu,"rss_kib":rss}
    except Exception:return {"cpu_seconds":0.0,"rss_kib":0}

def free_port():
    with socket.socket() as s:s.bind(("127.0.0.1",0)); return s.getsockname()[1]

async def run():
    global PORT,BASE,WS
    PORT=int(os.getenv("V21_LOAD_PORT",str(free_port()))); BASE=f"http://127.0.0.1:{PORT}"; WS=f"ws://127.0.0.1:{PORT}"
    tmp=tempfile.TemporaryDirectory(prefix="wise-v21-load-")
    env=os.environ.copy(); env.update({"DATABASE_URL":"sqlite:///"+str(pathlib.Path(tmp.name)/"load.db"),"JWT_SECRET":"v21-local-load-test-secret-only-not-for-production-0123456789","WORLD_ROOM_CAPACITY":"50","WORLD_MAX_CONNECTIONS":"50","PYTHONPATH":str(BACKEND)})
    # Seed temporary load-test identities directly: this benchmark measures WebSocket
    # fan-out, not the production registration throttle. Never touches project data.
    os.environ.update(env)
    if str(BACKEND) not in sys.path: sys.path.insert(0,str(BACKEND))
    from app.main import Account, Profile, SessionLocal, hash_password, make_token
    tokens=[]; account_ids=[]
    with SessionLocal() as db:
        for i in range(50):
            account=Account(email=f"load_{i}@test.invalid",password_hash=hash_password("LoadTestPass!234"))
            db.add(account); db.flush()
            db.add(Profile(account_id=account.id,display_name=f"Load-{i}"))
            account_ids.append(int(account.id)); tokens.append(make_token(int(account.id)))
        db.commit()
    log=open(pathlib.Path(tmp.name)/"uvicorn.log","w")
    server=subprocess.Popen([sys.executable,"-m","uvicorn","app.main:app","--host","127.0.0.1","--port",str(PORT),"--log-level","warning"],cwd=BACKEND,env=env,stdout=log,stderr=subprocess.STDOUT)
    report={"created_utc":datetime.now(timezone.utc).isoformat(),"target":"local TCP loopback; uvicorn single process; SQLite temporary database","stages":[],"server_config":{"room_capacity_limit":50,"connection_limit":50,"packet_limit_bytes":4096,"pose_interest_radius_m":180,"send_timeout_seconds":0.5},"limitations":["Not a public/WSS/network deployment test","Single local process and temporary SQLite only","Position is bounded and validated but still client-originated; this is not server-simulated physics","No vehicle/combat/voice gameplay traffic is generated"]}
    try:
        for _ in range(100):
            if server.poll() is not None: raise RuntimeError("uvicorn exited: "+pathlib.Path(tmp.name,"uvicorn.log").read_text())
            try:
                with urllib.request.urlopen(BASE+"/health",timeout=.2) as r:
                    if r.status==200:break
            except Exception: pass
            await asyncio.sleep(.1)
        else: raise RuntimeError("uvicorn health timeout")
        async with httpx.AsyncClient(timeout=30) as http:
            for count in (2,10,25,50):
                stage_tokens=tokens[:count]; stage_ids=account_ids[:count]
                room=f"load-{count}"; sockets=[]
                rx_bytes=tx_bytes=0; latencies=[]; ping_ms=None
                try:
                    async def connect(token):
                        ws=await websockets.connect(f"{WS}/ws/world/{room}",additional_headers={"Authorization":"Bearer "+token},open_timeout=10,max_size=8192,ping_interval=None)
                        first={}
                        deadline=time.monotonic()+5
                        while time.monotonic()<deadline:
                            first=json.loads(await asyncio.wait_for(ws.recv(),max(.05,deadline-time.monotonic())))
                            if first.get("type")=="welcome":break
                        if first.get("type")!="welcome" or first.get("protocol")!=22:raise RuntimeError("invalid protocol welcome")
                        return ws,first
                    connected=await asyncio.gather(*(connect(t) for t in stage_tokens))
                    sockets=[entry[0] for entry in connected]
                    # Consume room presence notices already queued during the join burst.
                    await asyncio.sleep(.05)
                    for ws in sockets:
                        while True:
                            try:
                                raw=await asyncio.wait_for(ws.recv(),.003); rx_bytes+=len(raw.encode())
                            except asyncio.TimeoutError:break
                    cpu0=proc_stats(server.pid); wall0=time.perf_counter()
                    for tick in range(10):
                        bodies=[json.dumps({"type":"pose","seq":tick+1,"x":tick*.02,"y":.15,"z":8.0,"heading":tick*2},separators=(",",":")) for _ in sockets]
                        start=time.perf_counter()
                        await asyncio.gather(*(ws.send(body) for ws,body in zip(sockets,bodies)))
                        tx_bytes+=sum(len(body.encode()) for body in bodies)
                        async def receive_fanout(index,ws):
                            seen=set()
                            while len(seen)<count-1:
                                raw=await asyncio.wait_for(ws.recv(),10); rx_bytes_holder[0]+=len(raw.encode()); msg=json.loads(raw)
                                if msg.get("type")=="player_position" and msg.get("seq")==tick+1:
                                    seen.add(int(msg["account_id"]))
                            if seen != set(stage_ids)-{stage_ids[index]}:raise RuntimeError("incomplete or duplicate pose fan-out")
                        rx_bytes_holder=[rx_bytes]
                        await asyncio.gather(*(receive_fanout(i,ws) for i,ws in enumerate(sockets)))
                        rx_bytes=rx_bytes_holder[0]
                        latencies.append((time.perf_counter()-start)*1000)
                        await asyncio.sleep(.055)
                    ping_start=time.perf_counter(); await sockets[0].send(json.dumps({"type":"ping","nonce":"load-ping","sent_ms":time.time()*1000})); tx_bytes+=80
                    while True:
                        raw=await asyncio.wait_for(sockets[0].recv(),5); rx_bytes+=len(raw.encode()); msg=json.loads(raw)
                        if msg.get("type")=="pong":ping_ms=(time.perf_counter()-ping_start)*1000;break
                    teleport=json.dumps({"type":"pose","seq":11,"x":9000.0,"y":.15,"z":8.0,"heading":0},separators=(",",":"))
                    await sockets[0].send(teleport); tx_bytes+=len(teleport.encode())
                    rejected=json.loads(await asyncio.wait_for(sockets[0].recv(),5)); rx_bytes+=len(json.dumps(rejected).encode())
                    if rejected.get("type")!="pose_rejected" or rejected.get("reason")!="movement_envelope":raise RuntimeError("teleport envelope was not rejected")
                    chat=json.dumps({"type":"chat","channel":"general","message":"load-chat-check"},separators=(",",":"))
                    await sockets[0].send(chat); tx_bytes+=len(chat.encode())
                    for ws in sockets:
                        while True:
                            raw=await asyncio.wait_for(ws.recv(),5); rx_bytes+=len(raw.encode()); msg=json.loads(raw)
                            if msg.get("type")=="chat_message":
                                if msg.get("message")!="load-chat-check":raise RuntimeError("unexpected chat payload")
                                break
                    private=json.dumps({"type":"chat","channel":"private","target_account_id":stage_ids[-1],"message":"private-check"},separators=(",",":"))
                    await sockets[0].send(private); tx_bytes+=len(private.encode())
                    for idx in {0,count-1}:
                        while True:
                            raw=await asyncio.wait_for(sockets[idx].recv(),5); rx_bytes+=len(raw.encode()); msg=json.loads(raw)
                            if msg.get("type")=="chat_message":
                                if msg.get("message")!="private-check":raise RuntimeError("unexpected private payload")
                                break
                    await sockets[0].send(json.dumps({"type":"chat","channel":"faction","message":"permission-check"})); tx_bytes+=70
                    denied=json.loads(await asyncio.wait_for(sockets[0].recv(),5)); rx_bytes+=len(json.dumps(denied).encode())
                    if denied.get("type")!="error" or denied.get("code")!="channel_forbidden":raise RuntimeError("unauthorized faction chat was not denied")
                    # Idempotent reconnect behavior: previous socket closes; replacement gets durable last safe position.
                    reconnect_token=stage_tokens[0]
                    await sockets[0].close(); sockets[0]=None
                    await asyncio.sleep(.02)
                    resumed,resumed_welcome=await connect(reconnect_token)
                    if "position" not in resumed_welcome.get("resume",{}):raise RuntimeError("reconnect did not restore saved position")
                    sockets[0]=resumed
                    await resumed.close()
                    sockets[0]=None
                finally:
                    await asyncio.gather(*(ws.close() for ws in sockets if ws is not None),return_exceptions=True)
                wall=time.perf_counter()-wall0; cpu1=proc_stats(server.pid)
                latencies.sort(); p95=latencies[min(len(latencies)-1,int(.95*len(latencies)))]
                stage={"players":count,"status":"PASS","pose_rounds":len(latencies),"poses_from_clients":count*len(latencies),"replicated_pose_deliveries":count*(count-1)*len(latencies),"pose_fanout_round_trip_ms":{"p50":round(statistics.median(latencies),3),"p95":round(p95,3),"max":round(max(latencies),3)},"ping_echo_ms":round(ping_ms,3),"wire_bytes_observed_by_harness":{"sent":tx_bytes,"received":rx_bytes},"gameplay_window_seconds":round(wall,3),"server_process":{"cpu_seconds_delta_during_gameplay":round(cpu1["cpu_seconds"]-cpu0["cpu_seconds"],4),"rss_kib_after":cpu1["rss_kib"]}}
                if len(latencies)!=10 or not ping_ms or cpu1["rss_kib"]<=0:stage["status"]="FAIL"
                report["stages"].append(stage)
                print(json.dumps(stage,ensure_ascii=False),flush=True)
        report["result"]="PASS" if all(s["status"]=="PASS" for s in report["stages"]) else "FAIL"
    except Exception as exc:
        report["result"]="FAIL"
        report["failure"]=f"{type(exc).__name__}: {exc}"
        raise
    finally:
        server.terminate()
        try:server.wait(timeout=5)
        except subprocess.TimeoutExpired:server.kill();server.wait()
        log.close()
        (BACKEND.parent/"docs"/"performance_v21.json").write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n")
        tmp.cleanup()
    print("RESULT="+report["result"])

if __name__=="__main__":asyncio.run(run())
