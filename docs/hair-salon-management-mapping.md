# Hair Salon Management integration mapping

This document defines the future boundary between the desktop manager and this
mobile client. It describes a target integration; it does not claim that the
desktop product already exposes these fields or an API.

| Concept | System of record | Mobile-client responsibility |
| --- | --- | --- |
| Salon, address, time zone and publication status | Hair Salon Management | Display published, active salons only. |
| Opening hours, exceptions and closures | Hair Salon Management | Render data; never infer availability from opening hours alone. |
| Services, price, duration and visibility | Hair Salon Management | Display published services and send service IDs. |
| Professionals and supported services | Hair Salon Management | Offer selection only when supplied by the API. |
| Availability and appointment conflicts | Central API / manager agenda | Read slots; treat them as provisional until booking confirmation. |
| Customer contact data | Customer / central API | Collect the minimum data and allow allowed profile edits. |
| Booking intent and cancellation request | Central API | Submit authenticated, idempotent requests and render server status. |

## Publication and scheduling rules

Only active salons and visible services are published. The server must evaluate
opening periods, exceptions, breaks, service duration, professional capacity
and existing appointments in the salon's IANA time zone. The manager agenda is
the authority for conflicts; mobile caches are never authoritative.

## Identity, tenancy and audit

The future API must authorize a customer to access only their own profile and
bookings. Staff and administrator access belongs to the management product.
Every change should carry a request ID and be auditable by tenant/salon,
principal and timestamp. The client must not connect directly to SQLite, MySQL
or any other manager database.

## Suggested migration phases

1. Export a reviewed, one-way dataset of active salons, services and hours.
2. Publish versioned read endpoints for discovery and availability.
3. Add authenticated, idempotent booking creation and cancellation against the
   shared agenda.
4. Add change feeds/cache invalidation, audit, backup and conflict-resolution
   policies after server-side ownership is established.
