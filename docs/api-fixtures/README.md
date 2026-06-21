# Mobile API Response Fixtures

Folder ini berisi contoh response JSON untuk endpoint mobile SkyTicket yang direncanakan di `docs/09-mobile-api-endpoint-plan.md` dan panduan implementasi `docs/10-nextjs-mobile-api-implementation-guide.md`.

Fixture ini dipakai untuk:

- Menyamakan kontrak response antara Next.js backend dan Flutter app.
- Menjadi referensi saat membuat `RemoteAppRepository` berbasis Dio.
- Menjadi data contoh untuk test/mocking tanpa harus menunggu backend real.

## Daftar fixture

| File | Endpoint / Use case |
|---|---|
| `google-oauth-session.response.json` | Session/token shape setelah Google OAuth via Supabase |
| `me.response.json` | `GET /api/mobile/me` |
| `profile.response.json` | `GET /api/mobile/profile`, `PATCH /api/mobile/profile` |
| `home-bootstrap.response.json` | `GET /api/mobile/home/bootstrap` |
| `flights-search.response.json` | `GET /api/mobile/flights/search` sukses dengan data |
| `flights-search-empty.response.json` | `GET /api/mobile/flights/search` tanpa hasil |
| `seats.response.json` | `GET /api/flights/{flightId}/seats` |
| `booking-create.response.json` | `POST /api/bookings/create` |
| `booking-cancel.response.json` | `POST /api/bookings/cancel` |
| `booking-expire.response.json` | `POST /api/bookings/expire` |
| `bookings-list.response.json` | `GET /api/mobile/bookings` |
| `booking-detail.response.json` | `GET /api/mobile/bookings/{bookingId}` |
| `midtrans-create-transaction.response.json` | `POST /api/midtrans/create-transaction` |
| `ticket-html.response.json` | `GET /api/tickets/{bookingId}/pdf` existing HTML response note |
| `reschedule-initiate.response.json` | `POST /api/reschedule/initiate` |
| `reschedule-pay.response.json` | `POST /api/reschedule/pay` |
| `reschedule-complete.response.json` | Completed reschedule state example |
| `error.response.json` | Standard error response shape |

## Naming convention

- `*.response.json` berisi contoh response sukses/error.
- Gunakan camelCase untuk kontrak mobile baru.
- Untuk endpoint existing yang sudah memakai snake_case, fixture boleh mempertahankan snake_case agar kompatibilitas terlihat jelas.

## Catatan

- Fixture bukan source of truth database; ini contoh kontrak API.
- Jika backend final berubah, update fixture dan dokumen kontrak bersama-sama.
- Jangan menambahkan data sensitif atau token real ke fixture.
