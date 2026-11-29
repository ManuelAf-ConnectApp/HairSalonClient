# Hair Salon Client

A Flutter app for discovering hair salons and booking appointments through a
simple, intuitive experience. Built with Clean Architecture and BLoC, it
features demo authentication, salon search, and in-memory bookings.

The app is an MVP with fictional salon data and no backend. It is prepared for
a future REST integration with Hair Salon Management.

## Current scope

- Demo login and registration with inline validation, plus a clearly labelled
  simulated password-recovery response.
- Five fictional salons across Madrid and Valencia, searchable by city/name
  with availability and name-order filters.
- Service and slot selection, review, in-session conflict prevention, booking
  details, optional professional selection, idempotent demo retries, and
  cancellation policy (more than 24 hours before appointment).
- Editable demo profile, preferred city, and account deletion limited to
  in-memory demo data.
- Optional foreground location selects Madrid or Valencia within approximately
  30 km of the city centre; manual search works without location permission.
  Device permission settings are accessible from the app.
- Session bookings are cleared on sign-out or demo account deletion.
- Configurable mock failures for offline, timeout and internal-error scenarios.
- Spanish Material 3 user interface and Clean Architecture repository boundary.
- Spanish/English localization infrastructure; navigation and authentication
  chrome are translated first while remaining feature copy is being migrated.

Demo accounts and bookings exist only in memory and are lost when the app is
restarted. There are no real payments, notifications, emails, or remote services.

## Requirements and commands

This repository declares Dart `>=3.1.5 <4.0.0`; use a compatible stable Flutter
SDK.

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter run
```

Demo login: `demo@hairsalon.app` / `Demo1234`. This is public mock data, not a
real account. See [README.es.md](README.es.md), [architecture](docs/architecture.md),
[API contract](docs/api-contract.md),
[Hair Salon Management mapping](docs/hair-salon-management-mapping.md), and
[privacy limits](docs/privacy-security.md), and [MVP status](docs/status.md).
