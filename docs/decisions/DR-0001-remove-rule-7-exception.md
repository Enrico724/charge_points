---
title: Remove the rule 7 exception for the live-API test
date: 2026-12-14
task: CP-2
status: Proposed
approver: Enrico Moschella
---

## Decision

Remove the one exception listed in `docs/agents/constitution.md`: "Rule 7,
`test/charge_points_test.dart`: the test predates the rule and calls the live
API with a placeholder key. Until it is replaced by an offline test."

Rule 7 itself does not change. After this decision it holds without exception:
tests never need a real API key or the live network.

## Why

The exception named its own end: the day the live test is replaced by an
offline one. CP-2 replaces it. `test/charge_points_test.dart` now runs against
`test/fixtures/poi_list.json` through a mocked HTTP client, and no test
contacts the Open Charge Map host.

## What it costs

- The tests no longer show that the live API still answers in the shape the
  models expect. A change in the Open Charge Map schema is found by a caller,
  or by a person running the example with their own key, not by `dart test`.
- The fixture is written by hand in the shape of a v3 reply, with made-up
  data. It was not recorded from the live API, because that needs a key. It
  must be kept in step with the schema by hand.

## Approval

This record is `Proposed`. Merging the pull request that carries it, by a
person with authority over the architecture, approves it; set `status` to
`Approved` then.
