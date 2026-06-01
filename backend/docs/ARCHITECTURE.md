# Architecture & Folder Structure

## Design principles

- **Feature-modular** — each domain lives in `src/modules/<feature>/` with its own
  `*.routes.ts`, `*.controller.ts`, `*.service.ts`, `*.validation.ts`.
- **Thin controllers, fat services** — controllers parse the request and shape the
  response; all business logic + DB access lives in services.
- **Validation at the edge** — every mutating route runs a Zod schema via the
  `validate` middleware before the controller executes.
- **Single response contract** — `sendSuccess` / `ApiError` guarantee a uniform
  envelope and centralised error handling.
- **Type-safe data layer** — Prisma generates types from `schema.prisma`; shared
  `*.select.ts` files keep projections DRY and prevent leaking sensitive fields.

## Request lifecycle

```
HTTP → helmet/cors/compression → rate limiter → route
     → validate(zod) → requireAuth/requireRole → controller
     → service (Prisma) → sendSuccess
                                  ↘ throw ApiError → errorHandler → JSON error
```

## Folder tree

```
backend/
├── prisma/
│   ├── schema.prisma          # PostgreSQL data model (source of truth)
│   └── seed.ts                # demo data
├── src/
│   ├── config/                # env, prisma client, firebase, logger
│   ├── middleware/            # auth, roles, validate, error, rateLimiter, upload
│   ├── utils/                 # ApiError, ApiResponse, jwt, crypto, pagination, slug, duration
│   ├── services/              # cross-cutting (FCM notifications)
│   ├── socket/                # Socket.io real-time chat
│   ├── routes/index.ts        # mounts all module routers under /api/v1
│   ├── modules/
│   │   ├── auth/              # signup, login, OTP, refresh
│   │   ├── user/              # profile, favorites, recently-viewed, fcm
│   │   ├── property/          # CRUD, search, media, moderation
│   │   ├── category/
│   │   ├── visit/
│   │   ├── lead/
│   │   ├── chat/
│   │   ├── agent/             # analytics
│   │   ├── subscription/
│   │   ├── banner/
│   │   ├── notification/
│   │   ├── admin/             # dashboard, users, approvals, reports, broadcast
│   │   └── tools/             # EMI calculator
│   ├── types/express.d.ts     # Request augmentation (req.user)
│   ├── app.ts                 # Express app assembly
│   └── server.ts              # HTTP + Socket bootstrap, graceful shutdown
├── Dockerfile
└── docker-compose.yml
```

## Auth model

- **Access token** (short-lived, 15m) — stateless JWT, sent as Bearer/cookie.
- **Refresh token** (30d) — JWT whose SHA-256 hash is persisted in `RefreshToken`.
  Rotated on every `/auth/refresh` (old token revoked, new pair issued), enabling
  server-side revocation and logout.
- **OTP** — codes are hashed (SHA-256) before storage, expire after `OTP_EXP_MINUTES`,
  and lock after 5 failed attempts.

## Data model highlights

- `User` carries a `role` (`USER`/`AGENT`/`ADMIN`); agents get an `AgentProfile`.
- `Property` has rich filters (type, price, beds, geo, amenities `String[]`), a
  moderation `status`, media (`PropertyImage`/`PropertyVideo`), and engagement
  (`Favorite`, `RecentlyViewed`, `Visit`, `Lead`).
- `Conversation` + `Message` power chat; `Notification` + `FcmToken` power alerts.
- `SubscriptionPlan` + `Subscription` model agent monetisation.

See [`prisma/schema.prisma`](../prisma/schema.prisma) for the full schema.
