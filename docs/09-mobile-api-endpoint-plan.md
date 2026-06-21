# 09 - Mobile API Endpoint Plan

Dokumen ini menyiapkan daftar endpoint yang perlu dibuat di project Next.js SkyTicket agar SkyTravel Flutter App bisa berpindah dari mock/local state ke remote/API production. Panduan teknis implementasi route handler Next.js ada di `docs/10-nextjs-mobile-api-implementation-guide.md`; task granular per milestone ada di `docs/11-backend-mobile-api-task-checklist.md`; contoh response JSON ada di `docs/api-fixtures/`.

## Scope dan aturan

- Target implementasi endpoint berada di project website/backend Next.js: `D:\SkyTicket`.
- Repository Flutter ini tetap menjadi tempat tracking kebutuhan mobile API.
- Flutter app tetap **user-only**. Jangan membuat endpoint admin untuk kebutuhan Flutter user app.
- Endpoint existing Next.js tetap dipakai bila sudah cocok.
- Endpoint baru disarankan berada di namespace:

```text
/api/mobile/**
```

- Auth mobile disarankan memakai bearer token dari Supabase session/JWT:

```http
Authorization: Bearer <access_token>
```

- Response error disarankan konsisten:

```json
{
  "error": "Pesan error untuk user/developer"
}
```

## Ringkasan status endpoint

| Area | Endpoint | Status | Prioritas | Catatan |
|---|---|---:|---:|---|
| Auth | Google OAuth via Supabase | Client | P0 | Login/register user mobile memakai Google OAuth seperti SkyTicket. |
| Auth | `GET /api/mobile/me` | Planned | P0 | Bootstrap session/profile dari bearer token Supabase. |
| Auth | `POST /api/mobile/auth/logout` | Optional | P2 | Invalidate/clear session jika dibutuhkan; Flutter dapat logout client-side. |
| Home | `GET /api/mobile/home/bootstrap` | Planned | P0 | Airports, airlines, popular routes, default search data. |
| Flights | `GET /api/mobile/flights/search` | Planned | P0 | Search/filter/sort flight list untuk app. |
| Seats | `GET /api/flights/{flightId}/seats` | Existing | P0 | Sudah ada; validasi response agar cocok mobile. |
| Bookings | `GET /api/mobile/bookings` | Planned | P0 | List Pesanan Saya. |
| Bookings | `GET /api/mobile/bookings/{bookingId}` | Planned | P0 | Detail booking/e-ticket data. |
| Bookings | `POST /api/bookings/create` | Existing | P0 | Sudah ada; perlu auth bearer/mobile compatibility. |
| Bookings | `POST /api/bookings/cancel` | Existing | P1 | Sudah ada; perlu auth bearer/mobile compatibility. |
| Bookings | `POST /api/bookings/expire` | Existing | P1 | Sudah ada; dapat tetap server-side action. |
| Payment | `POST /api/midtrans/create-transaction` | Existing | P0 | Flutter perlu pakai `redirectUrl`/WebView strategy. |
| Payment | `POST /api/midtrans/notification` | Existing | Backend | Webhook server-to-server, bukan dipanggil Flutter. |
| Tickets | `GET /api/tickets/{bookingId}/pdf` | Existing | P2 | Existing return HTML, bukan PDF binary. |
| Profile | `GET /api/mobile/profile` | Planned | P0 | Ambil profile user. |
| Profile | `PATCH /api/mobile/profile` | Planned | P0 | Update nama/phone. |
| Profile | `POST /api/mobile/profile/avatar` | Planned | P2 | Butuh file upload strategy dari Flutter. |
| Reschedule | `POST /api/reschedule/initiate` | Existing | P1 | Sudah ada; perlu auth bearer/mobile compatibility. |
| Reschedule | `POST /api/reschedule/pay` | Existing | P1 | Sudah ada; perlu payment strategy mobile. |
| Reschedule | `POST /api/reschedule/cancel` | Existing | P2 | Sudah ada. |
| Reschedule | `POST /api/reschedule/expire` | Existing | P2 | Sudah ada. |

