# MVP status and prioritized backlog

The roadmap and acceptance criteria are in PROJECT.md. This is an implementation review, not a claim of device verification.

1. **Validation (phases 1–4):** run the integration flow and exercise login, discovery, conflicts, cancellation, accessibility and permission denial on Android and iOS. On 2026-12-12, Flutter 3.50.1 passed all 19 unit/widget tests and formatting; analysis reported 22 informational SDK deprecations (see decision 0002). CI reports these without treating informational findings as failures; warnings and errors remain fatal.
2. **Location (phases 2 and 4):** verify foreground permission, disabled services, denied permission and settings on both platforms. Coverage is an approximate 30 km radius around Madrid and Valencia, not reverse geocoding.
3. **Localization (phases 1 and 4):** complete English translations for feature screens and error messages; only part of the interface is localized. Settings and its confirmation dialogs support both languages; the English deletion confirmation is covered by a widget test.
4. **Documentation and delivery (phase 5):** validate the setup on a clean checkout and confirm CI runs successfully after the workflow change. The latest recorded CI run failed on the informational deprecations above. Integration contracts describe a future API, not a deployed backend.
5. **Production integration:** implement real authentication, durable storage, server-side authorization and booking concurrency when a backend is available. Demo state is in memory and session bookings are cleared at logout.

Phase 0 has architecture and decision records; this backlog records remaining work. The app has mock implementations of the main flows in phases 1–4, and phase 5 has bilingual READMEs, an API contract, architecture, privacy and integration mapping. Acceptance remains subject to the validation above.
