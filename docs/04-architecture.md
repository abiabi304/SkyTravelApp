# 04 - Architecture

## Tujuan arsitektur

SkyTravel App dibuat sebagai aplikasi Flutter **user-only** yang meniru fitur pengguna dari SkyTicket Web. Admin tetap berada di website dan tidak menjadi bagian dari arsitektur Flutter.

Arsitektur dibuat **feature-first** dengan clean architecture ringan agar mudah dikembangkan dari mode mock menjadi mode integrasi backend/Supabase penuh.

## Alasan memakai struktur feature-first

Website SkyTicket memiliki domain fitur user yang jelas:

- auth
- home/search
- flights/travel/ticket listing
- booking
- payment
- my bookings/e-ticket
- profile
- reschedule

Karena fitur-fitur tersebut memiliki UI, state, validasi, dan integrasi data masing-masing, struktur feature-first membuat setiap fitur mudah ditemukan dan dikembangkan tanpa mencampur semua screen di satu folder besar.

## Struktur folder target

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   └── theme.dart
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── storage/
│   ├── utils/
│   ├── widgets/
│   ├── models.dart
│   └── providers.dart
└── features/
    ├── auth/
    ├── home/
    ├── ticket/
    ├── travel/
    ├── booking/
    ├── payment/
    ├── profile/
    ├── my_bookings/
    ├── flights/
    └── reschedule/
```

Tidak ada `features/admin` di target final Flutter app.

## Pemisahan folder `app`, `core`, dan `features`

### `app`

Berisi konfigurasi level aplikasi:

- `app.dart`: root `MaterialApp.router`
- `router.dart`: route tree GoRouter user-only
- `theme.dart`: Material 3 theme dan brand style

### `core`

Berisi kode reusable lintas fitur:

- constants
- shared models/enums
- global providers/mock repository state
- network/Dio client
- secure storage/shared preferences
- formatter currency/date/time
- validator form
- reusable scaffold/card/widget

### `features`

Berisi screen dan komponen fitur user. Setiap fitur dapat dikembangkan menjadi:

```text
feature/
├── data/
├── domain/
└── presentation/
```

Untuk fase awal, struktur dibuat ringan agar tidak over-engineered.

## Alur data app

```text
Screen/Widget
  -> Riverpod Controller/Provider
    -> Repository/Service
      -> Mock data atau Dio API
        -> Model/Entity
          -> UI render
```

Saat ini app memakai mock/local repository di `core/providers.dart` untuk memastikan seluruh user flow dapat dibuat tanpa menunggu endpoint mobile tambahan.

## State management Riverpod

Riverpod digunakan untuk:

- session user
- daftar airport, airline, flight, seat
- search query
- booking list/detail
- payment status mock
- profile
- reschedule calculation

Provider utama saat ini:

- `appStateProvider`: `StateNotifierProvider<AppController, AppState>`

`AppController` menyimpan state mock dan operasi seperti:

- login user
- logout
- update profile
- update search
- search flights
- create booking
- mark booking paid
- cancel booking
- quote/complete reschedule

Admin CRUD tidak perlu ada di state Flutter app.

## Routing GoRouter

GoRouter meniru route user website:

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

Guard:

- protected user routes butuh login
- login route redirect ke home jika sudah login
- tidak ada admin route guard karena admin tidak dibuat di Flutter

## Network layer Dio

Dio client berada di:

```text
lib/core/network/dio_client.dart
```

Konfigurasi:

- base URL dari `--dart-define=API_BASE_URL`
- default `http://localhost:3000`
- timeout connect/receive
- JSON accept header
- interceptor log basic

Dio digunakan untuk endpoint website yang sudah ada, terutama booking, payment, seats, ticket, dan reschedule.

## Local storage

### `flutter_secure_storage`

Untuk data sensitif:

- access token
- refresh token
- session payload

### `shared_preferences`

Untuk preference non-sensitif:

- last route
- last search query
- filter/sort terakhir

## Mock/local repository

Mock dibutuhkan karena SkyTicket Web belum memiliki REST endpoint mobile lengkap untuk:

- Google OAuth mobile session/bootstrap profile
- home bootstrap
- flight search REST
- my bookings list/detail
- profile update REST

Mock data bukan dummy kosong; data dibuat berdasarkan audit seed/entity SkyTicket seperti airport CGK/DPS/SUB/UPG/KNO dan airline Garuda/Lion/Citilink/Batik/AirAsia.

## Integrasi backend lanjutan

Agar production-ready, pilihan integrasi:

1. Menambah endpoint REST mobile di Next.js (`/api/mobile/*`) untuk fitur user.
2. Menambahkan `supabase_flutter` untuk auth/database/storage langsung.
3. Tetap memakai Dio untuk custom server endpoints seperti Midtrans dan booking RPC wrapper.

Admin tetap dikelola di website, bukan di Flutter.