## Checklist implementasi backend mobile

### Fase 0 - Persiapan kontrak

- [x] Strategi auth mobile v1: Google OAuth via Supabase, mengikuti SkyTicket.
- [ ] Tentukan detail implementasi Flutter OAuth: `supabase_flutter` Google provider/deep link atau package Google Sign-In yang menukar session Supabase.
- [ ] Tentukan helper server untuk membaca user dari `Authorization: Bearer <token>`.
- [ ] Samakan format response sukses/error untuk `/api/mobile/**`.
- [ ] Tambahkan CORS/config jika Flutter web/mobile butuh akses lintas origin.
- [ ] Pastikan endpoint user-only tidak membuka data user lain.

### Fase 1 - Auth dan bootstrap dasar

- [ ] Implement Google OAuth flow di Flutter dan simpan Supabase session.
- [ ] `GET /api/mobile/me`
- [ ] `GET /api/mobile/home/bootstrap`
- [ ] `GET /api/mobile/flights/search`

Acceptance criteria:

- [ ] Flutter bisa login Google OAuth dan menyimpan Supabase session/token.
- [ ] Flutter bisa refresh state awal tanpa mock airports/airlines/flights.
- [ ] Search CGK -> DPS mengembalikan list flight sesuai tanggal/kelas/passenger.

### Fase 2 - Booking dan My Bookings

- [ ] Sesuaikan `POST /api/bookings/create` agar menerima bearer token mobile.
- [ ] Sesuaikan `POST /api/bookings/cancel` agar menerima bearer token mobile.
- [ ] Sesuaikan `POST /api/bookings/expire` agar aman dipanggil sesuai owner booking.
- [ ] `GET /api/mobile/bookings`
- [ ] `GET /api/mobile/bookings/{bookingId}`
- [ ] Verifikasi `GET /api/flights/{flightId}/seats` cocok dengan model Flutter.

Acceptance criteria:

- [ ] Flutter bisa membuat booking remote.
- [ ] Booking pending muncul di Pesanan Saya.
- [ ] Detail booking memuat flight, passenger, payment, seat, total, status.
- [ ] Cancel hanya bisa untuk booking user terkait.

### Fase 3 - Payment dan ticket

- [ ] Sesuaikan `POST /api/midtrans/create-transaction` untuk bearer token mobile.
- [ ] Pastikan response berisi `snapToken` dan `redirectUrl`.
- [ ] Tentukan strategi Flutter untuk membuka payment: external URL, WebView, atau package Midtrans khusus.
- [ ] Evaluasi `GET /api/tickets/{bookingId}/pdf`: tetap HTML atau tambah PDF binary endpoint.

Acceptance criteria:

- [ ] Flutter bisa membuat transaksi payment untuk booking pending.
- [ ] Status payment/booking bisa berubah sesuai webhook Midtrans.
- [ ] E-ticket hanya bisa diakses oleh owner booking paid.

### Fase 4 - Profile

- [ ] `GET /api/mobile/profile`
- [ ] `PATCH /api/mobile/profile`
- [ ] `POST /api/mobile/profile/avatar` atau defer avatar upload.

Acceptance criteria:

- [ ] Flutter bisa load profile remote.
- [ ] Flutter bisa update nama dan nomor telepon.
- [ ] Avatar upload punya batas ukuran/type jika diaktifkan.

### Fase 5 - Reschedule

- [ ] Sesuaikan `POST /api/reschedule/initiate` untuk bearer token mobile.
- [ ] Sesuaikan `POST /api/reschedule/pay` untuk bearer token mobile.
- [ ] Sesuaikan `POST /api/reschedule/cancel` untuk bearer token mobile.
- [ ] Sesuaikan `POST /api/reschedule/expire` untuk bearer token mobile.
- [ ] Tambahkan endpoint list replacement flight jika logic existing belum cukup untuk Flutter.

Acceptance criteria:

- [ ] Booking paid bisa quote reschedule sesuai aturan.
- [ ] Max 2x reschedule enforced server-side.
- [ ] Minimal 24 jam sebelum departure enforced server-side.
- [ ] Same route/class enforced server-side.
- [ ] Fee, amount due, dan credit dihitung server-side.

