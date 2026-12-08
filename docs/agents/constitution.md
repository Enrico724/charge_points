# Constitution — Enrico724/charge_points

These are the rules the architecture depends on. They change rarely, and only
by a recorded decision that a person approves. Every agent reads this file
before non-trivial work; `AGENTS.md` only summarises it.

A change that would break one of these rules stops and goes to a person. There
is no exception path inside a pull request.

## Invariants

1. **One public entry point.** The public API is exactly what
   `lib/charge_points.dart` exports. Everything under `lib/src/` is private and
   reaches users only through that export chain.
2. **Semantic versioning.** The package is published on pub.dev: no exported
   class, field or signature is removed or changed incompatibly without a major
   version, and the version in `pubspec.yaml` and `CHANGELOG.md` change
   together.
3. **Pure Dart.** No Flutter dependency and no platform-only library
   (`dart:io`, `dart:html`) in `lib/`, so the package runs on every Dart
   platform. A new runtime dependency needs a person's approval.
4. **The API key belongs to the caller.** The Open Charge Map API key is
   supplied by the caller. It is never hard-coded, committed, logged or
   printed, and it is sent only in the `X-API-Key` header to the Open Charge
   Map host.
5. **Network access in one place.** All network access goes through
   `lib/src/api/` (the client, with hosts and paths in `Endpoint`). Model
   classes do no I/O.
6. **Models mirror the API.** Model classes mirror the Open Charge Map v3
   schema, with the JSON keys the API uses. A field the API may omit or null is
   nullable in Dart, and parsing a response that lacks it never throws.
7. **Offline tests.** Tests never need a real API key or the live network:
   they run against recorded JSON and a mocked HTTP client.
8. **Checks pass.** `dart format`, `dart analyze` with the lints in
   `analysis_options.yaml`, and `dart test` all pass before a change is handed
   over or merged.

## How this file changes

1. Write a decision record that states the rule being added, changed or
   removed, why, and what it costs.
2. A person with authority over the architecture approves it.
3. Change this file in the same pull request as the decision record.

## Exceptions

An exception to a rule is a decision too: record which rule, where, why, and
until when, and list it here.

- Rule 7, `test/charge_points_test.dart`: the test predates the rule and calls
  the live API with a placeholder key. Until it is replaced by an offline
  test.
