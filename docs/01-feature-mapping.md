# 01 - Feature Mapping

Scope Flutter app: **user-only mobile app**. Fitur admin tetap berada di website SkyTicket dan tidak dibuat di Flutter.

| Fitur Website | File Sumber Website | Screen Flutter | Status | Catatan |
|---|---|---|---|---|
| Home hero dan search | `src/app/page.tsx`, `src/components/home/hero-section.tsx`, `search-form.tsx` | `HomeScreen` | Implemented | Hero mobile, search from/to/date/passenger/class, popular routes mock. |
| Popular routes | `src/components/home/popular-routes.tsx` | `HomeScreen` | Implemented | Menggunakan data mock flight SkyTicket. |
| Flight results | `src/app/flights/page.tsx`, `src/components/flights/flight-results.tsx` | `FlightsScreen` | Partial | Menampilkan hasil berdasarkan query mock; filter/sort sudah interaktif, pagination/grouping bulanan belum penuh. |
| Flight card | `src/components/flights/flight-card.tsx` | `FlightCard` | Implemented | Airline, route, time, duration, available seats, price, CTA. |
| Flight filters | `src/components/flights/flight-filter.tsx` | `FlightsScreen` filter panel | Implemented | Filter maskapai, waktu berangkat, dan harga maksimal sudah interaktif. |
| Flight sort | `src/components/flights/flight-sort.tsx` | `FlightsScreen` sort dropdown | Implemented | Sort harga termurah/termahal, berangkat paling awal, dan durasi tercepat. |
| User login | `src/app/(auth)/login/page.tsx` | `LoginScreen` | Implemented | Mock user auth; real Supabase/mobile auth deferred. |
| Auth middleware/guards | `src/lib/supabase/middleware.ts` | Screen-level guard | Partial | Protected user route menampilkan login required; GoRouter redirect penuh belum kompleks. |
| Booking page | `src/app/booking/[flightId]/page.tsx` | `BookingScreen` | Implemented | Passenger/contact form, seat map, summary, confirmation dialog. |
| Booking passenger form | `src/components/booking/passenger-form.tsx` | `BookingScreen` | Implemented | Nama, KTP/Paspor, nomor identitas, validasi. |
| Booking contact form | `src/components/booking/contact-form.tsx` | `BookingScreen` | Implemented | Email dan nomor telepon Indonesia. |
| Seat selection | `src/components/booking/seat-selection.tsx`, `seat-map.tsx` | `_SeatMap` | Implemented | Layout A/B/C aisle D/E/F, available/unavailable, extra legroom, price modifier. |
| Booking summary | `src/components/booking/booking-summary.tsx` | `BookingScreen` | Implemented | Harga tiket, tambahan seat, total. |
| Create booking API | `src/app/api/bookings/create/route.ts` | `AppController.createBooking` | Partial | Mock repository; Dio contract didokumentasikan. |
| Payment page | `src/app/payment/[bookingId]/page.tsx`, `payment-page.tsx` | `PaymentScreen` | Implemented | Countdown, expiry, status, payment mock. |
| Payment status | `src/app/payment/status/[bookingId]/page.tsx` | `PaymentScreen` | Partial | Route diarahkan ke payment screen/status same flow. |
| Midtrans transaction | `src/app/api/midtrans/create-transaction/route.ts` | Future Dio service | Planned | Contract documented; mock payment currently used. |
| Midtrans webhook | `src/app/api/midtrans/notification/route.ts` | Backend only | Blocked | Tidak dipanggil dari mobile app. |
| My bookings list | `src/app/my-bookings/page.tsx`, `booking-list.tsx` | `MyBookingsScreen` | Implemented | List booking dan status. |
| Booking detail | `src/app/my-bookings/[bookingId]/page.tsx` | `BookingDetailScreen` | Implemented | E-ticket card, passenger, seat, payment/reschedule/cancel actions. |
| Cancel booking | `cancel-booking-button.tsx`, `/api/bookings/cancel` | `BookingDetailScreen` | Partial | Mock cancel action. |
| E-ticket | `e-ticket.tsx`, `/api/tickets/[bookingId]/pdf` | `BookingDetailScreen` | Implemented | E-ticket Flutter card. |
| Profile | `src/app/profile/page.tsx`, `profile-form.tsx` | `ProfileScreen` | Implemented | Edit nama dan telepon, validasi, logout. |
| Avatar upload | `profile-form.tsx`, Supabase Storage | `ProfileScreen` note | Blocked | Perlu file picker/image picker untuk native upload. |
| Reschedule page | `src/app/reschedule/[bookingId]/page.tsx` | `RescheduleScreen` | Implemented | Eligibility, replacement flights, fee/credit/amount due, confirmation dialog. |
| Reschedule API | `src/app/api/reschedule/*` | `AppController.completeReschedule` | Partial | Mock behavior; Dio contract documented. |
| Admin login/dashboard/CRUD | `src/app/admin/**` | Tidak dibuat di Flutter | Blocked | Admin khusus website SkyTicket. |
| PWA/service worker | `public/sw.js`, `manifest.json` | Flutter web platform | Partial | Flutter web punya manifest sendiri; PWA parity bukan prioritas mobile app. |
