---
name: spec-authoring
description: Write or review a short spec before implementing a non-trivial change - one touching three or more files, adding behaviour, a permission or a public interface. Covers the file name, the frontmatter, the five sections and acceptance criteria that point at the code that meets them.
---

# Spec authoring

A spec is how a change is reviewed before code exists. It makes the plan, the
boundaries and the definition of done explicit, so the review of the code is a
check against something agreed.

## When to write one

Before implementing anything that touches three or more files, adds behaviour,
or adds a permission or a public interface. Skip it for a typo or a contained
fix; writing one out of duty is overhead.

## Where and how

Copy `docs/specs/SPEC-template.md` to
`docs/specs/SPEC-<item-key>-<three-to-five-word-topic>.md`.

- **Frontmatter:** `title`, `date`, a one-line `summary`, the work item in
  `task`, `status` (`Draft`, `Approved`, `Implemented` or `Superseded`) and
  `surfaces`, the files and directories the change touches.
- **Five sections, in order:** Problem, Decision (with the alternatives that
  lost and why), Scope (in and out), Acceptance criteria, Implementation
  sketch.
- **Acceptance criteria** are numbered and checkable. Each ends with `→` and the
  file, or `file:symbol`, where it is met, so a reviewer can trace it.

## Changing a spec

A spec in review or in implementation can be amended; say what changed and why
in the pull request. Never delete a spec or reuse its name: mark it
`Superseded` and name its replacement, so readers can tell current design from
old.
