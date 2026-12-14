---
title: Read the JSON keys Open Charge Map sends
date: 2026-12-14
summary: Five model fields are always null because their constructors read a JSON key spelled differently from the one the API sends; read the right keys and assert each field in a test.
task: CP-3
status: Draft
surfaces:
  - lib/src/model/poi.dart
  - lib/src/model/data_provider.dart
  - lib/src/model/user_comment.dart
  - test/charge_points_test.dart
  - pubspec.yaml
  - CHANGELOG.md
---

## Problem

Five `fromJson` constructors read a key the Open Charge Map v3 API does not
send, so the field is always `null` for every caller (constitution rule 6).

| Dart field                           | Key read today           | Key the API sends        |
| ------------------------------------ | ------------------------ | ------------------------ |
| `POI.statusTypeId`                   | `StatusTypeId`           | `StatusTypeID`           |
| `POI.submissionStatusTypeId`         | `SubmissionStatusTypeId` | `SubmissionStatusTypeID` |
| `SubmissionStatus.isLive`            | `isLive`                 | `IsLive`                 |
| `DataProviderStatusType.description` | `description`            | `Title`                  |
| `UserComment.userCommentType`        | `UserCommentType`        | `CommentType`            |

## Decision

Read the key the API sends in each of the five places. Nothing else changes:
no Dart field is renamed, retyped, added or removed.

**Sources.** Each key was checked on 2026-12-14 against two published sources.
No live reply was used: the session had no API key.

- The OpenAPI definition Open Charge Map publishes,
  `openchargemap/ocm-docs`, `Model/schema/ocm-openapi-spec.yaml`: schemas
  `POI`, `SubmissionStatusType`, `DataProvider` and `UserComment`.
- The classes the API server serialises, `openchargemap/ocm-system`,
  `API/OCM.Net/OCM.API.Model/Base/`: `ChargePoint.cs`,
  `SubmissionStatusType.cs`, `DataProviderStatus.cs`, `UserComment.cs`, and
  `Extended/SimpleReferenceType.cs`.

The two agree on four keys. They disagree on the fifth: the OpenAPI definition
names the title of `DataProviderStatusType` `description`, while the server
class inherits `ID` and `Title` from `SimpleReferenceDataType` and has no
`description`. The server class decides, because it is what produces the
reply. The OpenAPI text reads like a search-and-replace slip: its property is
described as "The Title of this status type", and one of its own examples
replaces `Title` with `description` in every nested object.

**Version.** `1.1.1`, with a `CHANGELOG.md` entry: a fix, with no change to the
public API. A caller that relied on these fields being `null` sees values now.

### Alternatives considered

- Read `Title` and fall back to `description` for `DataProviderStatusType` —
  covers the OpenAPI text as written, but keeps a key no reply is known to
  carry, against rule 6. A person with an API key can settle it with one live
  reply.
- Rename `DataProviderStatusType.description` to `title`, and
  `UserComment.userCommentType` to `commentType`, to mirror the API names — an
  incompatible change to exported fields (rule 2), and the task rules it out.
- Leave the version alone and add no changelog entry — callers of a published
  package would get new values with no notice.

## Scope

In scope:

- The five keys above.
- A test that asserts a non-null value for each fixed field.
- Version `1.1.1` and its changelog entry.

Out of scope:

- New fields and new endpoints.
- `test/fixtures/poi_list.json`: it already carries the five keys in the
  spelling the API sends, so it does not change.
- `UserComment.commentTypeId` is a non-nullable `int`, while the server class
  declares `CommentTypeID` as `int?`; a reply without it would throw. Making
  it nullable changes an exported field's type, so a person decides: named in
  the pull request, not changed here.
- Publishing 1.1.1 to pub.dev: a person does that.

## Acceptance criteria

1. Each of the five keys is confirmed or fixed, with the source named in the
   task thread → `lib/src/model/poi.dart:POI.fromJson`,
   `lib/src/model/poi.dart:SubmissionStatus.fromJson`,
   `lib/src/model/data_provider.dart:DataProviderStatusType.fromJson`,
   `lib/src/model/user_comment.dart:UserComment.fromJson`, and the session
   summary on CP-3
2. A test asserts a non-null value for every field whose key was fixed →
   `test/charge_points_test.dart`, test "reads the keys Open Charge Map sends
   (CP-3)"
3. A POI without the two optional ids still parses, with `null` for both →
   `test/charge_points_test.dart`, test "parses a POI that has only the
   required fields"
4. `dart format --output=none --set-exit-if-changed .`, `dart analyze` and
   `dart test` pass → the pull request's check record

## Implementation sketch

1. In `lib/src/model/poi.dart`, read `StatusTypeID`, `SubmissionStatusTypeID`
   and `IsLive`.
2. In `lib/src/model/data_provider.dart`, read `Title` for
   `DataProviderStatusType.description`.
3. In `lib/src/model/user_comment.dart`, read `CommentType`.
4. In `test/charge_points_test.dart`, add the test for the five fields and the
   two `null` assertions.
5. Set the version to `1.1.1` in `pubspec.yaml` and add the `CHANGELOG.md`
   entry.
