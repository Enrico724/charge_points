## 1.0.0

- Initial version.

## 1.0.1

- Added Docs

## 1.1.0

- `ChargePointsClient` takes an optional `httpClient`, so callers and tests can
  supply their own `http.Client`. `ChargePointsClient(key)` works as before.
- `retrievePoiList` throws the new `ChargePointsException`, with the status
  code and the start of the reply, when Open Charge Map does not answer with a
  successful JSON list (a rejected key, for example). Before, the caller got a
  `FormatException` or a `TypeError` from parsing the error text.
- Tests run offline against a mocked HTTP client.

## 1.1.1

- Five fields that were always `null` are now filled, because the models read
  the JSON keys Open Charge Map sends: `POI.statusTypeId` (`StatusTypeID`),
  `POI.submissionStatusTypeId` (`SubmissionStatusTypeID`),
  `SubmissionStatus.isLive` (`IsLive`), `DataProviderStatusType.description`
  (`Title`) and `UserComment.userCommentType` (`CommentType`). No class, field
  or type changes.
