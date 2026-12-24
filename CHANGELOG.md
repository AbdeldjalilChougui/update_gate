## 0.2.0

- Add `ResponseSignalSource`: forces an update from your own HTTP
  responses (a `426 Upgrade Required` status or a minimum-version header),
  optionally over a base source. No new dependencies.
- `UpdateGate` checks again whenever a `Listenable` source notifies, so a
  forced update can appear mid-session. Other sources behave as before.
- Add `UpdatePolicy.forceUpdate` (`force_update` in JSON) and
  `UpdatePolicy.copyWith`.
- `onDecision` is called for every check, not only the first.
- Fix `ResponseSignalSource`: a `base` source that never answers no longer hides
  a 426 or a minimum-version header. After a signal the base gets
  `baseTimeout` (3 seconds by default), then the signal is used alone.
- Fix `UpdatePolicy.fromJson` ignoring `platforms` when the nested maps are not
  `Map<String, Object?>`, as some database clients return them.
- Add `UpdateGate.recheckOnResume`: checks again when the app returns to the
  foreground, at most once per interval. Off by default.
- A later check that succeeds and no longer forces now removes the forced page,
  so a `force_update` switched on by mistake can be taken back. A failed check
  leaves the page in place.

## 0.1.0

- Initial release.
