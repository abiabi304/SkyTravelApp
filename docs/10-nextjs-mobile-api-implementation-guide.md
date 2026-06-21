# 10 - Next.js Mobile API Implementation Guide

Dokumen ini adalah panduan teknis untuk mengimplementasikan endpoint mobile di project Next.js SkyTicket (`D:\SkyTicket`) saat backend sudah boleh diubah. Dokumen ini **tidak mengubah backend**; isinya menjadi playbook agar implementasi nanti konsisten dengan kontrak di `docs/09-mobile-api-endpoint-plan.md` dan checklist granular di `docs/11-backend-mobile-api-task-checklist.md`.

## Tujuan

- Menyiapkan struktur implementasi `/api/mobile/**` di Next.js App Router.
- Menstandarkan auth bearer token untuk Flutter.
- Menentukan file target, helper, validation, dan response shape.
- Memastikan semua endpoint user-only dan tidak membawa scope admin ke Flutter.

## Prinsip implementasi

1. **User-only**: endpoint mobile hanya untuk user biasa.
2. **Owner enforced server-side**: client tidak boleh menentukan `user_id` sendiri.
3. **Bearer token first**: Flutter mengirim `Authorization: Bearer <access_token>`.
4. **Response konsisten**: sukses dan error mengikuti bentuk yang mudah dipakai Dio.
5. **Business rule server-side**: booking, seat, payment, dan reschedule tetap divalidasi server.
6. **No admin mobile API**: admin tetap di website SkyTicket.

## Struktur file target di Next.js

Rekomendasi file baru di `D:\SkyTicket`:

```text
src/
├── app/
│   └── api/
│       └── mobile/
│           ├── auth/
│           │   ├── login/route.ts
│           │   ├── logout/route.ts
│           │   └── register/route.ts
│           ├── me/route.ts
│           ├── home/
│           │   └── bootstrap/route.ts
│           ├── flights/
│           │   └── search/route.ts
│           ├── bookings/
│           │   ├── route.ts
│           │   └── [bookingId]/route.ts
│           └── profile/
│               ├── route.ts
│               └── avatar/route.ts
└── lib/
    └── mobile-api/
        ├── auth.ts
        ├── errors.ts
        ├── responses.ts
        ├── validators.ts
        └── serializers.ts
```

Jika project SkyTicket lebih cocok dengan folder existing `src/lib/supabase/**`, helper bisa ditempatkan di sana. Yang penting route handler tetap berada di `src/app/api/mobile/**`.

## Helper standar

### `src/lib/mobile-api/responses.ts`

Tujuan: response JSON konsisten.

```ts
import { NextResponse } from 'next/server'

export function ok<T>(data: T, init?: ResponseInit) {
  return NextResponse.json(data, init)
}

export function fail(message: string, status = 400) {
  return NextResponse.json({ error: message }, { status })
}
```

### `src/lib/mobile-api/auth.ts`

Tujuan: membaca token dari header dan mengambil user Supabase.

Pseudo implementation:

```ts
import { createClient } from '@supabase/supabase-js'

import { fail } from './responses'

export async function requireMobileUser(request: Request) {
  const authHeader = request.headers.get('authorization')
  const token = authHeader?.match(/^Bearer\s+(.+)$/i)?.[1]

  if (!token) {
    return { error: fail('Unauthorized', 401) }
  }

  const supabase = createClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      global: {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      },
      auth: {
        persistSession: false,
      },
    },
  )

  const { data, error } = await supabase.auth.getUser(token)

  if (error || !data.user) {
    return { error: fail('Unauthorized', 401) }
  }

  const { data: profile, error: profileError } = await supabase
    .from('profiles')
    .select('id, full_name, email, phone, avatar_url, role')
    .eq('id', data.user.id)
    .single()

  if (profileError || !profile) {
    return { error: fail('Profile tidak ditemukan', 404) }
  }

  if (profile.role !== 'user') {
    return { error: fail('Endpoint ini hanya untuk user', 403) }
  }

  return { supabase, user: data.user, profile }
}
```

Catatan:

- Jika SkyTicket sudah punya helper Supabase server/client, gunakan pola existing.
- Pastikan endpoint mobile tidak memakai cookie SSR sebagai satu-satunya sumber session.
- Jika memilih `supabase_flutter` langsung, endpoint login/register bisa tidak dibuat; `requireMobileUser()` tetap dipakai untuk server-only endpoints.

### `src/lib/mobile-api/validators.ts`

Validasi reusable:

```ts
export function isValidIndonesianPhone(value: string) {
  const cleaned = value.replace(/[\s\-()]/g, '')
  return /^(\+62|62|0)8\d{7,12}$/.test(cleaned)
}

export function parsePassengerCount(value: string | null) {
  const count = Number(value ?? '1')
  if (!Number.isInteger(count) || count < 1 || count > 5) {
    throw new Error('Jumlah penumpang harus 1 sampai 5')
  }
  return count
}

export function parseSeatClass(value: string | null) {
  if (value !== 'economy' && value !== 'business') {
    throw new Error('Seat class tidak valid')
  }
  return value
}
```

