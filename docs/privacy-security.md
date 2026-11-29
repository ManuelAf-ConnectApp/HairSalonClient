# Privacy and security limits

The demo keeps session, profile and booking data in memory only. It has no real
account, email delivery, credential persistence, encryption claim,
backend, or legal-compliance claim. Demo credentials are public educational
values and must never be reused for production. Deleting an account only clears
the in-memory identity and session bookings; it cannot remove remote data
or backups because neither exists.

The UI minimizes data collection: address and telephone are optional, and city
search works without location permission. When explicitly requested, the app uses foreground location locally to select a supported demo city; coordinates are not sent to a backend. Users can open application settings to manage permission.
A production implementation requires HTTPS, short-lived tokens in platform
secure storage, server-side validation, rate limiting, audit logs, a privacy
notice and legal review for GDPR.

Threats left to the real backend include account enumeration, token theft,
authorization failures, slot races, data retention and backups. Password-reset
responses deliberately do not reveal whether an email exists.
