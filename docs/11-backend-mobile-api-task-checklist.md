# 11 - Backend Mobile API Task Checklist

Dokumen ini memecah rencana endpoint mobile menjadi task implementasi kecil yang bisa dikerjakan bertahap di project Next.js SkyTicket (`D:\SkyTicket`) saat backend sudah boleh diubah.

Dokumen terkait:

- `docs/05-api-contract.md` — kontrak endpoint existing dan mock plan.
- `docs/09-mobile-api-endpoint-plan.md` — daftar endpoint, prioritas, dan acceptance criteria.
- `docs/10-nextjs-mobile-api-implementation-guide.md` — panduan teknis route handler Next.js.
- `docs/api-fixtures/` — contoh response JSON untuk kontrak Flutter/Next.js.

## Status legend

- [ ] Belum dikerjakan
- [x] Selesai
- [~] Sebagian/needs follow-up, gunakan catatan di bawah item

## Milestone 0 - Keputusan teknis sebelum coding

- [x] Auth strategy final v1: Google OAuth via Supabase seperti SkyTicket.
  - [x] Email/password login endpoint tidak menjadi target mobile v1.
  - [x] Register manual tidak menjadi target mobile v1.
  - [ ] Flutter menjalankan Google OAuth dan menyimpan Supabase session/token.
  - [ ] Backend membaca bearer token Supabase untuk server-only actions.

- [ ] Putuskan payment strategy Flutter.
  - [ ] External browser redirect via `redirectUrl`.
  - [ ] WebView package.
  - [ ] Midtrans native/community package.
  - [ ] Catat package tambahan yang disetujui jika ada.

- [ ] Putuskan avatar upload scope.
  - [ ] Defer untuk mobile v1.
  - [ ] Implement multipart upload sekarang.

- [ ] Putuskan ticket output.
  - [ ] Tetap HTML e-ticket.
  - [ ] Tambah PDF binary endpoint.

## Milestone 1 - Shared mobile API foundation

Target files di Next.js:

```text
src/lib/mobile-api/responses.ts
src/lib/mobile-api/auth.ts
src/lib/mobile-api/validators.ts
src/lib/mobile-api/serializers.ts
```

Tasks:

- [ ] Buat folder `src/lib/mobile-api/`.
- [ ] Buat helper response `ok()` dan `fail()`.
- [ ] Buat helper `requireMobileUser(request)`.
- [ ] `requireMobileUser` membaca header `Authorization: Bearer <token>`.
- [ ] `requireMobileUser` return 401 jika token kosong/invalid.
- [ ] `requireMobileUser` mengambil profile user dari Supabase.
- [ ] `requireMobileUser` return 403 jika role bukan `user`.
- [ ] Buat serializer `serializeProfile()`.
- [ ] Buat serializer `serializeAirport()`.
- [ ] Buat serializer `serializeAirline()`.
- [ ] Buat serializer `serializeFlight()`.
- [ ] Buat serializer `serializeBookingSummary()`.
- [ ] Buat serializer `serializeBookingDetail()`.
- [ ] Buat validator email.
- [ ] Buat validator phone Indonesia.
- [ ] Buat validator passenger count 1-5.
- [ ] Buat validator seat class `economy|business`.
- [ ] Buat validator sort option.
- [ ] Buat validator time filter.

Validation checklist:

- [ ] Helper bisa dipakai route handler App Router.
- [ ] Tidak memakai cookie SSR sebagai satu-satunya auth source untuk mobile.
- [ ] Tidak expose service-role key ke client.

## Milestone 2 - Google OAuth session

Mobile auth v1 memakai Google OAuth via Supabase, bukan endpoint email/password.

### Flutter Google OAuth setup

Tasks:

- [ ] Tambahkan package Flutter auth yang disetujui (`supabase_flutter` atau kombinasi Google Sign-In + Supabase session exchange).
- [ ] Konfigurasi Supabase Google provider.
- [ ] Konfigurasi redirect/deep link untuk Flutter target platform.
- [ ] Implement tombol masuk Google di `LoginScreen` production mode.
- [ ] Simpan `accessToken` dan `refreshToken` di `flutter_secure_storage`.
- [ ] Kirim `Authorization: Bearer <accessToken>` lewat Dio interceptor.
- [ ] Panggil `GET /api/mobile/me` setelah OAuth untuk bootstrap profile.
- [ ] Pastikan role selain `user` ditolak oleh backend.