### `src/lib/mobile-api/serializers.ts`

Tujuan: response API stabil dan tidak membocorkan field DB internal.

```ts
export function serializeProfile(profile: any) {
  return {
    id: profile.id,
    fullName: profile.full_name,
    email: profile.email,
    phone: profile.phone,
    avatarUrl: profile.avatar_url,
    role: profile.role,
  }
}

export function serializeAirport(airport: any) {
  return {
    id: airport.id,
    code: airport.code,
    name: airport.name,
    city: airport.city,
    country: airport.country ?? 'Indonesia',
  }
}

export function serializeAirline(airline: any) {
  return {
    id: airline.id,
    code: airline.code,
    name: airline.name,
    logoUrl: airline.logo_url,
  }
}
```

## Implementasi endpoint per fase

## Fase 1 - Auth dan bootstrap

### `POST /api/mobile/auth/login`

Target file:

```text
src/app/api/mobile/auth/login/route.ts
```

Tanggung jawab:

- Terima email/password.
- Login via Supabase Auth.
- Ambil profile.
- Reject role selain `user`.
- Return access token, refresh token, profile.

Pseudo route:

```ts
import { createClient } from '@supabase/supabase-js'
import { fail, ok } from '@/lib/mobile-api/responses'
import { serializeProfile } from '@/lib/mobile-api/serializers'

export async function POST(request: Request) {
  try {
    const { email, password } = await request.json()

    if (!email || !password) {
      return fail('Email dan password wajib diisi', 400)
    }

    const supabase = createClient(
      process.env.NEXT_PUBLIC_SUPABASE_URL!,
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
      { auth: { persistSession: false } },
    )

    const { data, error } = await supabase.auth.signInWithPassword({ email, password })

    if (error || !data.session || !data.user) {
      return fail('Email atau password salah', 401)
    }

    const { data: profile, error: profileError } = await supabase
      .from('profiles')
      .select('id, full_name, email, phone, avatar_url, role')
      .eq('id', data.user.id)
      .single()

    if (profileError || !profile) {
      return fail('Profile tidak ditemukan', 404)
    }

    if (profile.role !== 'user') {
      return fail('Login mobile hanya untuk user', 403)
    }

    return ok({
      accessToken: data.session.access_token,
      refreshToken: data.session.refresh_token,
      profile: serializeProfile(profile),
    })
  } catch (error) {
    return fail('Gagal login', 500)
  }
}
```

Checklist:

- [ ] Validasi body kosong.
- [ ] Return 401 untuk credential salah.
- [ ] Return 403 untuk admin/non-user.
- [ ] Tidak return password/hash/internal metadata.

### `GET /api/mobile/me`

Target file:

```text
src/app/api/mobile/me/route.ts
```

Pseudo route:

```ts
import { requireMobileUser } from '@/lib/mobile-api/auth'
import { ok } from '@/lib/mobile-api/responses'
import { serializeProfile } from '@/lib/mobile-api/serializers'

export async function GET(request: Request) {
  const auth = await requireMobileUser(request)
  if ('error' in auth) return auth.error

  return ok({ profile: serializeProfile(auth.profile) })
}
```

Checklist:

- [ ] 401 jika token kosong/invalid.
- [ ] 403 jika role bukan user.
- [ ] Response cocok dengan Flutter `Profile`.

### `GET /api/mobile/home/bootstrap`

Target file:

```text
src/app/api/mobile/home/bootstrap/route.ts
```

Tanggung jawab:

- Ambil airports aktif.
- Ambil airlines aktif.
- Ambil popular route summary.

Pseudo route:

```ts
import { requireMobileUser } from '@/lib/mobile-api/auth'
import { fail, ok } from '@/lib/mobile-api/responses'
import { serializeAirline, serializeAirport } from '@/lib/mobile-api/serializers'

export async function GET(request: Request) {
  const auth = await requireMobileUser(request)
  if ('error' in auth) return auth.error

  const { supabase } = auth

  const [airportsResult, airlinesResult] = await Promise.all([
    supabase.from('airports').select('id, code, name, city, country').order('city'),
    supabase.from('airlines').select('id, code, name, logo_url').order('name'),
  ])

  if (airportsResult.error || airlinesResult.error) {
    return fail('Gagal memuat data home', 500)
  }

  return ok({
    airports: airportsResult.data.map(serializeAirport),
    airlines: airlinesResult.data.map(serializeAirline),
    popularRoutes: [],
  })
}
```

Checklist:

