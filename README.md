# 🏠 EstateHub — Full-Stack Real Estate Platform

A modern, production-oriented real-estate application with a clean, premium,
Gullak-inspired UX. Cross-platform Flutter client (Android · iOS · Web · Desktop)
backed by a scalable Node.js + PostgreSQL API.

```
real-estate-app/
├── backend/     → Node.js · Express · TypeScript · PostgreSQL · Prisma · JWT · Firebase · Socket.io
└── mobile/      → Flutter · Riverpod · go_router · Dio  (Android / iOS / Web / Desktop)
```

| | Stack | Status |
|---|-------|--------|
| **Backend** | Express + TypeScript + Prisma + PostgreSQL | ✅ Full depth — 13 modules, compiles cleanly, documented |
| **Mobile/Web** | Flutter + Riverpod | ✅ Core user journey (splash → home → detail → chat → profile) |

---

## What's implemented

### Backend (`/backend`) — production-ready, type-checked

REST + WebSocket API covering **every** feature area in the brief:

- **Auth** — email/phone + password signup & login, **OTP** login/signup, **JWT**
  access + rotating refresh tokens (server-side revocation), role-based guards.
- **Users** — profile, avatar upload, favorites, recently-viewed, FCM device tokens.
- **Properties** — CRUD, **advanced search & filters** (type, price, beds, area,
  amenities, geo "nearby"), image/video management, view tracking, moderation.
- **Categories, Visits, Leads** — scheduling, contact-broker, agent lead pipeline.
- **Chat** — conversations + messages over REST **and real-time Socket.io**.
- **Agent** — analytics dashboard. **Subscriptions** — plans + subscribe/cancel.
- **Banners/Ads, Notifications** — in-app feed + **Firebase FCM** push.
- **Admin** — dashboard KPIs, user management, **agent verification**,
  **property approval**, reports, push broadcast.
- **Tools** — EMI calculator.

Security & quality: Helmet, CORS, rate limiting, Zod validation at every edge,
centralised error handling, consistent response envelope, Prisma type-safety,
graceful shutdown, Docker + compose, full docs.

📁 See [`backend/README.md`](backend/README.md) ·
[`backend/docs/API.md`](backend/docs/API.md) ·
[`backend/docs/SETUP.md`](backend/docs/SETUP.md) ·
[`backend/docs/DEPLOYMENT.md`](backend/docs/DEPLOYMENT.md) ·
[`backend/docs/ARCHITECTURE.md`](backend/docs/ARCHITECTURE.md)

### Mobile / Web (`/mobile`) — clean architecture, runs offline on dummy data

Splash · Onboarding · Login (password + OTP) · OTP verify · Home dashboard
(search, banner, categories, featured carousel, listings, sort sheet) · Property
detail (image gallery, specs, amenities, agent card, schedule-visit) · Saved
homes · Chat list + thread · Profile (+ **dark mode**) · EMI calculator.

Reusable widgets, skeleton loaders, smooth animations, soft palette, rounded
cards, elegant typography (Plus Jakarta Sans), full **light/dark** theming.

📁 See [`mobile/README.md`](mobile/README.md)

---

## Quick start

### 1. Backend

```bash
cd backend
npm install
cp .env.example .env                 # set DATABASE_URL + JWT secrets
docker run --name estatehub-pg -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=estatehub -p 5432:5432 -d postgres:16   # or your own PG
npx prisma migrate dev --name init
npm run db:seed                      # demo users + properties
npm run dev                          # → http://localhost:5000/api/v1
```

Demo logins (password `Password123`): `admin@estatehub.app`,
`agent1@estatehub.app`, `user1@estatehub.app`.

### 2. Mobile / Web

```bash
cd mobile
flutter pub get
flutter run                          # uses bundled dummy data (no backend needed)

# …or against the live API:
flutter run --dart-define=USE_MOCK=false \
            --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/v1
```

---

## Architecture at a glance

- **Backend** is feature-modular (`modules/<feature>/{routes,controller,service,validation}`),
  thin controllers + fat services, Prisma as the single source of truth for the
  data model, and a uniform `{ success, message, data, meta }` contract.
- **Frontend** is feature-first clean architecture
  (`features/<feature>/{data,domain,application,presentation}`) with Riverpod for
  state and a Dio client that mirrors the backend contract and auto-refreshes JWTs.

## Notes & honest status

- The backend is **fully implemented and type-checks/builds cleanly** (`npm run build`
  passes). Running it needs a PostgreSQL instance; migrations + seed are scripted.
- OTP uses a **dev mode** (code returned/logged) so the flow works without an SMS
  gateway; wire Twilio/MSG91/Firebase Phone Auth for production (one function).
- Firebase push is optional — if no service account is configured, pushes are
  silent no-ops and everything else works.
- The Flutter app covers the **core user journey** this pass (per the agreed
  "backend-first, full depth" plan). Agent/admin Flutter screens and the web admin
  panel consume the already-built admin/agent APIs and are the natural next step.
- Google Maps on the detail screen is a styled placeholder with a clear
  integration point (`google_maps_flutter` + each property's lat/lng).
- Flutter wasn't installed in the build environment, so the Dart code couldn't be
  compiled here; run `flutter analyze` once locally. The backend **was** compiled
  and verified (`tsc` + `prisma validate`).
