# Free Services Deployment Guide for WISE CITY RP

> **Budget: $0** — All services below have generous free tiers suitable for development and small-scale testing.

---

## 🗄️ Database: PostgreSQL

### **Neon.tech** (Recommended)
- **Free tier**: 0.5 GB storage, 1 compute unit, autosuspend after 5 min inactivity
- **Connection**: `postgresql://user:pass@ep-xxx.us-east-1.aws.neon.tech/dbname?sslmode=require`
- **Features**: Branching (git-like DB branches), point-in-time recovery, SQL editor
- **Setup**: 
  1. Sign up at https://neon.tech
  2. Create project → copy connection string
  3. Run migrations: `DATABASE_URL="neon_url" python -m alembic upgrade head`

### **Supabase** (Alternative)
- **Free tier**: 500 MB DB, 1 GB bandwidth, 50 MB file storage
- **Includes**: Auth, Realtime, Storage, Edge Functions
- **Setup**: https://supabase.com

---

## ⚡ Redis: Caching, Sessions, Pub/Sub

### **Upstash** (Recommended)
- **Free tier**: 10,000 requests/day, 256 MB storage
- **Connection**: `redis://default:token@region.upstash.io:6379`
- **Features**: Serverless, HTTP/REST API, TLS, TTL support
- **Setup**: https://upstash.com

### **Redis Cloud** (Alternative)
- **Free tier**: 30 MB, 30 concurrent connections
- **Setup**: https://redis.com/cloud

---

## 🎙️ WebRTC Voice: Proximity Voice Chat

### **LiveKit Cloud** (Recommended)
- **Free tier**: 100 simultaneous participants, 10,000 participant-minutes/month
- **Features**: SFU, TURN built-in, token auth, recording, SIP
- **SDKs**: JavaScript, Unity, Godot (via GDExtension), Flutter, React Native
- **Setup**: 
  1. Sign up at https://livekit.io/cloud
  2. Create project → get API key/secret
  3. Configure in Godot: `WebRTCPeerConnection` + LiveKit signaling

### **Alternative: Self-hosted LiveKit on Fly.io**
- **Free tier**: Fly.io allows 3 small VMs free
- **Deploy**: `flyctl launch` with LiveKit Docker image

---

## 🌐 API Hosting: FastAPI Backend

### **Render.com** (Recommended)
- **Free tier**: 750 hours/month (enough for 24/7 with sleep), 512 MB RAM, 1 CPU
- **Features**: Auto-deploy from GitHub, custom domains, TLS, PostgreSQL addon
- **Limitation**: Spins down after 15 min inactivity (cold start ~10s)
- **Setup**:
  1. Connect GitHub repo
  2. Build command: `pip install -r backend/requirements.txt`
  3. Start command: `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
  4. Env vars: `DATABASE_URL`, `REDIS_URL`, `LIVEKIT_API_KEY`, `LIVEKIT_API_SECRET`, `JWT_SECRET`

### **Railway.app** (Alternative)
- **Free tier**: $5 credit/month (runs ~1 small service 24/7)
- **Features**: Docker, plugins, metrics, custom domains

### **Fly.io** (Alternative)
- **Free tier**: 3 shared-cpu-1x VMs, 160 GB bandwidth
- **Deploy**: Dockerfile-based, global anycast

---

## 📁 File Storage: Asset CDN

### **Cloudflare R2** (Recommended)
- **Free tier**: 10 GB storage, 1M Class A ops, 10M Class B ops/month
- **S3-compatible**: Works with boto3, AWS CLI
- **No egress fees** — huge advantage
- **Setup**: https://dash.cloudflare.com → R2

### **GitHub Releases** (For APKs)
- **Free**: Unlimited for public repos
- **Use**: GitHub Actions upload-artifact → Release

---

## 🔐 Authentication & User Management

### **Clerk** (Free tier: 10,000 MAU)
- **Features**: Email/password, OAuth, MFA, user profiles, organizations
- **Integration**: JWT tokens compatible with FastAPI

### **Supabase Auth** (Free with Supabase)
- **Features**: Email, OAuth, magic links, MFA, row-level security

---

## 📊 Monitoring & Logging

### **Grafana Cloud** (Free tier: 10k series, 50 GB logs, 50 GB traces)
- **Dashboards**: Pre-built for FastAPI, PostgreSQL, Redis
- **Alerts**: PagerDuty, Slack, email

### **Sentry** (Free tier: 5k errors/month)
- **Error tracking**: Python, JavaScript, Godot (via GDExtension)

---

## 🔧 GitHub Actions CI/CD

### **Free for Public Repos**
- **Minutes**: Unlimited for public repos
- **Storage**: 500 MB artifacts
- **Self-hosted runners**: Unlimited (run on your own hardware)

### **Workflow Example** (`.github/workflows/deploy.yml`):
```yaml
name: Deploy to Render
on:
  push:
    branches: [main]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Deploy to Render
        uses: render-actions/deploy@v1
        with:
          service-id: ${{ secrets.RENDER_SERVICE_ID }}
          api-key: ${{ secrets.RENDER_API_KEY }}
