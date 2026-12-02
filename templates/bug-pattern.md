---
title: "{{title}}"
tags: [bug-pattern]
created: "{{date}}"
updated: "{{date}}"
status: active
type: bug-pattern
projects: []
---

# {{title}}

<!--
One note per recurring kind of bug, in patterns/, filename patterns/<slug>.md
(no date: the note grows as instances are added). Maintained by the
bug-pattern agent (~/dotfiles/claude/agents/bug-pattern.md):
- record: after a fix that affected results, append a row to Instances and
  add the project to `projects` if it is new.
- propose: compare Guard with a repo's tests, update that project's row in
  Coverage, and return the missing tests as proposals. It never writes tests.
Wikilink the project index of every project in `projects`, and every record
or decision note that documents an instance. Cite `file:line` for each instance.
-->

## Pattern

What goes wrong, in one or two sentences, in project-agnostic terms.

## How it shows

The symptom that gave it away: an odd number, a sign, a figure, a diagnostic. What question exposed it.

## Instances

| Date found | Project | Where (`file:line`) | How found | Fix commit | Runs affected |
|---|---|---|---|---|---|
|  | [[]] | `path:line` |  | `sha` |  |

## Guard

The check that catches this pattern, in general form: what it asserts, where it runs (input validation, fit time, post-processing, CI), and whether it fails or warns. Then one line per concrete form it takes in code.

## Coverage

| Project | Guarded? | Test or check (`path`) | Checked |
|---|---|---|---|
| [[]] | yes / partly / no |  | YYYY-MM-DD |

## Related

- [[]] — 
