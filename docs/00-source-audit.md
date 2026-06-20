# 00 - Source Audit SkyTicket

## Ringkasan

Folder referensi: `D:\SkyTicket`

SkyTicket adalah website pemesanan tiket pesawat berbasis **Next.js 14 App Router**, **React 18**, **TypeScript**, **Tailwind CSS**, **Radix UI**, **Supabase**, dan **Midtrans**. Project ini memiliki fitur publik/user, payment, e-ticket, reschedule, profile, serta admin panel untuk mengelola penerbangan, maskapai, dan bandara.

Folder Flutter target saat ini, sesuai instruksi terakhir user: `D:\SkyTicketApp`.

## Teknologi/framework website SkyTicket

Berdasarkan `D:/SkyTicket/package.json`:

- Framework: Next.js `14.2.35`
- UI: React `18`, TypeScript
- Styling: Tailwind CSS, tailwindcss-animate
- UI primitives: Radix UI
- Backend/data/auth: Supabase SSR dan Supabase JS
- Payment gateway: Midtrans
- State web: Zustand
- Animation: Framer Motion
- Date formatting: date-fns
- Icon: lucide-react
- QR/e-ticket: react-qrcode-logo
- Rate limiting: Upstash Redis
- PWA: manifest dan service worker

Script website:

```bash
npm run dev
npm run build
npm run start
npm run lint
```

## Struktur folder penting `D:\SkyTicket`

```text
D:\SkyTicket
├── package.json
├── README.md
├── next.config.mjs
├── tailwind.config.ts
├── tsconfig.json
├── public/
│   ├── manifest.json
│   ├── sw.js
│   └── icons/
└── src/
    ├── app/
    │   ├── page.tsx
    │   ├── flights/
    │   ├── booking/[flightId]/
    │   ├── payment/[bookingId]/
    │   ├── payment/status/[bookingId]/
    │   ├── my-bookings/
    │   ├── profile/
    │   ├── reschedule/[bookingId]/
    │   ├── admin/
    │   ├── api/
    │   └── auth/callback/
    ├── components/
    │   ├── admin/
    │   ├── booking/
    │   ├── flights/
    │   ├── home/
    │   ├── layout/
    │   ├── my-bookings/
    │   ├── payment/
    │   ├── profile/
    │   ├── reschedule/
    │   └── ui/
    ├── lib/
    │   ├── supabase/
    │   ├── constants.ts
    │   ├── env.ts
    │   ├── types.ts
    │   └── utils.ts
    └── middleware.ts
```

## Daftar halaman website

### User/public

| Route Website | File Sumber |
|---|---|
| `/` | `src/app/page.tsx` |
| `/login` | `src/app/(auth)/login/page.tsx` |
| `/flights` | `src/app/flights/page.tsx` |
| `/booking/[flightId]` | `src/app/booking/[flightId]/page.tsx` |
| `/payment/[bookingId]` | `src/app/payment/[bookingId]/page.tsx` |
| `/payment/status/[bookingId]` | `src/app/payment/status/[bookingId]/page.tsx` |
| `/my-bookings` | `src/app/my-bookings/page.tsx` |
| `/my-bookings/[bookingId]` | `src/app/my-bookings/[bookingId]/page.tsx` |
| `/profile` | `src/app/profile/page.tsx` |
| `/reschedule/[bookingId]` | `src/app/reschedule/[bookingId]/page.tsx` |

### Admin

| Route Website | File Sumber |
|---|---|
| `/admin/login` | `src/app/admin/login/page.tsx` |
| `/admin` | `src/app/admin/(dashboard)/page.tsx` |
| `/admin/flights` | `src/app/admin/(dashboard)/flights/page.tsx` |
| `/admin/flights/new` | `src/app/admin/(dashboard)/flights/new/page.tsx` |
| `/admin/flights/[flightId]` | `src/app/admin/(dashboard)/flights/[flightId]/page.tsx` |
| `/admin/airlines` | `src/app/admin/(dashboard)/airlines/page.tsx` |
| `/admin/airlines/new` | `src/app/admin/(dashboard)/airlines/new/page.tsx` |
| `/admin/airlines/[airlineId]` | `src/app/admin/(dashboard)/airlines/[airlineId]/page.tsx` |
| `/admin/airports` | `src/app/admin/(dashboard)/airports/page.tsx` |
| `/admin/airports/new` | `src/app/admin/(dashboard)/airports/new/page.tsx` |
| `/admin/airports/[airportId]` | `src/app/admin/(dashboard)/airports/[airportId]/page.tsx` |

