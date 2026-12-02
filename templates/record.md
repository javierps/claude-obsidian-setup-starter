---
title: "{{title}}"
tags: []
created: "{{date}}"
updated: "{{date}}"
status: active
type: record
project: 
date: "{{date}}"
supersedes: 
superseded_by: 
decision: 
commits: []
gates: []
---

# {{title}}

<!--
One change per record, written when the change lands. Never rewritten: a later
change writes a new record, both are cross-linked, and this one gets
status: superseded. Needs at least one wikilink (project index first) and at
least one file:line or commit citation. Add the tag `rule` when the change
introduces an invariant stated in the project CLAUDE.md.
-->

## Change

What changed, in code or conventions. Include `file:line` references or commit SHAs.

## Why

The problem or decision that forced the change. Link the `decision` note if one exists.

## Rule

The one-line invariant this change introduces, if any (as stated in the project CLAUDE.md). Otherwise: none.

## Verification

Gates, goldens or equivalence checks that hold the change.

## Related

- [[]] — 