```

---

## 🎮 Godot WebRTC Integration

### **Godot 4 WebRTC** (Built-in)
```gdscript
# Client-side proximity voice
var peer = WebRTCPeerConnection.new()
peer.initialize({})

var data_channel = peer.create_data_channel("voice", {"ordered": false})
data_channel.message_received.connect(_on_voice_data)

# Connect to LiveKit via signaling
var signaling = WebSocketPeer.new()
signaling.connect_to_url("wss://your-livekit-server")
```

### **GDExtension: godot-livekit** (Community)
- https://github.com/livekit/godot-livekit
- Native LiveKit SDK binding for Godot 4

---

## 📋 Complete Environment Variables

```bash
# Backend (.env)
DATABASE_URL=postgresql://user:pass@ep-xxx.neon.tech/db?sslmode=require
REDIS_URL=redis://default:token@region.upstash.io:6379
JWT_SECRET=your-super-secret-32-char-minimum-key-here
TOKEN_TTL_SECONDS=86400

LIVEKIT_API_KEY=APIxxxxxxxx
LIVEKIT_API_SECRET=secretxxxxxxxx
LIVEKIT_WS_URL=wss://your-project.livekit.cloud

APP_ENV=production
LOG_LEVEL=INFO

# Frontend (Godot export)
# Set in export_presets.cfg or runtime:
# ApiClient.api_base_url = "https://your-app.onrender.com"
# NetworkSession uses WebSocket to same domain
```

---

## 🚀 Deployment Checklist

- [ ] **Neon**: Create project, run migrations
- [ ] **Upstash**: Create Redis database
- [ ] **LiveKit**: Create project, get API keys
- [ ] **Render**: Connect repo, set env vars, deploy
- [ ] **Cloudflare R2**: Create bucket for assets
- [ ] **GitHub Actions**: Add secrets, test deploy
- [ ] **Godot**: Update `api_base_url` to production URL
- [ ] **Test**: Multiplayer, voice, economy, persistence

---

## ⚠️ Limitations & Workarounds

| Limitation | Workaround |
|------------|------------|
| Render spins down after 15 min | Use Upstash Redis for session persistence; warm-up endpoint via cron |
| Neon autosuspend (5 min) | First query after suspend takes 1-2s; acceptable for RP |
| LiveKit 100 concurrent | Enough for testing; upgrade when launching |
| Upstash 10k req/day | Cache aggressively; use local Godot cache for static data |
| No custom domain on Render free | Use `your-app.onrender.com` or Cloudflare Workers proxy |

---

## 💰 When You Need to Upgrade (Estimated Costs)

| Service | Trigger | Cost |
|---------|---------|------|
| Render | 24/7 no sleep, >512MB RAM | $7/mo |
| Neon | >0.5 GB DB, no autosuspend | $19/mo |
| Upstash | >10k req/day, >256 MB | $0.50/100k req |
| LiveKit | >100 concurrent, >10k min/mo | $0.001/participant-min |
| Cloudflare R2 | >10 GB storage | $0.015/GB |

**Total for production launch**: ~$30-50/month for 500-1000 concurrent players.

---

## 📞 Support Links

- **Neon Docs**: https://neon.tech/docs
- **Upstash Docs**: https://docs.upstash.com
- **LiveKit Docs**: https://docs.livekit.io
- **Render Docs**: https://render.com/docs
- **Godot WebRTC**: https://docs.godotengine.org/en/stable/tutorials/networking/webrtc.html