## Detail kontrak endpoint planned

### Google OAuth mobile session

Login/register user mobile v1 mengikuti SkyTicket: **Google OAuth via Supabase**. Karena itu endpoint email/password `POST /api/mobile/auth/login` dan `POST /api/mobile/auth/register` tidak menjadi target v1.

Flutter bertanggung jawab untuk:

- [ ] Membuka Google OAuth melalui Supabase/mobile OAuth flow.
- [ ] Menerima Supabase `accessToken` dan `refreshToken`.
- [ ] Menyimpan token di `flutter_secure_storage`.
- [ ] Mengirim `Authorization: Bearer <accessToken>` ke endpoint backend.

Contoh session setelah Google OAuth tersedia di fixture:

```text
docs/api-fixtures/google-oauth-session.response.json
```

Rules:

- [ ] Backend mobile endpoint memvalidasi bearer token Supabase.
- [ ] Backend menolak role selain `user`.
- [ ] Flutter tidak membuat admin screen.

### `GET /api/mobile/me`

Headers:

```http
Authorization: Bearer <access_token>
```

Response:

```json
{
  "profile": {
    "id": "user-id",
    "fullName": "Budi Santoso",
    "email": "user@skytravel.test",
    "phone": "081234567890",
    "avatarUrl": null,
    "role": "user"
  }
}
```

### `GET /api/mobile/home/bootstrap`

Query: none.

Response:

```json
{
  "airports": [
    {"id": "cgk", "code": "CGK", "name": "Soekarno-Hatta International Airport", "city": "Jakarta", "country": "Indonesia"}
  ],
  "airlines": [
    {"id": "ga", "code": "GA", "name": "Garuda Indonesia", "logoUrl": null}
  ],
  "popularRoutes": [
    {
      "fromAirportId": "cgk",
      "toAirportId": "dps",
      "lowestPrice": 980000,
      "flightCount": 4
    }
  ]
}
```

### `GET /api/mobile/flights/search`

Query params:

```text
from=cgk
to=dps
date=2026-06-22
month=2026-06
searchByMonth=false
passengers=1
seatClass=economy
airlineIds=ga,qg
timeFilters=pagi,siang
maxPrice=1500000
sort=price_asc
page=1
limit=20
```

Response:

```json
{
  "items": [
    {
      "id": "flt-1",
      "airline": {"id": "ga", "code": "GA", "name": "Garuda Indonesia", "logoUrl": null},
      "flightNumber": "GA-401",
      "departureAirport": {"id": "cgk", "code": "CGK", "name": "Soekarno-Hatta International Airport", "city": "Jakarta", "country": "Indonesia"},
      "arrivalAirport": {"id": "dps", "code": "DPS", "name": "I Gusti Ngurah Rai International Airport", "city": "Denpasar", "country": "Indonesia"},
      "departureTime": "2026-06-22T08:15:00.000Z",
      "arrivalTime": "2026-06-22T10:10:00.000Z",
      "durationMinutes": 115,
      "price": 1250000,
      "seatClass": "economy",
      "availableSeats": 18
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 1,
    "hasMore": false
  }
}
```

Rules:

- [ ] `from` dan `to` wajib dan tidak boleh sama.
- [ ] `passengers` 1 sampai 5.
- [ ] `seatClass` hanya `economy` atau `business`.
- [ ] Sort support: `price_asc`, `price_desc`, `departure_asc`, `duration_asc`.
- [ ] Time filter support: `pagi`, `siang`, `malam`.

### `GET /api/mobile/bookings`

Headers:

```http
Authorization: Bearer <access_token>
```

Response:

```json
{
  "items": [
    {
      "id": "booking-id",
      "bookingCode": "SKY240601",
      "status": "paid",
      "totalPrice": 1250000,
      "passengerCount": 1,
      "flight": {
        "id": "flt-1",
        "flightNumber": "GA-401",
        "departureAirport": {"code": "CGK", "city": "Jakarta"},
        "arrivalAirport": {"code": "DPS", "city": "Denpasar"},
        "departureTime": "2026-06-22T08:15:00.000Z"
      }
    }
  ]
}
```

