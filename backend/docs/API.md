# EstateHub API Reference

Base URL: `http://localhost:5000/api/v1`

**Auth:** send `Authorization: Bearer <accessToken>`. Tokens are also set as
httpOnly cookies (`accessToken`, `refreshToken`).

**Response envelope:**
```jsonc
{ "success": true, "message": "...", "data": <payload>, "meta": { "page": 1, "limit": 20, "total": 42, "totalPages": 3 } }
```

Roles: `USER`, `AGENT`, `ADMIN`. Pagination params: `?page=1&limit=20`.

---

## Auth — `/auth`

| Method | Path | Auth | Body |
|--------|------|------|------|
| POST | `/auth/register` | – | `{ fullName, phone, email?, password, role? }` |
| POST | `/auth/login` | – | `{ phone? \| email?, password }` |
| POST | `/auth/otp/send` | – | `{ phone, purpose?, fullName? }` |
| POST | `/auth/otp/verify` | – | `{ phone, code, purpose?, fullName? }` |
| POST | `/auth/refresh` | – | `{ refreshToken? }` (or cookie) |
| POST | `/auth/logout` | – | `{ refreshToken? }` |
| GET | `/auth/me` | ✅ | – |

`register` / `login` / `otp/verify` return `{ user, tokens: { accessToken, refreshToken } }`.

---

## Users — `/users`

| Method | Path | Auth | Notes |
|--------|------|------|-------|
| PATCH | `/users/me` | ✅ | Update profile (+ agent fields) |
| POST | `/users/me/avatar` | ✅ | multipart `avatar` file |
| GET | `/users/me/favorites` | ✅ | Paginated property cards |
| POST | `/users/me/favorites/:propertyId` | ✅ | Add favorite |
| DELETE | `/users/me/favorites/:propertyId` | ✅ | Remove favorite |
| GET | `/users/me/recently-viewed` | ✅ | Last viewed properties |
| POST | `/users/me/fcm-token` | ✅ | `{ token, device? }` |
| DELETE | `/users/me/fcm-token` | ✅ | `{ token }` |
| GET | `/users/:id` | – | Public/agent profile |

---

## Properties — `/properties`

| Method | Path | Auth | Notes |
|--------|------|------|-------|
| GET | `/properties` | optional | **Search & filters** (see below) |
| GET | `/properties/featured` | – | Featured listings |
| GET | `/properties/:slug` | optional | Detail (slug or id); records a view |
| GET | `/properties/mine/list` | AGENT | Agent's own listings (all statuses) |
| POST | `/properties` | AGENT | Create (→ status `PENDING`) |
| PATCH | `/properties/:id` | AGENT | Update (resets to `PENDING`) |
| DELETE | `/properties/:id` | AGENT | Delete |
| POST | `/properties/:id/images` | AGENT | multipart `images[]` (max 30) |
| POST | `/properties/:id/images/urls` | AGENT | `{ urls: [...] }` |
| DELETE | `/properties/:id/images/:imageId` | AGENT | Remove image |
| POST | `/properties/:id/videos` | AGENT | `{ url, thumbnailUrl?, title? }` |
| DELETE | `/properties/:id/videos/:videoId` | AGENT | Remove video |
| PATCH | `/properties/:id/status` | ADMIN | `{ status, rejectionReason? }` |

**Search query params:** `q, listingType (SALE\|RENT), propertyType, city, state,
locality, minPrice, maxPrice, bedrooms, bathrooms, minArea, maxArea, furnishing,
amenities (comma list), categoryId, categorySlug, agentId, isFeatured,
lat & lng & radiusKm (geo nearby), sort (newest\|price_asc\|price_desc\|popular\|area_desc),
page, limit`.

Create body (key fields): `title, description, listingType, propertyType, price,
areaSqft, addressLine, city, state` (required) + `bedrooms, bathrooms, amenities[],
latitude, longitude, categoryId, imageUrls[], videoUrls[], …` (optional).

---

## Categories — `/categories`

| Method | Path | Auth |
|--------|------|------|
| GET | `/categories` | – |
| POST | `/categories` | ADMIN |
| PATCH | `/categories/:id` | ADMIN |
| DELETE | `/categories/:id` | ADMIN |

## Visits — `/visits`

| Method | Path | Auth | Body |
|--------|------|------|------|
| GET | `/visits` | ✅ | `?as=user` to view as buyer |
| POST | `/visits` | ✅ | `{ propertyId, scheduledAt, note? }` |
| PATCH | `/visits/:id` | ✅ | `{ status?, scheduledAt?, note? }` |

## Leads — `/leads`

| Method | Path | Auth | Body |
|--------|------|------|------|
| POST | `/leads` | optional | `{ propertyId? \| agentId?, name, phone, email?, message? }` |
| GET | `/leads/mine` | AGENT | `?status=NEW` |
| PATCH | `/leads/:id` | AGENT | `{ status }` |

## Chat — `/chat`

