# 03 - Task Checklist

Checklist ini mengikuti instruksi project dan scope terbaru: **Flutter app hanya untuk user**. Fitur admin tetap berada di website SkyTicket dan tidak dibuat di aplikasi Flutter.

- [x] Audit folder `D:\SkyTicket`
- [x] Identifikasi framework website lama
- [x] Identifikasi semua halaman
- [x] Identifikasi semua route
- [x] Identifikasi semua fitur
- [x] Identifikasi form dan validasi
- [x] Identifikasi database/model/API
- [x] Buat project Flutter di `D:\SkyTicketApp`
- [x] Setup dependencies Flutter
- [x] Setup Material 3 theme
- [x] Setup GoRouter
- [x] Setup Riverpod
- [x] Setup Dio client
- [x] Setup local storage
- [x] Copy/siapkan folder asset dari website ke Flutter
- [x] Buat screen auth user
- [x] Buat screen home
- [x] Buat screen ticket/travel
- [x] Buat screen booking
- [x] Buat screen payment jika ada
- [x] Buat screen profile
- [x] Admin tidak dibuat di Flutter karena admin hanya di website
- [x] Buat model data
- [x] Buat repository/service mock awal melalui Riverpod provider
- [x] Buat form validation
- [x] Buat seat map visual mock
- [x] Buat payment countdown dan auto-expire mock
- [x] Buat navigation user awal
- [x] Buat mock data jika API belum tersedia
- [x] Jalankan flutter pub get
- [x] Jalankan flutter analyze
- [x] Perbaiki error compile/analyze
- [x] Update README.md
- [x] Update dokumentasi final awal

## Task detail per fase

### Fase audit website

- [x] Baca `D:/SkyTicket/package.json`
- [x] Baca `D:/SkyTicket/src/lib/types.ts`
- [x] Baca middleware auth di `D:/SkyTicket/src/lib/supabase/middleware.ts`
- [x] Audit route user/public
- [x] Audit route admin sebagai referensi website saja
- [x] Audit API route handlers
- [x] Audit form booking/contact/profile
- [x] Audit form admin sebagai referensi, bukan target app
- [x] Audit schema Supabase dan seed data
- [x] Audit asset dan PWA files

### Fase setup Flutter

- [x] Buat project Flutter di `D:/SkyTicketApp`
- [x] Set project name `skytravelapp`
- [x] Tambah package wajib di `pubspec.yaml`
- [x] Buat folder `assets/images`, `assets/icons`, `assets/fonts`
- [x] Buat folder `docs`

### Fase core architecture

- [x] Buat `lib/app/app.dart`
- [x] Buat `lib/app/theme.dart`
- [x] Buat `lib/app/router.dart` lengkap untuk route user awal
- [x] Buat `lib/core/models.dart`
- [x] Buat `lib/core/providers.dart`
- [x] Buat `lib/core/network/dio_client.dart`
- [x] Buat `lib/core/storage/local_storage.dart`
- [x] Buat `lib/core/utils/formatters.dart`
- [x] Buat `lib/core/utils/validators.dart`
- [x] Buat reusable scaffold/widget awal

### Fase fitur user app

- [x] Auth mock user
- [x] Home search screen awal
- [x] Flight results screen awal
- [x] Booking flow screen dengan form penumpang/kontak
- [x] Payment screen dengan countdown expiry
- [x] My bookings screen awal
- [x] Booking detail/e-ticket screen awal
- [x] Profile screen dengan edit nama/telepon
- [x] Reschedule screen dengan eligibility, fee, credit, dan konfirmasi

### Fase fitur yang sengaja tidak dibuat

- [x] Admin login tidak dibuat di Flutter
- [x] Admin dashboard tidak dibuat di Flutter
- [x] Admin flights CRUD tidak dibuat di Flutter
- [x] Admin airlines CRUD tidak dibuat di Flutter
- [x] Admin airports CRUD tidak dibuat di Flutter

### Fase verifikasi

- [x] `flutter create` berhasil
- [x] `flutter pub get` berhasil saat create
- [x] `dart format .`
- [x] `flutter analyze`
- [x] `flutter test`
- [x] Smoke test `flutter run -d chrome`
