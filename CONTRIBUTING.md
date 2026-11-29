# Contributing

Use English for source identifiers and Spanish for user-facing MVP copy. Keep
domain free of Flutter and infrastructure imports. Before a pull request run:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Do not add credentials, customer data, or claims that a simulated service is
real. Discuss a license with the owner before adding one.
