# 0001 — In-memory demo repositories

**Decision:** use in-memory repositories for authentication, salon discovery,
availability and bookings.

**Why:** no backend or existing client project was supplied. This makes the MVP
executable offline and makes the domain boundary visible without pretending a
remote service exists.

**Consequence:** state disappears when the process is restarted and concurrency
between devices is not guaranteed. A REST adapter will implement the existing
domain contracts later.
