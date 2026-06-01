# Local Setup

## Prerequisites

- **Node.js ≥ 20** (tested on 22 & 26)
- **PostgreSQL ≥ 14** running locally or in Docker
- (Optional) **Firebase project** for push notifications

## 1. PostgreSQL

Run a local instance with Docker:

```bash
docker run --name estatehub-pg \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=estatehub \
  -p 5432:5432 -d postgres:16
```

This matches the default `DATABASE_URL` in `.env.example`:
`postgresql://postgres:postgres@localhost:5432/estatehub?schema=public`

## 2. Environment

```bash
cp .env.example .env
```

Edit `.env`:
- `DATABASE_URL` — your Postgres connection string
- `JWT_ACCESS_SECRET` / `JWT_REFRESH_SECRET` — long random strings
  (`openssl rand -hex 32`)
- `OTP_DEV_MODE=true` — returns the OTP in the API response (no SMS gateway needed)

## 3. Install & migrate

```bash
npm install
npx prisma migrate dev --name init   # creates tables
npm run db:seed                       # demo data
```

## 4. Run

```bash
npm run dev
```

API: `http://localhost:5000/api/v1` · Health: `http://localhost:5000/health`

## 5. Firebase (optional — push notifications)

1. Firebase Console → Project Settings → Service accounts → **Generate new private key**.
2. Either:
   - save the JSON as `backend/firebase-service-account.json` (path is in `.env`), **or**
   - paste the JSON (single line) into `FIREBASE_SERVICE_ACCOUNT_JSON`.
3. Set `FIREBASE_PROJECT_ID`.

If unset, the API runs normally and push notifications become silent no-ops.

## 6. SMS / OTP in production

`OTP_DEV_MODE=false` stops returning the code. Wire a provider in
`src/modules/auth/auth.service.ts → sendOtp()` (Twilio, MSG91, AWS SNS, or
Firebase Phone Auth). The hashing/expiry/attempt-limit logic is already in place.

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `Environment variable not found: DATABASE_URL` | Create `.env` (step 2) |
| `Can't reach database server` | Start Postgres (step 1); check host/port |
| Prisma client out of date | `npm run prisma:generate` |
| Port in use | Change `PORT` in `.env` |
