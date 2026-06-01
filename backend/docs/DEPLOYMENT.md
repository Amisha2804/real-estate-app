# Deployment Guide

The API is a stateless Node service + PostgreSQL. Uploaded files default to
local disk — for multi-instance production, switch to S3/Cloudinary (see
`src/middleware/upload.ts`).

## Option A — Docker Compose (single host)

```bash
export JWT_ACCESS_SECRET=$(openssl rand -hex 32)
export JWT_REFRESH_SECRET=$(openssl rand -hex 32)
export OTP_DEV_MODE=false
docker compose up -d --build
# migrations run automatically on container start (prisma migrate deploy)
docker compose exec api npm run db:seed   # optional demo data
```

API is exposed on `:5000`. Put Nginx/Caddy in front for TLS.

## Option B — Railway / Render / Fly.io

1. Provision a **PostgreSQL** add-on; copy its connection string.
2. Create a web service from this repo (root = `backend/`).
3. Set environment variables:
   - `DATABASE_URL`, `JWT_ACCESS_SECRET`, `JWT_REFRESH_SECRET`
   - `NODE_ENV=production`, `CORS_ORIGINS=https://your-frontend`
   - `OTP_DEV_MODE=false` (+ your SMS provider keys)
   - Firebase vars if using push
4. Build command: `npm run build`
5. Start command: `npx prisma migrate deploy && npm start`

Render/Railway auto-detect the `PORT`; the app reads `process.env.PORT`.

## Option C — VM (PM2)

```bash
npm ci && npm run build
npx prisma migrate deploy
pm2 start dist/server.js --name estatehub-api
pm2 save && pm2 startup
```

## Production checklist

- [ ] Strong, unique `JWT_ACCESS_SECRET` / `JWT_REFRESH_SECRET`
- [ ] `NODE_ENV=production`
- [ ] `CORS_ORIGINS` restricted to your real frontend origins (not `*`)
- [ ] `OTP_DEV_MODE=false` + SMS provider configured
- [ ] Managed Postgres with automated backups + connection pooling (PgBouncer)
- [ ] Object storage (S3/Cloudinary) for uploads instead of local disk
- [ ] Firebase service account provided for push notifications
- [ ] Reverse proxy with TLS (Nginx/Caddy/Cloudflare)
- [ ] Log shipping + uptime monitoring on `/health`
- [ ] Rate limits tuned (`RATE_LIMIT_*`) for your traffic

## Database migrations

```bash
# create a migration during development
npm run prisma:migrate -- --name <change>
# apply pending migrations in CI/prod
npx prisma migrate deploy
```

## Scaling notes

- The API is horizontally scalable; run N instances behind a load balancer.
- For Socket.io across instances, add the Redis adapter
  (`@socket.io/redis-adapter`) so messages fan out between nodes.
- Move uploads off local disk before scaling past one instance.
