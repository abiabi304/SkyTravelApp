# SkyTravel App

SkyTravel App adalah aplikasi Flutter **user-only** hasil migrasi fitur pengguna dari website SkyTicket di `D:\SkyTicket`.

Target project:

```text
D:\SkyTicketApp
```

## Scope

Flutter app hanya untuk user. Admin tetap berada di website SkyTicket dan tidak dibuat di Flutter.

Fitur user yang sudah dibuat:

- Login user mock
- Home search
- Popular routes
- Flight results
- Booking form penumpang/kontak
- Seat map visual
- Payment countdown dan auto-expire mock
- My bookings
- Booking detail / e-ticket
- Profile edit nama/telepon
- Reschedule dengan eligibility, fee, credit, amount due, dan confirmation dialog

## Stack

- Flutter stable
- Dart
- Material 3
- GoRouter
- Riverpod
- Dio
- flutter_secure_storage
- shared_preferences
- cached_network_image
- intl
- flutter_lints

## Arsitektur

```text
lib/
├── app/      # app root, router, theme
├── core/     # constants, models, providers, network, storage, utils, widgets
└── features/ # user features
```

Data saat ini berjalan dengan mock/local repository via Riverpod. Endpoint SkyTicket yang sudah ada tetap didokumentasikan di `docs/05-api-contract.md`; endpoint mobile yang belum tersedia dilacak di `docs/09-mobile-api-endpoint-plan.md`, panduan implementasi Next.js tersedia di `docs/10-nextjs-mobile-api-implementation-guide.md`, task granular backend ada di `docs/11-backend-mobile-api-task-checklist.md`, dan contoh response JSON ada di `docs/api-fixtures/` untuk integrasi Dio lanjutan.

## Commands

```powershell
cd D:\SkyTicketApp
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Run mock mode:

```powershell
flutter run -d chrome --dart-define=BACKEND_MODE=mock
```

Remote mode jika SkyTicket backend berjalan lokal:

```powershell
flutter run -d chrome --dart-define=BACKEND_MODE=remote --dart-define=API_BASE_URL=http://localhost:3000
```

## Dokumentasi

- [`docs/00-source-audit.md`](docs/00-source-audit.md) — audit website SkyTicket
- [`docs/01-feature-mapping.md`](docs/01-feature-mapping.md) — mapping fitur web ke Flutter user-only app
- [`docs/02-app-plan.md`](docs/02-app-plan.md) — rencana implementasi
- [`docs/03-task-checklist.md`](docs/03-task-checklist.md) — checklist task
- [`docs/04-architecture.md`](docs/04-architecture.md) — arsitektur aplikasi
- [`docs/05-api-contract.md`](docs/05-api-contract.md) — kontrak API dan mock plan
- [`docs/06-ui-screen-list.md`](docs/06-ui-screen-list.md) — daftar screen Flutter
- [`docs/07-testing-plan.md`](docs/07-testing-plan.md) — rencana testing
- [`docs/08-run-guide.md`](docs/08-run-guide.md) — panduan run
- [`docs/09-mobile-api-endpoint-plan.md`](docs/09-mobile-api-endpoint-plan.md) — rencana endpoint mobile Next.js yang belum tersedia
- [`docs/10-nextjs-mobile-api-implementation-guide.md`](docs/10-nextjs-mobile-api-implementation-guide.md) — panduan teknis implementasi endpoint mobile di Next.js
- [`docs/11-backend-mobile-api-task-checklist.md`](docs/11-backend-mobile-api-task-checklist.md) — checklist granular implementasi backend mobile API
- [`docs/api-fixtures/`](docs/api-fixtures/) — contoh response JSON endpoint mobile untuk mock/test remote repository

## Catatan

- Folder `D:\SkyTicket` hanya referensi dan tidak boleh diubah.
- Admin hanya di website SkyTicket.
- Midtrans Snap di website berbasis JavaScript; Flutter production butuh strategi tambahan seperti URL launcher/WebView.
- Avatar upload native membutuhkan package tambahan seperti file picker/image picker.
