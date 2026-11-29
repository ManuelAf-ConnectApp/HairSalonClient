# Architecture

The application follows a deliberately small Clean Architecture boundary. Domain
models and repository contracts have no Flutter or HTTP dependencies. The mock
implementations are replaceable by remote adapters when an API is available.

```mermaid
flowchart LR
  UI[Feature pages / BLoC] --> D[Domain contracts and models]
  M[Mock repositories] --> D
  R[Future REST adapters] --> D
  C[AppDependencies composition root] --> M
```

```mermaid
sequenceDiagram
  participant C as Customer
  participant UI as Booking page
  participant B as Booking repository
  C->>UI: Choose salon, service, day and slot
  UI->>UI: Review selected appointment
  UI->>B: createBooking(slot)
  B->>B: Revalidate in-session occupancy
  alt free
    B-->>UI: Confirmed booking + demo ID
  else occupied
    B-->>UI: BookingConflict
  end
```

The booking mock validates the selected slot immediately before creation and
retains the confirmed appointment for the active session; signing out or deleting the demo account clears session bookings. Cancellation is
permitted only while the appointment is more than 24 hours away; cancellation
does not remove the historical record. Services may require a professional;
booking retries retain an in-memory idempotency key so a repeated confirmation
does not create a duplicate.

`AppDependencies` is the only composition root: widgets depend on repository
contracts, while mock adapters can later be replaced with REST adapters. The
app router observes `AuthBloc`: it renders a branded splash only while restoring
the session, exposes a retryable startup failure, and then selects login or the
authenticated shell deterministically. The public registration route remains
available without a session and protected routes render login unless the state
is `Authenticated`. The authenticated shell uses an `IndexedStack` so each
bottom-navigation destination preserves its state.

`AuthBloc` coordinates mock session state. `SalonSearchCubit` owns query,
filters, debounce and stale-request suppression, while `AvailabilityCubit`
owns slot loading and stale-response suppression. Widgets only render their
states. Dedicated details and booking-flow state objects remain the next
extraction point as screens gain remote concurrency.

Authentication forms share domain-level normalization and validation helpers.
The password-recovery route calls the mock contract only to simulate latency;
it does not send an email or alter credentials.

Salon discovery uses a replaceable `SalonRepository` query with city, name,
availability and sort parameters. “Usar mi ubicación” requests foreground permission on demand and maps the device location locally to the nearest supported demo city within 30 km. Manual search remains available; this is not reverse geocoding or a nearby-salon search.
