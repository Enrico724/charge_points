---
title: Offline tests and a clear error from retrievePoiList
date: 2026-12-14
summary: Let tests supply the HTTP client, replace the live-API test with offline ones, and make retrievePoiList fail with a documented error when the reply is not a successful JSON list.
task: CP-2
status: Draft
surfaces:
  - lib/src/api/client.dart
  - lib/src/api/charge_points_exception.dart
  - lib/src/charge_points_base.dart
  - test/charge_points_test.dart
  - test/fixtures/poi_list.json
  - docs/agents/constitution.md
  - docs/decisions/DR-0001-remove-rule-7-exception.md
  - pubspec.yaml
  - CHANGELOG.md
---

## Problem

1. The only test calls the live Open Charge Map API with the placeholder key
   `<your-key>`, so `dart test` always fails and constitution rule 7 carries an
   exception for it. No test covers model parsing.
2. `ChargePointsClient.retrievePoiList` passes the reply body to `jsonDecode`
   without looking at the status code. For a rejected key the API answers with
   the plain text `Invalid API key.`, and the caller gets a bare
   `FormatException` that says nothing about the cause.
3. The client calls the top-level `http.get`, so a test cannot substitute a
   mocked HTTP client.

## Decision

- **HTTP client.** `ChargePointsClient` takes an optional named parameter,
  `httpClient`. With it, requests go through that client; without it, the
  client calls the top-level `http.get` exactly as before. The caller owns a
  client it passes in, and closes it.
- **Error type.** A new exported class, `ChargePointsException implements
  Exception`, with `message`, `statusCode` and `body`. `retrievePoiList` throws
  it in three cases: a status outside 2xx, a 2xx body that is not JSON, and
  JSON that is not a list. `body` holds at most the first 200 characters of the
  reply, and the caller's key is replaced in it if the reply echoes it, so the
  error never contains the key (rule 4).
- **Version.** `1.1.0`, with a `CHANGELOG.md` entry. The change adds to the
  public API (one optional parameter, one class) and removes nothing. The
  replies that now throw `ChargePointsException` threw an undocumented
  `FormatException` or `TypeError` before; no caller could get a POI list from
  them. A caller that caught `FormatException` to detect a rejected key must
  catch the new type: the changelog says so.
- **Fixture.** `test/fixtures/poi_list.json` is written by hand in the shape of
  a v3 reply, with made-up data: one POI with every nested object, one with
  only the required fields. A reply recorded from the live API needs a key,
  which an agent session does not have.

### Alternatives considered

- Throw `http.ClientException` — it has no status code, and it would tell
  callers the transport failed when the server answered.
- Make `ChargePointsException` implement `FormatException` so existing
  `on FormatException` handlers keep working — it would describe a 403 as a
  format problem, the confusion this task removes.
- Keep `FormatException` and only improve its message — the status code is the
  fact callers need to tell a rejected key from a broken reply.
- A required `http.Client` parameter — breaks `ChargePointsClient(key)`
  (rule 2).
- Create one `http.Client` inside the constructor when none is given — the
  package would then own a client nobody closes; today each request uses and
  closes its own.
- Wrap model parsing errors (a `TypeError` from a missing required field) in
  `ChargePointsException` too — a different failure, which the task does not
  ask for.

## Scope

In scope:

- The optional `httpClient` on `ChargePointsClient`.
- `ChargePointsException`, exported from `lib/charge_points.dart`.
- Offline tests for the client and for parsing, replacing the live test.
- Removing the rule 7 exception, with its decision record.
- Version `1.1.0` and its changelog entry.

Out of scope:

- New endpoints, and changes to model fields.
- JSON keys the models read with another spelling than the API uses, found
  while writing the fixture: a follow-up task, named in the pull request.
- Publishing 1.1.0 to pub.dev: a person does that.

## Acceptance criteria

1. `dart test` passes with no network access and no API key →
   `test/charge_points_test.dart`
2. Every request in the tests goes through a mocked client, and a test asserts
   the key is sent only in the `X-API-Key` header →
   `test/charge_points_test.dart:clientAnswering`, test "sends the key only in
   the X-API-Key header"
3. A test parses a POI list into `POI` objects, and tests cover
   `ConnectionInfo.fromJson` with `PowerKW` absent, null, an integer and a
   decimal → `test/charge_points_test.dart`, groups "ChargePointsClient" and
   "ConnectionInfo.fromJson reads PowerKW"
4. The reply `Invalid API key.` with an error status gives a
   `ChargePointsException`, not a `FormatException` →
   `lib/src/api/client.dart:retrievePoiList`, test "a rejected key gives a
   ChargePointsException"
5. The error never contains the key → `lib/src/api/client.dart:_exception`,
   test "a reply that echoes the key does not leak it"
6. `ChargePointsClient(key)` compiles and behaves as before →
   `lib/src/api/client.dart:ChargePointsClient`, test "is still built from the
   key alone"
7. The rule 7 exception is removed with its decision record →
   `docs/agents/constitution.md`,
   `docs/decisions/DR-0001-remove-rule-7-exception.md`
8. `dart format --output=none --set-exit-if-changed .`, `dart analyze` and
   `dart test` pass → the pull request's check record

## Implementation sketch

1. Add `lib/src/api/charge_points_exception.dart` with `ChargePointsException`.
2. Export it from `lib/src/charge_points_base.dart`.
3. In `lib/src/api/client.dart`, add the optional `httpClient`, check the
   status code, decode in a helper that turns a `FormatException` into
   `ChargePointsException`, and check the decoded value is a list.
4. Add `test/fixtures/poi_list.json`.
5. Replace the body of `test/charge_points_test.dart` with offline tests that
   use `MockClient` from `package:http/testing.dart`.
6. Remove the exception from `docs/agents/constitution.md` and add the decision
   record.
7. Set the version to `1.1.0` in `pubspec.yaml` and add the `CHANGELOG.md`
   entry.
