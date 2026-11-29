# 0003 — In-session localization and theme preferences

**Decision:** introduce Flutter localization delegates with Spanish as the
default and English as the first additional locale. Add a theme Cubit with
system, light and dark modes.

**Why:** the MVP already has Spanish copy but needs a safe migration path before
all feature strings are translated. Preferences remain in memory because this
demo deliberately has no persistent settings store.

**Consequence:** navigation and authentication chrome are translated first.
Feature-specific copy remains Spanish until its corresponding screen is
migrated; the language picker must not be described as complete product
internationalization yet.
