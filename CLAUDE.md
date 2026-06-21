# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## First step for every future Claude instance

Before making changes, read the project documentation in this order:

1. `docs/00-source-audit.md`
2. `docs/01-feature-mapping.md`
3. `docs/02-app-plan.md`
4. `docs/03-task-checklist.md`
5. `docs/04-architecture.md`
6. `docs/05-api-contract.md`
7. `docs/06-ui-screen-list.md`
8. `docs/07-testing-plan.md`
9. `docs/08-run-guide.md`
10. `docs/09-mobile-api-endpoint-plan.md`
11. `docs/10-nextjs-mobile-api-implementation-guide.md`
12. `docs/11-backend-mobile-api-task-checklist.md`
13. `docs/api-fixtures/README.md`

Treat those docs as the source of truth. If code and docs disagree, verify against the latest user instruction and update the docs.

## Current scope

This repository is the Flutter app project **SkyTravel App** at:

```text
D:\SkyTicketApp
```

Source website reference:

```text
D:\SkyTicket
```

Do not modify `D:\SkyTicket`; it is read-only reference material.

## Product scope

The Flutter app is **user-only**.

Implemented/target Flutter features:

- User login mock
- Home/search
- Flight results
- Booking form
- Seat map visual
- Payment countdown and auto-expire mock
- My bookings
- Booking detail / e-ticket
- Profile edit name/phone
- Reschedule with eligibility, fee, credit, and confirmation

Do **not** implement admin features in Flutter. Admin remains only in the existing SkyTicket website.

## Commands

```powershell
cd D:\SkyTicketApp
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Format:

```powershell
dart format .
```

## Architecture

Flutter stack:

- Flutter + Dart
- Material 3
- GoRouter
- Riverpod
- Dio
- flutter_secure_storage
- shared_preferences
- cached_network_image
- intl
- flutter_lints

High-level folders:

```text
lib/
├── app/
├── core/
└── features/
```

The app currently uses mock/local state through Riverpod because the source website does not expose complete mobile REST endpoints. Existing SkyTicket endpoints are documented in `docs/05-api-contract.md`; missing mobile endpoint implementation is tracked in `docs/09-mobile-api-endpoint-plan.md`, with future Next.js implementation guidance in `docs/10-nextjs-mobile-api-implementation-guide.md`, granular task tracking in `docs/11-backend-mobile-api-task-checklist.md`, and example API responses in `docs/api-fixtures/`.

## Important notes

- Keep documentation updated when implementation status changes.
- Use Indonesian labels/copy where the source website uses Indonesian.
- Do not add admin routes/screens unless the user explicitly changes scope.
- When backend parity is missing, document the API gap rather than inventing unsupported behavior.
