# EstateHub — Mobile / Web App (Flutter)

A modern, premium real-estate client for **Android, iOS, Web & Desktop**, with a
clean Gullak-inspired UX: soft colors, rounded cards, elegant typography, smooth
animations, skeleton loaders, and full **dark mode**.

**Stack:** Flutter · Riverpod (state) · go_router (navigation) · Dio (API) ·
google_fonts · cached_network_image · shimmer.

---

## Run it

```bash
flutter pub get

# Runs against bundled DUMMY DATA by default (no backend needed):
flutter run

# Point at the live backend:
flutter run --dart-define=USE_MOCK=false \
            --dart-define=API_BASE_URL=http://10.0.2.2:5000/api/v1 \
            --dart-define=SOCKET_URL=http://10.0.2.2:5000
```

> `10.0.2.2` is the Android emulator's alias for your machine's `localhost`.
> For the iOS simulator / web / desktop, use `http://localhost:5000/api/v1`.

### Try all three roles (offline)

The app is **role-aware** and routes to a different experience per role. In mock
mode the role is inferred from the demo email so you can explore everything
without a backend — log in with:

| Role | Email (any password) | Lands on |
|------|----------------------|----------|
| Buyer | `user1@estatehub.app` | Home dashboard (bottom-nav) |
| Agent | `agent1@estatehub.app` | Agent dashboard (listings, leads, analytics) |
| Admin | `admin@estatehub.app` | Admin panel (approvals, users, reports) |

Build targets:

```bash
flutter build apk          # Android
flutter build ios          # iOS
flutter build web          # Web/Desktop (responsive)
flutter build macos        # Desktop
```

---

## Architecture (clean / feature-first)

```
lib/
├── main.dart                 # bootstrap + ProviderScope
├── app.dart                  # MaterialApp.router + themes
├── core/
│   ├── config/app_config.dart        # API base url, mock toggle (--dart-define)
│   ├── theme/                         # colors, light/dark themes, theme controller
│   ├── router/app_router.dart         # go_router routes
│   ├── network/dio_client.dart        # Dio + auth/refresh interceptors
│   ├── storage/local_storage.dart     # tokens, theme, onboarding (SharedPreferences)
│   ├── utils/                         # formatters (₹ lakh/crore), validators
│   └── widgets/                       # PropertyCard, AppTextField, PrimaryButton,
│                                      # AppNetworkImage, skeletons, EmptyState
└── features/
    ├── splash/                # animated splash + initial routing
    ├── onboarding/            # 3-slide intro
    ├── auth/                  # login (password + OTP), OTP verify  [data/domain/application/presentation]
    ├── home/                  # dashboard: search, banner, categories, featured, listings
    ├── property/             # model, repository (+mock), providers, detail screen, gallery
    ├── favorites/             # saved homes
    ├── chat/                  # conversation list + thread (Socket.io-ready)
    ├── profile/               # profile, dark-mode toggle, logout
    ├── tools/                 # EMI calculator
    ├── shell/                 # USER bottom-navigation shell
    ├── agent/                 # AGENT: dashboard, listings, add/edit form, leads, subscription
    └── admin/                 # ADMIN: responsive shell, dashboard, approvals, users, agents,
                               #        reports, banners, broadcast
```

Each feature follows **data → domain → application → presentation** layering.
State is provided with Riverpod (`StateNotifier`/`FutureProvider`); the UI is
fully reactive.

## Screens included

**Buyer:** Splash · Onboarding · Login (password & OTP) · OTP verify · Home
dashboard · Property detail (image gallery, specs, amenities, agent card,
schedule-visit sheet) · Saved homes · Chat list · Chat thread · Profile (with
dark mode) · EMI calculator.

**Agent:** Dashboard (KPIs + funnel + top listings + recent leads) · My Listings
(edit/delete) · Add/Edit Property form · Leads pipeline (status updates) ·
Subscription plans.

**Admin:** Responsive dashboard (KPI grid + status bars + quick actions) ·
Pending-approvals queue (approve/reject) · User management (search, role filter,
enable/disable) · Agent verification · Reports (top cities/agents, conversion,
listings by type) · Banner/Ads management · Push broadcast.

Routing is **role-gated**: after auth, buyers land on `/main`, agents on
`/agent`, admins on `/admin`. The admin shell uses a `NavigationRail` on wide
(web/desktop) screens and a bottom bar on phones.

## Media & real-time

- **Image upload** (`core/services/media_service.dart`) uses `image_picker` +
  multipart over Dio, reading **bytes** (not file paths) so it works on web too.
  The property form uploads to `POST /properties/:id/images`; the banner form
  uses the generic `POST /upload`.
- **Live chat** (`core/network/socket_service.dart`) connects to `SOCKET_URL`
  via `socket_io_client` with the JWT, joins the conversation room, and streams
  `message:new` events; messages are sent over REST and echoed in real time.
  In mock mode the socket is a no-op and chat uses local/dummy data.

> **iOS:** add `NSPhotoLibraryUsageDescription` (and `NSCameraUsageDescription`)
> to `ios/Runner/Info.plist` for `image_picker`.
> **Android:** no extra setup for gallery picking on modern API levels.

## Theming & dark mode

`core/theme/app_theme.dart` defines polished light & dark themes (emerald primary,
amber accent, soft neutral surfaces, 20px rounded cards, Plus Jakarta Sans).
Toggle at runtime from **Profile → Dark Mode**; the choice is persisted.

## Connecting to the backend

The repositories already speak the backend's response envelope
(`{ success, message, data, meta }`). Flip `USE_MOCK=false` and set
`API_BASE_URL` to switch from dummy data to the live API. The Dio client attaches
the JWT and silently refreshes it on 401.

## Notes / extension points

- **Google Maps:** the detail screen has a styled location placeholder. Drop in
  `google_maps_flutter` with each property's `latitude`/`longitude` (marked with a
  `// Plug Google Maps` comment).
- **Push (FCM):** register the device token via `POST /users/me/fcm-token` after
  adding `firebase_messaging`.
- **Realtime chat:** point `socket_io_client` at `SOCKET_URL` and emit
  `message:send` / listen for `message:new` (see backend `docs/API.md`).