Rules:

- [ ] Return hanya booking milik user token.
- [ ] Default sort terbaru ke terlama.

### `GET /api/mobile/bookings/{bookingId}`

Response harus memuat detail untuk My Booking Detail/E-ticket:

```json
{
  "booking": {
    "id": "booking-id",
    "bookingCode": "SKY240601",
    "status": "paid",
    "totalPrice": 1250000,
    "passengerCount": 1,
    "contactEmail": "user@skytravel.test",
    "contactPhone": "081234567890",
    "expiresAt": null,
    "rescheduleCount": 0,
    "creditBalance": 0,
    "flight": {},
    "passengers": [],
    "payment": {}
  }
}
```

Rules:

- [ ] 404/403 jika booking bukan milik user token.

### `GET /api/mobile/profile`

Response sama dengan `profile` di `/api/mobile/me`.

### `PATCH /api/mobile/profile`

Request:

```json
{
  "fullName": "Budi Santoso",
  "phone": "081234567890"
}
```

Rules:

- [ ] `fullName` minimal 2 karakter.
- [ ] `phone` format Indonesia `^(\+62|62|0)8\d{7,12}$` setelah cleanup.

Response:

```json
{
  "profile": {
    "id": "user-id",
    "fullName": "Budi Santoso",
    "email": "user@skytravel.test",
    "phone": "081234567890",
    "avatarUrl": null,
    "role": "user"
  }
}
```

## Endpoint existing yang perlu audit compatibility mobile

- [ ] `POST /api/bookings/create`
  - [ ] Support `Authorization: Bearer <token>`.
  - [ ] Validate owner from token, not client-provided user id.
  - [ ] Include selected seat price modifier in server total.
  - [ ] Decrement available seats atomically.

- [ ] `POST /api/bookings/cancel`
  - [ ] Validate owner from token.
  - [ ] Restore seats if needed.
  - [ ] Only pending bookings can be cancelled unless business rule changes.

- [ ] `POST /api/bookings/expire`
  - [ ] Validate owner or use server scheduler/service role.
  - [ ] Mark pending booking expired and payment expired consistently.

- [ ] `GET /api/flights/{flightId}/seats`
  - [ ] Ensure response includes layout and seats compatible with Flutter `FlightSeat`.
  - [ ] Only expose seat availability needed by user app.

- [ ] `POST /api/midtrans/create-transaction`
  - [ ] Validate owner from token.
  - [ ] Return `snapToken` and `redirectUrl`.

- [ ] `POST /api/reschedule/initiate`
  - [ ] Validate owner from token.
  - [ ] Enforce paid status, max 2x, 24h, same route/class, fee.

- [ ] `POST /api/reschedule/pay`
  - [ ] Validate owner from token.
  - [ ] Return payment redirect info if amount due > 0.

## Flutter integration checklist setelah backend siap

- [ ] Buat repository interface per domain atau `AppRepository` abstraction.
- [ ] Tambah `RemoteAppRepository` memakai Dio.
- [ ] Simpan `accessToken`/`refreshToken` di `flutter_secure_storage`.
- [ ] Tambah Dio interceptor untuk `Authorization` header.
- [ ] Tambah unauthorized handler redirect ke `/login`.
- [ ] Pertahankan `MockAppRepository` untuk demo/offline.
- [ ] Tambah `--dart-define=BACKEND_MODE=remote` wiring penuh.
- [ ] Update test mock agar tidak bergantung backend real.

## Open decisions

- [x] Auth strategy final v1: Google OAuth via Supabase seperti SkyTicket; email/password login/register tidak menjadi target v1.
- [ ] Pilih payment strategy Flutter: external browser redirect, WebView, atau package Midtrans native.
- [ ] Putuskan apakah endpoint ticket tetap HTML atau ditambah PDF binary.
- [ ] Putuskan apakah avatar upload masuk scope mobile v1 atau ditunda.
