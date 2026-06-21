# 06 - UI Screen List

Scope Flutter app: **user-only**. Admin tetap di website SkyTicket.

| Screen Flutter | Sumber Halaman Website | Route Flutter | Status | Catatan |
|---|---|---|---|---|
| `HomeScreen` | `src/app/page.tsx` | `/` | Implemented | Hero, search, popular routes. |
| `LoginScreen` | `src/app/(auth)/login/page.tsx` | `/login` | Implemented | Mock login user. |
| `FlightsScreen` | `src/app/flights/page.tsx` | `/flights` | Partial | Results dan filter/sort interaktif sudah ada; pagination/grouping bulanan belum penuh. |
| `BookingScreen` | `src/app/booking/[flightId]/page.tsx` | `/booking/:flightId` | Implemented | Passenger/contact form, seat map, summary, confirmation. |
| `PaymentScreen` | `src/app/payment/[bookingId]/page.tsx` | `/payment/:bookingId` | Implemented | Countdown, auto-expire, mock payment success. |
| `PaymentStatusScreen` | `src/app/payment/status/[bookingId]/page.tsx` | `/payment/status/:bookingId` | Partial | Reuses payment screen route behavior. |
| `MyBookingsScreen` | `src/app/my-bookings/page.tsx` | `/my-bookings` | Implemented | Daftar booking user. |
| `BookingDetailScreen` | `src/app/my-bookings/[bookingId]/page.tsx` | `/my-bookings/:bookingId` | Implemented | E-ticket, cancel, continue payment, reschedule. |
| `TicketScreen` | `src/components/my-bookings/e-ticket.tsx` | inside `/my-bookings/:bookingId` | Implemented | E-ticket card embedded in detail. |
| `ProfileScreen` | `src/app/profile/page.tsx` | `/profile` | Implemented | Edit nama/telepon dan logout. |
| `RescheduleScreen` | `src/app/reschedule/[bookingId]/page.tsx` | `/reschedule/:bookingId` | Implemented | Eligibility, replacement flights, fee/credit/confirmation. |
| Admin screens | `src/app/admin/**` | Tidak ada | Blocked | Admin tidak dibuat di app Flutter; admin tetap di website. |

## Navigasi utama mobile

Bottom navigation Flutter:

- Beranda -> `/`
- Cari -> `/flights`
- Pesanan -> `/my-bookings`
- Profil -> `/profile`

Tidak ada tombol Login/Keluar di kanan atas AppBar. Login muncul saat user mengakses fitur protected, logout berada di halaman Profil.
