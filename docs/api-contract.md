# Future API contract (not implemented)

This is the target contract for a future service shared with Hair Salon
Management. The current app uses in-memory mocks only.

## Conventions

- Base path: `/v1`; JSON over HTTPS.
- Transport dates: ISO-8601 UTC. A salon carries an IANA `timeZone` for display.
- Money: integer minor units, e.g. `priceCents: 3500`, plus `currency: "EUR"`.
- Clients send `Authorization: Bearer <token>` after authentication.
- Creation requests carry an `Idempotency-Key` UUID. Responses include
  `X-Request-Id` for support and audit correlation.
- List responses use cursor pagination when result sizes require it.

## Routes

| Method | Route | Purpose |
| --- | --- | --- |
| POST | `/v1/auth/login` | Start a token-based session. |
| POST | `/v1/auth/register` | Create a customer. |
| POST | `/v1/auth/password-reset-requests` | Request a reset without account enumeration. |
| GET / PATCH / DELETE | `/v1/me` | Read, update or delete the authenticated customer. |
| GET | `/v1/salons?city=&query=&available=&sort=` | Search active, published salons. |
| GET | `/v1/salons/{salonId}` | Read a published salon and opening information. |
| GET | `/v1/salons/{salonId}/services` | Read visible services. |
| GET | `/v1/salons/{salonId}/availability?serviceId=&date=&professionalId=` | Read provisional slots. |
| POST | `/v1/bookings` | Atomically create a booking. |
| GET | `/v1/me/bookings?status=&cursor=` | List a customer's bookings. |
| GET | `/v1/bookings/{bookingId}` | Read an owned booking. |
| POST | `/v1/bookings/{bookingId}/cancel` | Cancel subject to policy. |

## Booking example

```http
POST /v1/bookings
Authorization: Bearer <token>
Idempotency-Key: 31f4e2a2-4c62-4a70-a214-584d42af2af5
Content-Type: application/json
```

```json
{
  "salonId": "s1",
  "serviceId": "s1-cut",
  "professionalId": null,
  "startAt": "2026-11-25T09:00:00Z"
}
```

The server authorizes the customer, atomically revalidates service support and
availability, and returns the created booking. A timeout is ambiguous: the
client must query by its idempotency key or request reference before retrying.

## Error shape

```json
{
  "code": "slot_unavailable",
  "message": "The selected slot is no longer available.",
  "requestId": "req_01J...",
  "details": []
}
```

Suggested HTTP mappings: `400` validation, `401` unauthenticated, `403`
unauthorized, `404` not found, `409` booking conflict, `422` cancellation rule,
`429` rate limited and `5xx` transient service failure. The app maps these to
recoverable UI states; it never exposes raw infrastructure errors.

The server, not the app, is responsible for authorization, idempotency,
overlap prevention and transactionality. Mobile clients must never connect
directly to the desktop manager database. See
[the integration mapping](hair-salon-management-mapping.md) for ownership.