## Daftar route/API endpoint

| Method | Endpoint | Fungsi |
|---|---|---|
| GET | `/auth/callback` | Callback Supabase auth/OAuth |
| POST | `/api/bookings/create` | Membuat booking dan passenger |
| POST | `/api/bookings/cancel` | Membatalkan booking |
| POST | `/api/bookings/expire` | Mengubah booking pending menjadi expired |
| GET | `/api/flights/[flightId]/seats` | Mengambil seat layout dan seat availability |
| POST | `/api/midtrans/create-transaction` | Membuat transaksi Midtrans Snap |
| POST | `/api/midtrans/notification` | Webhook notifikasi Midtrans |
| GET | `/api/tickets/[bookingId]/pdf` | Menghasilkan e-ticket HTML, bukan PDF binary |
| POST | `/api/reschedule/initiate` | Memulai proses reschedule |
| POST | `/api/reschedule/pay` | Membayar biaya reschedule |
| POST | `/api/reschedule/cancel` | Membatalkan reschedule pending |
| POST | `/api/reschedule/expire` | Meng-expire reschedule pending |

## Daftar fitur

- Home dengan hero section dan pencarian penerbangan.
- Search flight berdasarkan bandara asal, tujuan, tanggal/bulan, jumlah penumpang, kelas kursi.
- Popular routes.
- Flight results dengan filter airline, filter harga, filter waktu, sorting, pagination, dan grouping per tanggal ketika search per bulan.
- Login user.
- Booking flow:
  - ringkasan penerbangan
  - form penumpang
  - form kontak
  - seat selection opsional
  - booking summary
  - confirmation dialog
- Payment flow:
  - countdown pending booking
  - Midtrans Snap embed di web
  - realtime status update dari Supabase
- My bookings:
  - list booking
  - detail booking
  - cancel booking
  - continue payment
  - e-ticket
- Reschedule:
  - pilih penerbangan pengganti
  - hitung selisih harga
  - biaya reschedule
  - credit balance jika penerbangan lebih murah
  - payment jika ada amount due
- Profile:
  - edit nama
  - phone
  - avatar upload
- Admin:
  - login admin
  - dashboard
  - CRUD flights
  - CRUD airlines
  - CRUD airports

## Daftar menu

### Navbar/public

- Beranda -> `/`
- Cari Penerbangan / Cari -> `/#search` atau `/flights`
- Pesanan Saya -> `/my-bookings`
- Profil -> `/profile`
- Admin Panel -> `/admin`

### Admin sidebar

- Dashboard -> `/admin`
- Penerbangan -> `/admin/flights`
- Maskapai -> `/admin/airlines`
- Bandara -> `/admin/airports`

## Daftar form

| Form | File sumber | Field utama |
|---|---|---|
| Search flight | `src/components/home/search-form.tsx` | from, to, date/month, passengers, seatClass |
| Login user | `src/app/(auth)/login/page.tsx` | email, password/OAuth flow |
| Booking passenger | `src/components/booking/passenger-form.tsx` | full_name, id_type, id_number |
| Booking contact | `src/components/booking/contact-form.tsx` | contactEmail, contactPhone |
| Seat selection | `src/components/booking/seat-selection.tsx`, `seat-map.tsx` | selected seat per passenger |
| Profile | `src/components/profile/profile-form.tsx` | full_name, phone, avatar |
| Admin airport | `src/components/admin/airport-form.tsx` | code, name, city |
| Admin airline | `src/components/admin/airline-form.tsx` | code, name, logo |
| Admin flight | `src/components/admin/flight-form.tsx` | airline, flight number, airports, time, price, class |

## Daftar validasi

- Search:
  - asal wajib
  - tujuan wajib
  - asal dan tujuan tidak boleh sama
  - passenger 1 sampai 5
- Booking passenger:
  - `full_name` minimal 3, maksimal 100 karakter
  - `id_type` hanya `ktp` atau `paspor`
  - `id_number` 6 sampai 20 karakter
