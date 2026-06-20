# 08 - Run Guide

## Lokasi project

Project Flutter dibuat di:

```text
D:\SkyTicketApp
```

Source website referensi tetap berada di:

```text
D:\SkyTicket
```

Source website tidak boleh diubah.

## Prasyarat

- Flutter stable tersedia di environment.
- Dart sesuai versi Flutter.
- Chrome tersedia untuk menjalankan Flutter web.
- Android Studio/Xcode/Windows toolchain hanya diperlukan jika menjalankan platform terkait.

## Perintah utama

```powershell
cd D:\SkyTicketApp
flutter pub get
flutter run
flutter run -d chrome
flutter analyze
flutter test
```

## Perintah format

```powershell
cd D:\SkyTicketApp
dart format .
```

## Menjalankan mode mock

Mode default app saat ini adalah mock/local data.

```powershell
cd D:\SkyTicketApp
flutter run -d chrome --dart-define=BACKEND_MODE=mock
```

## Menjalankan mode remote/API

Jika backend Next.js SkyTicket berjalan di localhost port 3000:

```powershell
cd D:\SkyTicketApp
flutter run -d chrome --dart-define=BACKEND_MODE=remote --dart-define=API_BASE_URL=http://localhost:3000
```

Catatan: belum semua fitur website memiliki endpoint REST mobile. Mode remote penuh membutuhkan endpoint tambahan atau integrasi Supabase Flutter.

## Troubleshooting

### `flutter` tidak dikenali

Pastikan Flutter sudah ditambahkan ke PATH.

```powershell
flutter --version
```

### Dependency gagal

Jalankan:

```powershell
flutter clean
flutter pub get
```

### Chrome device tidak muncul

Cek device:

```powershell
flutter devices
```

### API tidak tersambung

Pastikan website SkyTicket berjalan:

```powershell
cd D:\SkyTicket
npm run dev
```

Lalu jalankan app dengan:

```powershell
cd D:\SkyTicketApp
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

### Payment tidak membuka Midtrans

Website memakai Midtrans Snap JavaScript embed. Flutter perlu package tambahan seperti URL launcher/WebView untuk experience production. Pada stack yang diminta, flow payment saat ini diperlakukan sebagai kontrak/mock status.
