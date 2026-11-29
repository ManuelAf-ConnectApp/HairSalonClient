# Changelog

## Unreleased

- Request optional foreground location on demand and map it locally to supported demo cities; allow opening device settings.
- Clear session bookings on sign-out and account deletion, and add Flutter CI.

- Initial demo MVP scaffold: mock authentication, discovery and booking flow.
- Reorganized the app into feature pages, a composition root, centralized theme,
  and auth-aware named routes.
- Added validated login and registration forms, explicit submitting states, and
  a demo-only password recovery screen.
- Added debounced city/name discovery, availability and name-order filters,
  structured demo opening hours, and richer salon details.
- Added a review step before booking confirmation, conflict recovery, booking
  details, cancellation confirmation, and upcoming/history reservation tabs.
- Added editable demo profile data, city preference, account controls, and
  explicit demo limitations for permissions and account deletion.
- Moved salon-search debounce, filters and stale-request suppression into a
  dedicated Cubit, extracted availability loading to its own Cubit, and removed
  presentation's dependency on auth mock data.
- Expanded the Spanish README, the future API contract, and the documented
  integration mapping with Hair Salon Management.
- Added a branded, non-delaying splash screen and a retryable startup-session
  failure state.
- Started internationalization with Spanish/English delegates, localized app
  chrome and login, plus an in-session light/dark/system theme preference.
- Added optional professional selection and in-memory idempotency for booking
  confirmation; documented the platform boundary blocking real location.