Manual test:

- [ ] User Google valid bisa login.
- [ ] Supabase session menghasilkan access token.
- [ ] Token valid bisa memanggil `GET /api/mobile/me`.
- [ ] Admin/non-user ditolak oleh backend mobile.

### Endpoint email/password yang tidak dibuat untuk v1

- [x] `POST /api/mobile/auth/login` tidak dibuat untuk v1.
- [x] `POST /api/mobile/auth/register` tidak dibuat untuk v1.

### `POST /api/mobile/auth/logout` optional

Target file:

```text
src/app/api/mobile/auth/logout/route.ts
```

Tasks:

- [ ] Konfirmasi apakah logout server endpoint diperlukan.
- [ ] Jika auth memakai Supabase token client-side, logout bisa dilakukan di Flutter.
- [ ] Jika endpoint dibuat, invalidate session sesuai pola Supabase yang dipakai.

## Milestone 3 - Session/bootstrap endpoints

### `GET /api/mobile/me`

Target file:

```text
src/app/api/mobile/me/route.ts
```

Tasks:

- [ ] Buat route folder `src/app/api/mobile/me/`.
- [ ] Pakai `requireMobileUser`.
- [ ] Return serialized profile.
- [ ] 401 untuk token invalid.
- [ ] 403 untuk role non-user.

Manual test:

- [ ] Token valid -> profile.
- [ ] Token invalid -> 401.
- [ ] Tanpa token -> 401.

### `GET /api/mobile/home/bootstrap`

Target file:

```text
src/app/api/mobile/home/bootstrap/route.ts
```

Tasks:

- [ ] Buat route folder `src/app/api/mobile/home/bootstrap/`.
- [ ] Pakai `requireMobileUser` jika home butuh login.
- [ ] Jika home public, putuskan apakah endpoint boleh tanpa token.
- [ ] Query airports.
- [ ] Query airlines.
- [ ] Query popular routes atau return empty array v1.
- [ ] Serialize airports.
- [ ] Serialize airlines.
- [ ] Return `{ airports, airlines, popularRoutes }`.

Manual test:

- [ ] Response memuat airports.
- [ ] Response memuat airlines.
- [ ] Tidak ada field admin/internal.

## Milestone 4 - Flight search endpoint

### `GET /api/mobile/flights/search`

Target file:

```text
src/app/api/mobile/flights/search/route.ts
```

Tasks:

- [ ] Buat route folder `src/app/api/mobile/flights/search/`.
- [ ] Parse query `from`.
- [ ] Parse query `to`.
- [ ] Parse query `date`.
- [ ] Parse query `month`.
- [ ] Parse query `searchByMonth`.
- [ ] Parse query `passengers`.
- [ ] Parse query `seatClass`.
- [ ] Parse query `airlineIds`.
- [ ] Parse query `timeFilters`.
- [ ] Parse query `maxPrice`.
- [ ] Parse query `sort`.
- [ ] Parse query `page` dan `limit`.
- [ ] Validate `from` wajib.
- [ ] Validate `to` wajib.
- [ ] Reject `from == to`.
- [ ] Validate passenger count 1-5.
- [ ] Validate seat class.
- [ ] Build date range untuk exact date.
- [ ] Build date range untuk month search.
- [ ] Filter `available_seats >= passengers`.
- [ ] Filter airline optional.
- [ ] Filter time optional.
- [ ] Filter max price optional.
- [ ] Apply sort mapping.
- [ ] Apply pagination.
- [ ] Include airline, departure airport, arrival airport.
- [ ] Serialize flight response sesuai Flutter model.
- [ ] Return pagination meta.

Manual test matrix:

- [ ] CGK -> DPS exact date economy.
- [ ] CGK -> DPS business.
- [ ] Same origin/destination -> 400.
- [ ] Passenger 0 -> 400.
- [ ] Passenger 6 -> 400.
- [ ] Sort `price_asc`.
- [ ] Sort `price_desc`.
- [ ] Sort `departure_asc`.
- [ ] Sort `duration_asc`.
- [ ] Time filter `pagi`.
- [ ] Time filter `siang`.
- [ ] Time filter `malam`.
- [ ] Max price filter.
- [ ] Airline filter.
- [ ] Empty result returns `items: []`, not error.

