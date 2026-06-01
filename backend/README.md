# EstateHub — Backend API

Production-grade REST + WebSocket API for the EstateHub real-estate platform.

**Stack:** Node.js · Express · TypeScript · PostgreSQL · Prisma · JWT · Firebase Admin (FCM) · Socket.io

---

## Features

| Area | Endpoints |
|------|-----------|
| **Auth** | Email/phone + password signup & login, OTP login/signup, JWT access + rotating refresh tokens |
| **Users** | Profile, avatar upload, favorites, recently-viewed, FCM device registration |
| **Properties** | CRUD, advanced search & filters, geo "nearby", image/video management, view tracking |
| **Categories** | Public listing + admin management |
| **Visits** | Schedule, confirm, reschedule, cancel property visits |
| **Leads** | Contact-broker enquiries + agent lead pipeline |
| **Chat** | Conversations + messages over REST and real-time Socket.io |
| **Agent** | Per-agent analytics dashboard |
| **Subscriptions** | Plans + agent subscribe/cancel |
| **Banners** | Storefront banners/ads + admin management |
| **Notifications** | In-app feed + FCM push |
| **Admin** | Dashboard, user management, agent verification, property approval, reports, push broadcast |
| **Tools** | EMI calculator |

---

## Quick start

```bash
# 1. Install
npm install

# 2. Configure
cp .env.example .env          # then edit DATABASE_URL + JWT secrets

# 3. Database (requires a running PostgreSQL)
npx prisma migrate dev --name init
npm run db:seed               # loads demo users + properties

# 4. Run
npm run dev                   # http://localhost:5000/api/v1
```

Seeded logins (password `Password123`):

| Role | Email | Phone |
|------|-------|-------|
| Admin | admin@estatehub.app | +911000000001 |
| Agent | agent1@estatehub.app | +919100000001 |
| User | user1@estatehub.app | +919200000001 |

> No SMS provider is wired by default. With `OTP_DEV_MODE=true` the OTP code is
> logged to the console **and** returned in the API response (`data.devCode`)
> so you can develop the flow without an SMS gateway.

---

## Scripts

| Script | Purpose |
|--------|---------|
| `npm run dev` | Hot-reloading dev server (tsx) |
| `npm run build` | Generate Prisma client + compile to `dist/` |
| `npm start` | Run compiled server |
| `npm run typecheck` | Type-check without emitting |
| `npm run prisma:migrate` | Create/apply a dev migration |
| `npm run prisma:studio` | Open Prisma Studio |
| `npm run db:seed` | Seed demo data |

---

## Documentation

- [`docs/API.md`](docs/API.md) — full endpoint reference
- [`docs/SETUP.md`](docs/SETUP.md) — local setup, Postgres, Firebase
- [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md) — production deployment (Docker, Railway, Render)
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — folder structure & design

---

## Conventions

Every response uses a consistent envelope:

```jsonc
// success
{ "success": true, "message": "...", "data": { ... }, "meta": { "page": 1, "total": 42 } }
// error
{ "success": false, "message": "...", "details": [ ... ] }
```

Authenticated requests send `Authorization: Bearer <accessToken>` (tokens are
also set as httpOnly cookies for the web/admin client).