- Booking contact:
  - email wajib dan harus regex email valid
  - phone wajib dan setelah dibersihkan harus cocok `^(\+62|62|0)8\d{7,12}$`
- Booking:
  - total price harus lebih dari 0
  - seat selection opsional jika layout tidak tersedia
- Profile:
  - full name minimal 2 karakter
  - avatar max 2MB
  - avatar type: JPEG, PNG, WebP
- Admin airport:
  - code wajib, uppercase, 3 karakter
  - name wajib
  - city wajib
- Admin airline:
  - code wajib
  - name wajib
  - logo disimpan sebagai `{CODE}.png` di Supabase Storage bucket `airlines`
- Admin flight:
  - airline wajib
  - flight number wajib
  - departure airport wajib
  - arrival airport wajib
  - departure dan arrival airport tidak boleh sama
  - departure_time wajib
  - arrival_time wajib dan harus setelah departure_time
  - price lebih dari 0
  - seat_class `economy` atau `business`
- Reschedule:
  - booking harus paid
  - maksimal 2 kali reschedule
  - minimal 24 jam sebelum keberangkatan
  - rute dan seat class sama
  - reschedule fee Rp50.000

## Daftar role user

- `user`: pengguna biasa, dapat search, booking, payment, my bookings, profile, reschedule.
- `admin`: admin panel, CRUD flights/airlines/airports, melihat data admin.

## Daftar model/entity

Berdasarkan `src/lib/types.ts`:

- `Airport`
- `Airline`
- `Flight`
- `AircraftType`
- `SeatLayout`
- `SeatLayoutRow`
- `FlightSeat`
- `Profile`
- `Booking`
- `BookingWithDetails`
- `Passenger`
- `PassengerInput`
- `Payment`
- `Reschedule`
- `RescheduleWithDetails`
- `RescheduleInitResult`

Enum/type:

- `UserRole = 'user' | 'admin'`
- `BookingStatus = 'pending' | 'paid' | 'cancelled' | 'expired' | 'rescheduling'`
- `PaymentStatus = 'pending' | 'settlement' | 'capture' | 'deny' | 'cancel' | 'expire' | 'failure'`
- `SeatClass = 'economy' | 'business'`
- `RescheduleStatus = 'pending' | 'completed' | 'failed'`
- `TimeFilter = 'pagi' | 'siang' | 'malam'`
- `SortOption = 'price_asc' | 'price_desc' | 'departure_asc' | 'duration_asc'`

## Daftar database/migration/table

Berdasarkan `src/lib/supabase/schema.sql` dan `seed.sql`:

- `profiles`
- `airports`
- `airlines`
- `aircraft_types`
- `flights`
- `flight_seats`
- `bookings`
- `passengers`
- `payments`
- `reschedules`

RPC/function penting:

- `handle_new_user()`
- `is_admin()`
- `decrement_seats(p_flight_id, p_count)`
- `restore_seats(p_flight_id, p_count)`
- `expire_stale_bookings()`
- `cancel_booking(p_booking_id, p_user_id)`
- `expire_booking(p_booking_id)`
- RPC lain yang digunakan app: `assign_seats`, `complete_reschedule`, `expire_reschedule`.

## Daftar asset penting

- `public/icons/icon-192.png`
- `public/icons/icon-512.png`
- `public/icons/icon.svg`
- `src/app/icon.svg`
- `src/app/fonts/GeistVF.woff`
- `src/app/fonts/GeistMonoVF.woff`
- `public/manifest.json`
- `public/sw.js`

Catatan: logo maskapai tidak semuanya berada di repo lokal; website mengambil dari Supabase Storage.

## Catatan penting audit

- Website bukan MVC tradisional; tidak ada controller/model backend klasik. Handler server berada di `src/app/api/**`.
- Banyak CRUD admin dan read data menggunakan Supabase client langsung, bukan REST API khusus mobile.
- Flutter app memakai mock/local repository terlebih dahulu untuk menjaga seluruh flow tetap bisa berjalan.
- Endpoint yang sudah ada tetap didokumentasikan untuk integrasi Dio.
- Midtrans web menggunakan JavaScript Snap embed; Flutter butuh pendekatan berbeda untuk production.
- Endpoint `/api/tickets/[bookingId]/pdf` mengembalikan HTML e-ticket, bukan file PDF binary.
- Source `D:\SkyTicket` tidak boleh diubah.