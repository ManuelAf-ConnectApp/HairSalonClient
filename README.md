# Hair Salon Client

A Flutter app for discovering hair salons and booking appointments through a
simple, intuitive experience. Built with Clean Architecture and BLoC, it
features demo authentication, salon search, and in-memory bookings.

The app is an MVP with fictional salon data and no backend. It is prepared for
a future REST integration with Hair Salon Management.

[Leer en español](README.es.md)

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
- Material 3 interface with a Clean Architecture repository boundary.
- Spanish and English navigation, parts of authentication, and settings,
  including the account-deletion confirmation. Other feature screens and
  error messages are not yet fully translated.

Demo accounts and bookings exist only in memory and are lost when the app is
restarted. There are no real payments, notifications, emails, or remote services.

## Requirements and setup

This repository declares Dart `>=3.1.5 <4.0.0`; use a compatible stable Flutter
SDK.

```bash
flutter pub get
flutter run
```

Demo login: `demo@hairsalon.app` / `Demo1234`. This is public mock data, not a
real account.

## Validation

Run the same formatting, analysis, and unit/widget checks as CI:

```bash
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --no-fatal-infos
flutter test
```

Analysis reports informational SDK deprecations without failing CI; warnings
and errors still fail it. The booking integration flow and permission,
accessibility, and device behavior still need validation on Android and iOS.
See the [MVP status](docs/status.md) for the recorded results and outstanding
work.

## Documentation and next steps

- [Architecture and booking flow](docs/architecture.md)
- [Future API contract](docs/api-contract.md)
- [Hair Salon Management integration mapping](docs/hair-salon-management-mapping.md)
- [Privacy and security limits](docs/privacy-security.md)
- [Roadmap and acceptance criteria](PROJECT.md)

Remaining work includes completing English translations, validating the MVP
flows and delivery setup, and confirming CI after changes. Production use
would also require a backend with real authentication, persistent storage,
authorization, and server-side booking concurrency control.