## Milestone 5 - Bookings endpoints

### `GET /api/mobile/bookings`

Target file:

```text
src/app/api/mobile/bookings/route.ts
```

Tasks:

- [ ] Buat route folder `src/app/api/mobile/bookings/`.
- [ ] Pakai `requireMobileUser`.
- [ ] Query bookings by `user_id = auth.user.id`.
- [ ] Join flight.
- [ ] Join airline.
- [ ] Join departure/arrival airports.
- [ ] Join payment summary jika diperlukan.
- [ ] Sort newest first.
- [ ] Add pagination if needed.
- [ ] Serialize list item.
- [ ] Return `{ items, meta? }`.

Manual test:

- [ ] User A hanya melihat booking User A.
- [ ] User B tidak melihat booking User A.
- [ ] Empty booking returns empty array.
- [ ] Pending/paid/cancelled/expired status tampil benar.

### `GET /api/mobile/bookings/[bookingId]`

Target file:

```text
src/app/api/mobile/bookings/[bookingId]/route.ts
```

Tasks:

- [ ] Buat route folder dynamic `[bookingId]`.
- [ ] Pakai `requireMobileUser`.
- [ ] Query booking by id dan `user_id = auth.user.id`.
- [ ] Include flight detail.
- [ ] Include airline.
- [ ] Include airports.
- [ ] Include passengers.
- [ ] Include payment.
- [ ] Include reschedule metadata.
- [ ] Return 404 jika tidak ditemukan/bukan owner.
- [ ] Serialize detail response.

Manual test:

- [ ] Owner bisa akses detail.
- [ ] Non-owner dapat 404/403.
- [ ] Booking pending memuat `expiresAt`.
- [ ] Booking paid memuat e-ticket data cukup.
- [ ] Passenger seat number muncul.

## Milestone 6 - Existing booking endpoint compatibility

### `POST /api/bookings/create`

Tasks:

- [ ] Audit route existing.
- [ ] Tambah support bearer token mobile.
- [ ] Pertahankan support cookie SSR website jika masih dipakai web.
- [ ] Owner booking dari token/session server.
- [ ] Validate flight exists.
- [ ] Validate flight has enough available seats.
- [ ] Validate passengers.
- [ ] Validate contact email.
- [ ] Validate contact phone Indonesia.
- [ ] Validate selected seats exist.
- [ ] Validate selected seats available.
- [ ] Validate selected seats match seat class.
- [ ] Hitung total server-side: ticket price + seat modifiers.
- [ ] Create booking pending.
- [ ] Create passengers.
- [ ] Assign seats atomically.
- [ ] Decrement seat availability/available seat count atomically.
- [ ] Create payment pending with final gross amount.
- [ ] Return `bookingId`.

Regression test:

- [ ] Website booking flow masih jalan.
- [ ] Flutter/mobile bearer flow jalan.
- [ ] Double-book same seat ditolak/terhindar.

### `POST /api/bookings/cancel`

Tasks:

- [ ] Audit route existing.
- [ ] Tambah support bearer token mobile.
- [ ] Owner enforced.
- [ ] Only pending booking cancellable kecuali aturan web berbeda.
- [ ] Restore seats/available seat count jika perlu.
- [ ] Update payment status bila perlu.

### `POST /api/bookings/expire`

Tasks:

- [ ] Audit route existing.
- [ ] Tentukan apakah endpoint user-call atau server scheduler.
- [ ] Pending only.
- [ ] Owner enforced jika user-call.
- [ ] Payment status ikut expired.
- [ ] Restore seats/available seat count sesuai aturan bisnis.

## Milestone 7 - Payment compatibility

### `POST /api/midtrans/create-transaction`

Tasks:

- [ ] Audit route existing.
- [ ] Tambah support bearer token mobile.
- [ ] Owner enforced.
- [ ] Booking harus pending.
- [ ] Amount dari booking server-side, bukan body client.
- [ ] Return `snapToken`.
- [ ] Return `redirectUrl`.
- [ ] Pastikan webhook tetap server-to-server.

Manual test:

