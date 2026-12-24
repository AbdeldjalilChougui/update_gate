# Contributing to update_gate

Bug reports, fixes and ideas are welcome.

## Reporting a bug

Open an issue with:

- the `update_gate` and Flutter versions, and the platform,
- the policy your source returned and the running version,
- where the gate sits in the widget tree. Remove private URLs and keys first.

## Working on the code

```sh
flutter pub get
dart format lib test example/lib
flutter analyze
flutter test
```

CI runs the same checks on the oldest supported Flutter (3.24.0) and on the latest stable.

### Tests

- `decision_test.dart`, `policy_test.dart` and `app_version_test.dart` cover the pure rules. A rule
  that cannot be read must give no prompt: the package fails open.
- `gate_test.dart` and `response_signal_test.dart` pump the widget. Pass `clock` instead of using
  the real time.

### Pull requests

- Keep one change per pull request, with a test that fails without it.
- Add a line to `CHANGELOG.md` under the next version.
- Public API needs dartdoc comments (`public_member_api_docs` is on). Update the README when behaviour changes.
