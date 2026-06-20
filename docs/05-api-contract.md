# 05 - API Contract

## Status API

SkyTicket Web memiliki beberapa API route Next.js, tetapi belum semua kebutuhan mobile tersedia sebagai REST endpoint. Karena itu SkyTravel App memakai mock/local repository sebagai default, dan menyiapkan kontrak Dio untuk endpoint yang sudah ada.

## Base URL

```text
--dart-define=API_BASE_URL=http://localhost:3000
```

Default di app:

```text
http://localhost:3000
```

## Auth/token

Website memakai Supabase SSR cookie session. Untuk Flutter mobile, kontrak production yang disarankan:

- access token disimpan di `flutter_secure_storage`
- refresh token disimpan di `flutter_secure_storage`
- request Dio menambahkan header:

```http
Authorization: Bearer <access_token>
```

Saat ini auth Flutter memakai mock session karena belum ada endpoint mobile auth khusus.

## Endpoint yang sudah ada di SkyTicket Web

### Create booking

```http
POST /api/bookings/create
Content-Type: application/json
Authorization: Bearer <token>
```

Request body:

```json
{
  "flightId": "flt-1",
  "passengers": [
    {
      "full_name": "Budi Santoso",
      "id_type": "ktp",
      "id_number": "3174090101010001"
    }
  ],
  "contactEmail": "budi@example.com",
  "contactPhone": "081234567890",
  "seatAssignments": {
    "0": "10A"
  }
}
```

Response sukses:

```json
{
  "bookingId": "booking-id"
}
```

Error umum:

```json
{
  "error": "Gagal membuat pesanan"
}
```

### Cancel booking

```http
POST /api/bookings/cancel
```

Request body:

```json
{
  "bookingId": "booking-id"
}
```

### Expire booking

```http
POST /api/bookings/expire
```

Request body:

```json
{
  "bookingId": "booking-id"
}
```

### Get flight seats

```http
GET /api/flights/{flightId}/seats
```

Response:

```json
{
  "layout": {
    "columns": ["A", "B", "C", null, "D", "E", "F"],
    "rows": [
      {"number": 10, "class": "economy", "extraLegroom": true}
    ]
  },
  "seats": [
    {
      "id": "seat-id",
      "flight_id": "flight-id",
      "seat_label": "10A",
      "seat_class": "economy",
      "seat_type": "window",
      "row_number": 10,
      "column_label": "A",
      "price_modifier": 75000,
      "is_available": true,
      "passenger_id": null
    }
  ]
}
```

### Create Midtrans transaction

```http
POST /api/midtrans/create-transaction
```

Request body:

```json
{
  "bookingId": "booking-id"
}
```

Response:

```json
{
  "snapToken": "midtrans-snap-token",
  "redirectUrl": "https://app.sandbox.midtrans.com/snap/v2/vtweb/..."
}
```

Catatan: Website memakai JavaScript Snap embed. Flutter membutuhkan strategi production berbeda seperti membuka redirect URL atau WebView. Dengan package yang diminta, pembukaan URL/WebView belum diimplementasikan penuh.

### Midtrans notification

```http
POST /api/midtrans/notification
```

Webhook server-to-server. Flutter app tidak boleh memanggil endpoint ini langsung.

### Ticket PDF/HTML

```http
GET /api/tickets/{bookingId}/pdf
```

Catatan: endpoint bernama `pdf`, tetapi audit menemukan response berupa HTML e-ticket styled, bukan file PDF binary.

### Reschedule initiate

```http
POST /api/reschedule/initiate
```

Request body:

```json
{
  "bookingId": "booking-id",
  "newFlightId": "flight-id"
}
```

Response:

```json
{
  "reschedule_id": "reschedule-id",
  "amount_due": 50000,
  "requires_payment": true,
  "new_total": 1300000,
  "price_difference": 0,
  "reschedule_fee": 50000
}
```

### Reschedule pay

```http
POST /api/reschedule/pay
```

Request body:

```json
{
  "rescheduleId": "reschedule-id"
}
```

### Reschedule cancel

```http
POST /api/reschedule/cancel
```

Request body:

```json
{
  "rescheduleId": "reschedule-id"
}
```

### Reschedule expire

```http
POST /api/reschedule/expire
```

Request body:

```json
{
  "rescheduleId": "reschedule-id"
}
```

## Endpoint mobile yang belum ada dan disarankan

Agar Flutter production tidak bergantung mock, tambahkan:

| Method | Endpoint | Kegunaan |
|---|---|---|
| POST | `/api/mobile/auth/login` | Login mobile |
| POST | `/api/mobile/auth/register` | Register mobile |
| POST | `/api/mobile/auth/logout` | Logout/invalidate token |
| GET | `/api/mobile/me` | Session/profile bootstrap |
| GET | `/api/mobile/home/bootstrap` | Airports, popular routes, home data |
| GET | `/api/mobile/flights/search` | Flight search/filter/sort |
| GET | `/api/mobile/bookings` | My bookings list |
| GET | `/api/mobile/bookings/{bookingId}` | Booking detail |
| GET | `/api/mobile/profile` | Profile detail |
| PATCH | `/api/mobile/profile` | Update profile |
| POST | `/api/mobile/profile/avatar` | Avatar upload |
| GET | `/api/mobile/admin/flights` | Admin list flights |
| POST | `/api/mobile/admin/flights` | Admin create flight |
| PATCH | `/api/mobile/admin/flights/{id}` | Admin update flight |
| GET | `/api/mobile/admin/airlines` | Admin list airlines |
| POST | `/api/mobile/admin/airlines` | Admin create airline |
| PATCH | `/api/mobile/admin/airlines/{id}` | Admin update airline |
| GET | `/api/mobile/admin/airports` | Admin list airports |
| POST | `/api/mobile/admin/airports` | Admin create airport |
| PATCH | `/api/mobile/admin/airports/{id}` | Admin update airport |

## Mock data yang digunakan sementara

- Airports: CGK, DPS, SUB, UPG, KNO
- Airlines: Garuda Indonesia, Lion Air, Citilink, Batik Air, AirAsia Indonesia
- Aircraft: Airbus A320 mock layout
- Flights: beberapa rute dan tanggal mock
- Seats: generated dari seat layout
- Booking: pending/paid/cancelled/expired/reschedule states
- Profile: user dan admin demo
- Payment: mock pending/settlement

## Rencana integrasi backend

1. Selesaikan UI dan flow Flutter dengan repository interface.
2. Tambahkan endpoint mobile di Next.js atau gunakan `supabase_flutter`.
3. Ganti mock repository menjadi remote repository per fitur.
4. Pertahankan Dio untuk endpoint server-only seperti Midtrans dan booking RPC wrapper.
5. Tambahkan handling token refresh dan unauthorized redirect.
