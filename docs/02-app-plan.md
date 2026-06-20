# Plan: Build SkyTravel User App from SkyTicket Reference

## Context

SkyTravel App adalah aplikasi Flutter di `D:\SkyTicketApp` yang dibuat berdasarkan website `D:\SkyTicket`. Source website tetap read-only.

Scope terbaru dari user: **versi Flutter app hanya untuk user**. Fitur admin tetap ada dan dikelola di website SkyTicket, tidak dibuat di Flutter.

## Source findings to carry into implementation

Reference path utama:

- Project/tooling: `D:/SkyTicket/package.json`
- Shared entities/enums: `D:/SkyTicket/src/lib/types.ts`
- Auth/route guards: `D:/SkyTicket/src/lib/supabase/middleware.ts`
- Home/search: `D:/SkyTicket/src/app/page.tsx`, `D:/SkyTicket/src/components/home/search-form.tsx`
- Flight listing/filter/sort: `D:/SkyTicket/src/app/flights/page.tsx`, `D:/SkyTicket/src/components/flights/*`
- Booking flow: `D:/SkyTicket/src/app/booking/[flightId]/page.tsx`, `D:/SkyTicket/src/components/booking/*`
- Payment flow: `D:/SkyTicket/src/app/payment/[bookingId]/page.tsx`, `D:/SkyTicket/src/components/payment/*`
- My bookings/e-ticket: `D:/SkyTicket/src/app/my-bookings/**`, `D:/SkyTicket/src/components/my-bookings/**`
- Profile: `D:/SkyTicket/src/app/profile/page.tsx`, `D:/SkyTicket/src/components/profile/profile-form.tsx`
- Reschedule: `D:/SkyTicket/src/app/reschedule/[bookingId]/page.tsx`, `D:/SkyTicket/src/components/reschedule/**`
- Database/API source: `D:/SkyTicket/src/lib/supabase/schema.sql`, `seed.sql`, `D:/SkyTicket/src/app/api/**`
- Styling/assets: `D:/SkyTicket/src/app/globals.css`, `tailwind.config.ts`, `public/icons/*`, `src/app/fonts/*`

Admin source files may be read for audit only:

- `D:/SkyTicket/src/app/admin/**`
- `D:/SkyTicket/src/components/admin/**`

They are **not target Flutter features**.

## Target Flutter routes

Only user routes are target:

- `/`
- `/login`
- `/flights`
- `/booking/:flightId`
- `/payment/:bookingId`
- `/payment/status/:bookingId`
- `/my-bookings`
- `/my-bookings/:bookingId`
- `/profile`
- `/reschedule/:bookingId`

Admin routes are excluded from Flutter:

- `/admin/login`
- `/admin`
- `/admin/flights`
- `/admin/airlines`
- `/admin/airports`

## Implementation phases

### 1. Audit website

- Inspect `D:\SkyTicket` structure, framework, user routes, API handlers, Supabase schema, user forms, validations, assets, and user features.
- Audit admin only as source context and explicitly exclude it from Flutter scope.

### 2. Setup Flutter

- Create Flutter project directly in `D:\SkyTicketApp`.
- Use project name `skytravelapp`.
- Add dependencies: GoRouter, Riverpod, Dio, flutter_secure_storage, shared_preferences, cached_network_image, intl, flutter_lints.

### 3. Setup routing

Mirror only user-facing website routes in GoRouter.

Route guards:

- `/booking/:flightId` requires login
- `/payment/:bookingId` requires login
- `/my-bookings` and `/my-bookings/:bookingId` require login
- `/profile` requires login
- `/reschedule/:bookingId` requires login
- `/login` redirects away if already logged in

### 4. Setup theme

- Use Material 3.
- Use sky-blue brand color based on website primary `#0284c7`.
- Use rounded cards, soft borders, mobile-first spacing, and responsive layout patterns similar to SkyTicket.

### 5. Setup state management

Use Riverpod for:

- user session/auth state
- search state
- flight results
- booking form state
- payment state
- my bookings state
- profile state
- reschedule state

No admin CRUD state should be added to the Flutter app.

### 6. UI implementation

Implement user screens by feature:

1. User auth/login
2. Home search and popular routes
3. Flight results with filters/sorting/month grouping
4. Booking form with passengers/contact/seat map/summary
5. Payment page with countdown/status
6. My bookings list/detail/e-ticket
7. Profile edit
8. Reschedule flow

### 7. Data/API/mock integration

- Implement shared Dart models matching user-relevant parts of `src/lib/types.ts`.
- Use mock repositories by default because the website does not expose all mobile REST endpoints.
- Use Dio contracts for existing endpoints:
  - `POST /api/bookings/create`
  - `POST /api/bookings/cancel`
  - `POST /api/bookings/expire`
  - `GET /api/flights/:flightId/seats`
  - `POST /api/midtrans/create-transaction`
  - `GET /api/tickets/:bookingId/pdf`
  - `POST /api/reschedule/initiate`
  - `POST /api/reschedule/pay`
  - `POST /api/reschedule/cancel`
  - `POST /api/reschedule/expire`

### 8. Testing

- Run `flutter pub get`.
- Run `dart format .`.
- Run `flutter analyze`.
- Run `flutter test`.
- Smoke-test home, search, login, booking, payment mock, my bookings, reschedule, and profile flows.

### 9. Finalization

- Complete Markdown documentation in `docs/`.
- Update `README.md`.
- Keep `CLAUDE.md` aligned so future AI reads docs first.
- Record assumptions and limitations, especially around Midtrans Snap embed and avatar upload with the requested package list.

## Key business rules to implement

- Search: origin and destination required and must differ; passenger count 1–5; exact date or month search; class `economy`/`business`.
- Booking: passenger full name 3–100 chars; ID type `ktp`/`paspor`; ID number 6–20 chars; email regex; Indonesian phone regex after cleanup `^(\+62|62|0)8\d{7,12}$`; total price must be positive.
- Seat selection: optional; if seats/layout are unavailable, booking still proceeds.
- Profile: full name min 2 chars; avatar upload in source is JPEG/PNG/WebP max 2MB.
- Reschedule: paid bookings only; max 2 reschedules; at least 24h before departure; same route/class; fee Rp50.000; may create credit if cheaper or require payment if more expensive.

## Risks and assumptions

- `D:/SkyTicket` must remain read-only.
- Admin is website-only and excluded from Flutter.
- Full real backend parity needs additional mobile API endpoints or direct Supabase Flutter integration.
- Existing Midtrans Snap JavaScript embed is not directly portable with only the requested package list.
- Existing avatar upload relies on browser file input/Supabase Storage; full native file picking is deferred unless an additional package is approved.
