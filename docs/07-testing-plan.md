# 07 - Testing Plan

## Tujuan testing

Memastikan SkyTravel App user-only meniru fitur utama pengguna SkyTicket Web: search, booking, seat map, payment countdown/status, my bookings, e-ticket, profile edit, dan reschedule.

Admin tidak dites di Flutter karena admin hanya ada di website SkyTicket.

## Command testing

```powershell
cd D:\SkyTicketApp
flutter pub get
dart format .
flutter analyze
flutter test
flutter run -d chrome
```

## Cara testing manual

1. Jalankan app:

```powershell
cd D:\SkyTicketApp
flutter run -d chrome
```

2. Buka Home.
3. Cari penerbangan CGK -> DPS.
4. Pilih penerbangan.
5. Jika diminta login pada mode mock, login dengan email mock `user@skytravel.test` dan password bebas. Untuk production, auth target adalah Google OAuth via Supabase.
6. Isi booking form.
7. Pilih seat.
8. Konfirmasi booking.
9. Lihat payment countdown.
10. Simulasikan pembayaran berhasil.
11. Buka Pesanan Saya dan e-ticket.
12. Coba reschedule dari booking paid.
13. Edit profil dan pastikan data tersimpan.

## Skenario login user

Mode mock saat ini:

- Buka `/login`.
- Isi email `user@skytravel.test`.
- Isi password apa pun pada mode mock.
- Klik masuk.
- Ekspektasi: user masuk dan diarahkan ke home.

Target production:

- User masuk dengan Google OAuth via Supabase.
- Backend endpoint mobile memvalidasi bearer token Supabase.
- Email/password register/login manual tidak menjadi target v1.

## Guard user route

- Logout.
- Buka `/booking/:flightId`, `/payment/:bookingId`, `/my-bookings`, `/profile`, atau `/reschedule/:bookingId`.
- Ekspektasi: halaman menunjukkan login required.

## Skenario Home/Search

- Asal kosong -> validasi snackbar.
- Tujuan kosong -> validasi snackbar.
- Asal sama dengan tujuan -> validasi snackbar.
- Passenger 1 sampai 5.
- Tanggal bisa dipilih via date picker.
- Search menampilkan route `/flights`.

## Skenario Flight results

- Hasil muncul berdasarkan mock query.
- Flight card menampilkan airline, flight number, route, duration, date, available seats, dan price.
- Tombol pilih membuka booking.

## Skenario Booking

- Nama kurang dari 3 karakter -> error.
- ID number kurang dari 6 karakter -> error.
- Email salah -> error.
- Phone bukan format Indonesia -> error.
- KTP/Paspor bisa dipilih.
- Seat map muncul.
- Seat unavailable tidak bisa dipilih.
- Seat available bisa dipilih.
- Extra legroom menambah harga.
- Total berubah sesuai seat modifier.
- Confirmation dialog muncul sebelum booking dibuat.

## Skenario Payment

- Payment page menunjukkan total dan booking code.
- Countdown berjalan per detik.
- Jika countdown habis, booking menjadi expired dan tombol bayar disabled.
- Jika klik simulasi bayar, booking menjadi paid dan navigasi ke detail booking.

## Skenario My Bookings / E-ticket

- Pesanan tampil di list.
- Detail menampilkan booking code, route, passenger, seat, total, dan status.
- Booking pending bisa lanjut bayar atau cancel.
- Booking paid bisa reschedule.

## Skenario Profile

- Nama kosong/1 karakter -> error.
- Telepon invalid -> error.
- Nama dan telepon valid -> simpan berhasil.
- Logout menghapus session mock dan kembali ke home.

## Skenario Reschedule

- Booking non-paid tidak boleh reschedule.
- Booking dengan `rescheduleCount >= 2` tidak boleh reschedule.
- Flight kurang dari 24 jam tidak boleh reschedule.
- Replacement flight harus same route dan same class.
- Amount due dihitung dari price difference + Rp50.000 - credit balance.
- Confirmation dialog muncul sebelum reschedule.

## Unit/widget test yang sudah ada

- Validator email/phone/passenger/id/profile di `test/validators_test.dart`.
- Flight search filter/sort, reschedule quote, booking creation state transition, dan payment expiry state di `test/app_controller_test.dart`.
- Smoke app start, auth redirect protected route -> login -> return path, direct deep link protected route, dan seat map selection state di `test/widget_test.dart`.

## Rencana unit/widget test lanjutan

- Tambahkan coverage manual/automated untuk integrasi remote API saat backend mobile tersedia.