| Method | Path | Auth | Body |
|--------|------|------|------|
| GET | `/chat/conversations` | ✅ | List with unread counts |
| POST | `/chat/conversations` | ✅ | `{ targetUserId, propertyId? }` |
| GET | `/chat/conversations/:id/messages` | ✅ | Paginated |
| POST | `/chat/conversations/:id/messages` | ✅ | `{ content, attachmentUrl? }` |
| POST | `/chat/conversations/:id/read` | ✅ | Mark read |

**Socket.io** (`ws://host`, auth `{ token }`): events `conversation:join`,
`conversation:leave`, `message:send`, `message:new`, `typing`.

## Agent — `/agents`

| Method | Path | Auth |
|--------|------|------|
| GET | `/agents/analytics` | AGENT |

## Subscriptions — `/subscriptions`

| Method | Path | Auth |
|--------|------|------|
| GET | `/subscriptions/plans` | – |
| POST | `/subscriptions/plans` | ADMIN |
| PATCH | `/subscriptions/plans/:id` | ADMIN |
| DELETE | `/subscriptions/plans/:id` | ADMIN |
| GET | `/subscriptions/me` | AGENT |
| POST | `/subscriptions/subscribe` | AGENT |
| POST | `/subscriptions/:id/cancel` | AGENT |

## Banners — `/banners`

| Method | Path | Auth |
|--------|------|------|
| GET | `/banners` | – | `?position=HOME_TOP` |
| GET | `/banners/all` | ADMIN |
| POST | `/banners` | ADMIN |
| PATCH | `/banners/:id` | ADMIN |
| DELETE | `/banners/:id` | ADMIN |

## Notifications — `/notifications`

| Method | Path | Auth |
|--------|------|------|
| GET | `/notifications` | ✅ |
| GET | `/notifications/unread-count` | ✅ |
| POST | `/notifications/:id/read` | ✅ |
| POST | `/notifications/read-all` | ✅ |

## Admin — `/admin`

| Method | Path | Notes |
|--------|------|-------|
| GET | `/admin/dashboard` | KPIs + recents |
| GET | `/admin/reports` | Top cities/agents, conversion |
| GET | `/admin/users` | `?role=&q=&isActive=` |
| GET | `/admin/users/:id` | User detail |
| PATCH | `/admin/users/:id` | `{ isActive?, role? }` |
| GET | `/admin/agents` | `?verified=true` |
| PATCH | `/admin/agents/:id/verify` | `{ isVerified }` |
| GET | `/admin/properties` | `?status=PENDING` |
| PATCH | `/admin/properties/:id/moderate` | `{ status, rejectionReason? }` |
| POST | `/admin/broadcast` | `{ title, body, type?, role?, userIds? }` |

## Tools — `/tools`

| Method | Path | Query |
|--------|------|-------|
| GET | `/tools/emi-calculator` | `principal, annualRate, tenureMonths, downPayment?` |

## Upload — `/upload`

| Method | Path | Auth | Body |
|--------|------|------|------|
| POST | `/upload` | ✅ | multipart, field `file` → `{ url }` |
| POST | `/upload/batch` | ✅ | multipart, field `files[]` → `{ urls: [...] }` |

Use the returned `url` when creating resources that store an image URL (e.g.
banners). Property images can also be posted directly to
`/properties/:id/images`.

## GharGullak (savings) — `/savings`

Gullak-style savings, but the goal is a property / down payment. All require auth.

| Method | Path | Body | Notes |
|--------|------|------|-------|
| GET | `/savings/summary` | – | Totals, projected value, this-month saved, goals |
| GET | `/savings/goals` | – | List goals with progress + projection |
| POST | `/savings/goals` | `{ title, propertyId? \| targetAmount?, targetDate?, autoSaveAmount?, autoSaveFrequency?, roundUpEnabled?, interestRate? }` | Linking a `propertyId` auto-targets 20% (down payment) |
| GET | `/savings/goals/:id` | – | Goal detail + transactions (passbook) |
| PATCH | `/savings/goals/:id` | partial goal fields incl. `status` (pause/resume) | |
| POST | `/savings/goals/:id/deposit` | `{ amount, note? }` | Auto-completes goal when target reached |
| POST | `/savings/goals/:id/withdraw` | `{ amount }` | |
| DELETE | `/savings/goals/:id` | – | |

Each goal returns computed `progress`, `remaining`, `monthsLeft`,
`suggestedMonthly`, and `projectedValue` (saved amount grown at `interestRate`
until `targetDate`).

---

## Example

```bash
# Login
curl -X POST http://localhost:5000/api/v1/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"email":"user1@estatehub.app","password":"Password123"}'

# Search 2+ BHK apartments in Bengaluru under ₹1.5cr, cheapest first
curl 'http://localhost:5000/api/v1/properties?city=Bengaluru&propertyType=APARTMENT&bedrooms=2&maxPrice=15000000&sort=price_asc'

# EMI for ₹50L @ 8.5% over 240 months
curl 'http://localhost:5000/api/v1/tools/emi-calculator?principal=5000000&annualRate=8.5&tenureMonths=240'
```