- [ ] Pending booking owner bisa create transaction.
- [ ] Paid booking ditolak.
- [ ] Non-owner ditolak.
- [ ] Response punya redirect URL.

## Milestone 8 - Profile endpoints

### `GET /api/mobile/profile`

Tasks:

- [ ] Buat atau reuse route `src/app/api/mobile/profile/route.ts`.
- [ ] `GET` memakai `requireMobileUser`.
- [ ] Return serialized profile.

### `PATCH /api/mobile/profile`

Tasks:

- [ ] Parse `fullName`.
- [ ] Parse `phone`.
- [ ] Validate fullName min 2.
- [ ] Validate phone Indonesia.
- [ ] Update only profile user token.
- [ ] Return updated profile.

Manual test:

- [ ] Valid update sukses.
- [ ] Full name 1 char ditolak.
- [ ] Phone invalid ditolak.
- [ ] Non-owner tidak bisa update profile lain.

### `POST /api/mobile/profile/avatar` optional

Tasks:

- [ ] Putuskan scope.
- [ ] Jika implement, parse multipart form-data.
- [ ] Validate max 2MB.
- [ ] Validate JPEG/PNG/WebP.
- [ ] Upload ke Supabase Storage.
- [ ] Update `avatar_url` profile.
- [ ] Return updated profile.

## Milestone 9 - Reschedule compatibility

### `POST /api/reschedule/initiate`

Tasks:

- [ ] Audit route existing.
- [ ] Tambah support bearer token mobile.
- [ ] Owner enforced.
- [ ] Booking harus paid.
- [ ] Max 2x reschedule.
- [ ] Minimal 24 jam sebelum departure.
- [ ] New flight exists.
- [ ] New flight same route.
- [ ] New flight same seat class.
- [ ] Hitung price difference.
- [ ] Tambah fee Rp50.000.
- [ ] Hitung credit/amount due server-side.
- [ ] Return quote/result shape cocok Flutter.

### `POST /api/reschedule/pay`

Tasks:

- [ ] Audit route existing.
- [ ] Tambah support bearer token mobile.
- [ ] Owner enforced.
- [ ] Jika amount due > 0, return payment info/redirect.
- [ ] Jika amount due 0, complete reschedule sesuai aturan.

### `POST /api/reschedule/cancel`

Tasks:

- [ ] Audit route existing.
- [ ] Tambah support bearer token mobile.
- [ ] Owner enforced.
- [ ] Only pending reschedule cancellable.

### `POST /api/reschedule/expire`

Tasks:

- [ ] Audit route existing.
- [ ] Pending only.
- [ ] Owner enforced jika user-call atau service-role jika scheduled.

## Milestone 10 - Flutter remote integration handoff

Checklist setelah backend P0 siap:

- [ ] Update Flutter env docs dengan backend URL final.
- [ ] Buat repository abstraction di Flutter.
- [ ] Implement Dio auth interceptor.
- [ ] Implement secure token storage.
- [ ] Implement remote Google OAuth login.
- [ ] Implement remote home bootstrap.
- [ ] Implement remote flight search.
- [ ] Implement remote my bookings list/detail.
- [ ] Implement remote profile get/update.
- [ ] Switch mode via `--dart-define=BACKEND_MODE=remote`.
- [ ] Pertahankan mock mode untuk demo/test.
- [ ] Tambah integration smoke checklist.

## Definition of Done backend mobile API

Endpoint P0 dianggap ready jika:

- [ ] Semua endpoint P0 tersedia.
- [ ] Semua endpoint P0 punya owner/auth enforcement.
- [ ] Semua endpoint P0 memakai response JSON konsisten.
- [ ] Manual API test P0 lulus.
- [ ] Website existing tidak regress.
- [ ] Flutter remote mode bisa login, search, booking, payment init, my bookings, dan profile minimal.
- [ ] API gap tersisa dicatat di docs.

## Catatan implementasi masa depan

- Jangan ubah `D:\SkyTicket` dari repo Flutter kecuali user sudah mengizinkan eksplisit.
- Saat izin sudah diberikan, mulai dari Milestone 1 dan commit per milestone kecil.
- Untuk perubahan outward-facing seperti payment/Midtrans, konfirmasi lagi sebelum menjalankan test yang menyentuh layanan eksternal.
