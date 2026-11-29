# 0002 — Material SDK compatibility

The installed Flutter SDK emits an informational deprecation for
`package:flutter/material.dart`, suggesting `package:material_ui/material_ui.dart`.
That package is not exposed by the installed SDK or declared in this project, so
the MVP continues to use Flutter Material 3.

Before migrating, verify the SDK release notes, the supported package version,
and the replacement API. This avoids introducing an unresolvable import merely
to silence an informational analyzer finding.