- [ ] Airports sorted by city/name.
- [ ] Airlines sorted by name.
- [ ] Popular routes bisa kosong dulu jika query summary belum siap.
- [ ] Tidak expose admin-only metadata.

## Fase 2 - Flight search

### `GET /api/mobile/flights/search`

Target file:

```text
src/app/api/mobile/flights/search/route.ts
```

Query params:

- `from`
- `to`
- `date`
- `month`
- `searchByMonth`
- `passengers`
- `seatClass`
- `airlineIds`
- `timeFilters`
- `maxPrice`
- `sort`
- `page`
- `limit`

Implementation notes:

- Untuk date search, filter `departure_time` dari start-of-day sampai end-of-day.
- Untuk month search, filter dari awal bulan sampai awal bulan berikutnya.
- `available_seats >= passengers`.
- `seat_class` harus sesuai enum.
- Join airline, departure airport, arrival airport.

Sort mapping:

| Query | DB sort |
|---|---|
| `price_asc` | `price ASC` |
| `price_desc` | `price DESC` |
| `departure_asc` | `departure_time ASC` |
| `duration_asc` | hitung duration atau sort `arrival_time - departure_time` jika memungkinkan |

Time filter mapping:

| Filter | Jam |
|---|---|
| `pagi` | 05:00 - 11:59 |
| `siang` | 12:00 - 17:59 |
| `malam` | 18:00 - 04:59 |

Checklist:

- [ ] Validate `from` dan `to` wajib.
- [ ] Reject `from == to`.
- [ ] Validate passenger 1 sampai 5.
- [ ] Validate `seatClass`.
- [ ] Validate sort enum.
- [ ] Support optional airline filter.
- [ ] Support optional time filter.
- [ ] Support optional max price.
- [ ] Return pagination meta.

## Fase 3 - Bookings list/detail

### `GET /api/mobile/bookings`

Target file:

```text
src/app/api/mobile/bookings/route.ts
```

Tanggung jawab:

- Return booking milik user token.
- Include flight summary.
- Sort terbaru ke terlama.

Checklist:

- [ ] Use `auth.user.id` sebagai filter owner.
- [ ] Include payment status jika dibutuhkan list card.
- [ ] Jangan return booking user lain.
- [ ] Pagination optional untuk v1, tapi disarankan ada.

### `GET /api/mobile/bookings/[bookingId]`

Target file:

```text
src/app/api/mobile/bookings/[bookingId]/route.ts
```

Tanggung jawab:

- Return detail booking milik user.
- Include flight, passenger, payment, reschedule info.
- Data cukup untuk e-ticket Flutter.

Checklist:

- [ ] 401 jika token invalid.
- [ ] 404 jika booking tidak ada atau bukan owner.
- [ ] Include passengers seat number.
- [ ] Include payment object.
- [ ] Include `expiresAt`, `rescheduleCount`, `creditBalance`.

## Fase 4 - Profile

### `GET /api/mobile/profile`

Target file:

```text
src/app/api/mobile/profile/route.ts
```

Bisa reuse `/api/mobile/me`, tapi tetap berguna sebagai endpoint domain profile.

Checklist:

- [ ] Return profile user token.
- [ ] Shape sama dengan Flutter `Profile`.

### `PATCH /api/mobile/profile`

Target file:

```text
src/app/api/mobile/profile/route.ts
```

Tanggung jawab:

- Update `full_name` dan `phone`.
- Validate name min 2 chars.
- Validate phone Indonesia.

Checklist:

- [ ] Reject empty/invalid `fullName`.
- [ ] Reject invalid phone.
- [ ] Update hanya profile user token.
- [ ] Return updated profile.

### `POST /api/mobile/profile/avatar`

Target file:

```text
src/app/api/mobile/profile/avatar/route.ts
```

Catatan:

- Bisa ditunda untuk mobile v1.
- Jika dibuat, gunakan `multipart/form-data`.
- Validate max 2MB.
- Validate JPEG/PNG/WebP.
- Upload ke Supabase Storage bucket avatar/profile sesuai setup website.

Checklist:

- [ ] Putuskan upload masuk scope v1 atau defer.
- [ ] Jika aktif, validasi size dan MIME.
- [ ] Return updated `avatarUrl`.

## Fase 5 - Existing endpoint mobile compatibility

Endpoint existing tetap bisa dipakai, tapi perlu audit supaya cocok untuk Flutter.

### Booking create

Existing:

```text
POST /api/bookings/create
```

Checklist compatibility:

- [ ] Support bearer token mobile selain cookie SSR.
- [ ] Owner booking dari token, bukan request body.
- [ ] Validate passengers.
- [ ] Validate contact email/phone.
- [ ] Validate selected seats masih available.
- [ ] Hitung total server-side termasuk seat `price_modifier`.
- [ ] Decrement/assign seats atomically.
- [ ] Create payment pending dengan gross amount final.

### Booking cancel

Existing:

```text
POST /api/bookings/cancel
```

Checklist compatibility:

- [ ] Support bearer token mobile.
- [ ] Owner enforced.
- [ ] Only cancellable status.
- [ ] Restore seat/available seat count bila perlu.

### Booking expire

Existing:

```text
POST /api/bookings/expire
```

Checklist compatibility:

- [ ] Support owner-enforced user call atau service-role scheduler.
- [ ] Pending only.
- [ ] Payment status ikut expired.

### Midtrans create transaction

Existing:

```text
POST /api/midtrans/create-transaction
```

Checklist compatibility:

- [ ] Support bearer token mobile.
- [ ] Owner enforced.
- [ ] Booking harus pending.
- [ ] Return `snapToken` dan `redirectUrl`.
- [ ] Flutter strategy diputuskan: external URL atau WebView.

### Reschedule endpoints

Existing:

```text
POST /api/reschedule/initiate
POST /api/reschedule/pay
POST /api/reschedule/cancel
POST /api/reschedule/expire
```

Checklist compatibility:

- [ ] Support bearer token mobile.
- [ ] Owner enforced.
- [ ] Paid booking only.
- [ ] Max 2x reschedule.
- [ ] Minimal 24 jam sebelum departure.
- [ ] Same route/class.
- [ ] Fee Rp50.000.
- [ ] Credit/amount due dihitung server-side.

## Manual API test plan

Gunakan `curl`, Postman, atau Thunder Client.

### Login

```bash
curl -X POST http://localhost:3000/api/mobile/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@skytravel.test","password":"password"}'
```

Expected:

- [ ] 200 OK.
- [ ] Response berisi `accessToken`.
- [ ] Response profile role `user`.

### Me

```bash
curl http://localhost:3000/api/mobile/me \
  -H "Authorization: Bearer <accessToken>"
```

Expected:

- [ ] 200 OK untuk token valid.
- [ ] 401 untuk token kosong/invalid.

### Flight search

```bash
curl "http://localhost:3000/api/mobile/flights/search?from=cgk&to=dps&date=2026-06-22&passengers=1&seatClass=economy&sort=price_asc" \
  -H "Authorization: Bearer <accessToken>"
```

Expected:

- [ ] 200 OK.
- [ ] `items` array.
- [ ] `meta.total` number.
- [ ] `availableSeats >= passengers`.

### Bookings list

```bash
curl http://localhost:3000/api/mobile/bookings \
  -H "Authorization: Bearer <accessToken>"
```

Expected:

- [ ] Hanya booking milik user token.
- [ ] Flight summary tersedia.

### Profile update

```bash
curl -X PATCH http://localhost:3000/api/mobile/profile \
  -H "Authorization: Bearer <accessToken>" \
  -H "Content-Type: application/json" \
  -d '{"fullName":"Budi Santoso","phone":"081234567890"}'
```

Expected:

- [ ] 200 OK.
- [ ] Response profile updated.
- [ ] Invalid phone ditolak.

## Automated test plan untuk Next.js

Jika SkyTicket sudah punya test setup:

- [ ] Unit test validators.
- [ ] Unit test serializers.
- [ ] Route handler test auth required.
- [ ] Route handler test owner enforcement.
- [ ] Flight search filter/sort test.
- [ ] Booking list/detail only returns user-owned data.
- [ ] Profile update validation test.

Jika belum punya test setup, minimal tambahkan manual API checklist dulu dan validasi lewat Postman/curl.

## Urutan implementasi yang disarankan

1. Tambah helper `responses.ts`, `auth.ts`, `serializers.ts`, `validators.ts`.
2. Implement `POST /api/mobile/auth/login`.
3. Implement `GET /api/mobile/me`.
4. Implement `GET /api/mobile/home/bootstrap`.
5. Implement `GET /api/mobile/flights/search`.
6. Implement `GET /api/mobile/bookings`.
7. Implement `GET /api/mobile/bookings/[bookingId]`.
8. Implement `GET/PATCH /api/mobile/profile`.
9. Audit existing booking/payment/reschedule endpoint untuk bearer token mobile.
10. Integrasikan Flutter remote repository setelah endpoint P0 lulus manual test.

## Risiko dan catatan

- Supabase SSR cookie existing mungkin tidak langsung cocok dengan Flutter bearer token.
- Midtrans Snap JavaScript tidak langsung portable ke Flutter; gunakan `redirectUrl` atau WebView jika package disetujui.
- Ticket endpoint existing bernama `pdf` tetapi audit menemukan response HTML; jangan klaim PDF binary sebelum diverifikasi.
- Avatar upload butuh file picker/image picker di Flutter dan multipart handling di Next.js.
- Jangan menambah endpoint admin mobile karena Flutter app user-only.
