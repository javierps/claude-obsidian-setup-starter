---
title: Note Type Taxonomy
tags: [workflow, zettelkasten, templates]
created: 2026-04-23
updated: 2026-12-01
status: active
type: workflow
scope: vault
---
# Note Type Taxonomy

This vault uses eleven note types with dedicated templates. Each type has a defined scope, a home folder, and a set of mandatory frontmatter fields.

## Types

| type | folder | scope | purpose |
|------|--------|-------|---------|
| `project-index` | `permanent/` | project | Entry point for one project. One note per project. |
| `concept` | `permanent/` | domain | Project-agnostic domain knowledge (e.g. immune boosting, Bayesian inference). Survives project archival. |
| `technical` | `permanent/` | project | Non-obvious architecture, fragilities, design decisions derivable only from reading the code carefully. |
| `decision` | `permanent/` | project | Architectural or methodological choices: context, alternatives, rationale, outcome. |
| `literature` | `references/` | domain | One note per paper. Claim, mechanism, relevance, project appearances. |
| `workflow` | `workflow/` | vault | Conventions and decisions about the note-taking system itself. |
| `fleeting` | `fleeting/` | any | Low-friction dump for TODOs, ideas, open questions. Promoted to a permanent type, archived, or deleted within ~14 days. |
| `handoff` | `handoff/` | project | A note one session writes for another session to act on: the project's current state (`kind: state`) or the plan for one piece of work (`kind: plan`). |
| `record` | `records/` | project | Dated, immutable record of one change that **introduces a rule** the project CLAUDE.md points at (ADR-style): what changed, why, the rule, how it was verified. Superseded, never rewritten. Not for changes that introduce no rule (see below). |
| `bug-pattern` | `patterns/` | domain | One recurring class of bug (silent fallback, a unit missing from a fit, ...): how it shows, instances, the guard that catches it, test coverage. Written by the `bug-pattern` agent; instances are recorded after any fix that affected results. Template: [[templates/bug-pattern]]. |
| `session-log` | `logs/` | project | What one session did. **Disposable** (see below). Template: [[templates/session-log]]. |

Session logs (`type: session-log`) live in `logs/` and are not considered permanent notes.

### Session logs — disposable

A log answers "what did that session do". It is written once by `/save`, never maintained, and may be deleted when it is no longer useful: nothing may depend on a log staying around. Two things follow:

- **Headline results do not live in logs.** A number that enters a manuscript, a decision or a supplement table goes into the project's results ledger (`permanent/<project>-results-ledger.md`: `technical` notes tagged `results-ledger`, one per project, one row per result with its source log). The ledger row is the durable copy; the log is its source.
- **Relaxed rules.** A log needs `title`, `type: session-log`, `created`, `project` and `tags`. No `updated` or `status`, no wikilink minimum (one link to the project index is enough), no `file:line` requirement. Older logs with `type: log` stay as they are; the lint script accepts both values.

Template: [[templates/session-log]].
### Record notes — changes that introduce a rule

A `record` keeps the history behind a rule that a project CLAUDE.md states (see [[claude-md-vs-vault-notes]]): one note per change, written when the change lands, **only if the change introduces a rule** (an invariant, a convention, a guard) that the CLAUDE.md points at. A change that introduces no rule belongs in git history and, if it matters for the story, in the session log. Records written for every change end up duplicating the logs and git history.

- **Folder and filename:** `records/YYYY-MM-DD-<project-short>-<slug>.md` (same date-prefix pattern as `logs/`).
- **Frontmatter:** the standard fields plus `project:` and `date:` (the day the change landed). Optional: `supersedes:` / `superseded_by:` (wikilinks), `decision:` (the decision note it carries out), `commits:` (SHAs), `gates:` (test files that hold the change).
- **Body:** **Change** (what), **Why**, **Rule** (the one-line invariant it introduces; required, and such records carry the tag `rule`), **Verification** (gates, goldens, equivalence checks), **Related**.
- **Requirements:** at least one wikilink (the project index first) and at least one `file:line` or commit citation. One change per record.
- **Lifecycle:** never rewritten or deleted. A later change writes a new record and both are cross-linked; the old one gets `status: superseded`.
- **Reading:** `/pickup` does not read records. Find them by grep on `records/` or through the Dataview table in the project index.

How the kinds split:

| kind | answers | changes over time |
|------|---------|-------------------|
| `decision` | why X was chosen over Y (methodological or architectural) | amended with dated "Update" sections |
| `technical` | how a component works now | rewritten as the code changes |
| `record` | what changed, and when | immutable; superseded by a later record |
| `session-log` | what one session did (many topics) | written once per session; disposable |
| results ledger | what the headline numbers were, by run | a row added per result that enters a manuscript or decision |

### Handoff notes — state and plans between sessions

A `handoff` is written by one session for another session to act on. It replaces two earlier habits: plans kept as fleeting notes, and the hand-edited "Active state" section of a project index.

- **Folder:** `handoff/`, with `handoff/archive/` for finished plans.
- **Two kinds**, set by `kind:`:
  - `state`: one per project, `handoff/<project>-state.md`. At most ten lines: the current or deployed run, what is in flight, open questions, the next step, a wikilink to the latest log. Overwritten by `/save`, never archived.
  - `plan`: one per piece of work, `handoff/YYYY-MM-DD-<project-short>-<slug>.md`. Holds the goal, the steps, the files, and what done looks like.
- **Frontmatter:** `title`, `type: handoff`, `kind`, `project`, `created`, `updated`; plans also carry `status`: `open`, `in-progress`, `done` or `dropped`. No `tags` required.
- **Requirements:** one wikilink (the project index). No `file:line` requirement, no 14-day retirement.
- **Lifecycle:** `/pickup <note>` sets a plan to `in-progress`; `/save` sets a plan the session finished to `done` and moves it to `handoff/archive/` with `git mv`; `/save handoff` writes a new plan for pending work. A plan that will not be carried out gets `status: dropped` and is archived.
- **Reading:** `/pickup` reads the project's state note and lists its open and in-progress plans from the frontmatter.

### Bug-pattern notes — recurring failure classes

A `bug-pattern` note describes one class of bug that has bitten more than once, so that a guard or a test can be proposed for the class and not only for the instance. The `bug-pattern` agent (`~/dotfiles/claude/agents/bug-pattern.md`) writes them, from [[templates/bug-pattern]].

- **Folder:** `patterns/`, one note per pattern, filename the pattern in kebab-case (`silent-fallback.md`). Not `permanent/`.
- **Frontmatter:** the standard fields; `project:` is not required (a pattern spans projects).
- **Sections:** Pattern, How it shows, Instances, Guard, Coverage.
- **Lifecycle:** instances are appended automatically after any fix that affected results (rule in the user-level CLAUDE.md). The agent proposes tests and never writes them.

### Fleeting notes — relaxed rules

`fleeting` is the only type exempt from the standard requirements. The point is to capture an idea before it evaporates, so:

- **Frontmatter is minimal** — only `title`, `type: fleeting`, `created` are required (no `tags`, `updated`, or `status`).
- **No wikilink minimum** — a fleeting note may have zero wikilinks.
- **No `file:line` citation requirement** — even when topically technical.
- **Atomicity still applies** — one idea per file. Easier to promote, archive, or delete cleanly.
- **Lifecycle:** promote to `permanent/` (rewrite frontmatter to the destination type), move to `fleeting/archive/` (kept as a record of an idea you decided not to pursue), or delete. Default retirement age **14 days** — surfaced by `/save sweep` and by `/pickup` run in the vault (see project [[CLAUDE]]).
- **Not for plans.** A plan that another session will carry out is a `handoff` note, not a fleeting note.
- **Sweep:** the 14-day retirement is applied by `/save sweep`: notes older than 14 days are promoted, moved to `fleeting/archive/`, or deleted on confirmation.

## Mandatory frontmatter fields

All notes:
```yaml
title, tags, created, updated, status, type
```

Additionally:
- `project:` — required on `technical`, `decision`, `record`, `handoff` and `session-log` notes
- `kind:` — required on `handoff` notes (`state` | `plan`); `handoff` notes are exempt from `tags`, and only plans carry `status` (with their own values, above)
- `date:` — required on `record` notes
- `scope:` — required on `workflow` notes (`vault` | `tool` | `claude`)
- `doi:`, `authors:`, `year:` — required on `literature` notes

## Status values

| value | meaning |
|-------|---------|
| `active` | current and accurate |
| `draft` | incomplete, do not rely on |
| `superseded` | replaced by another note (link to it) |
| `archived` | project ended; kept for reference |

## Linking conventions

- Internal links: wikilinks only — `[[note-name]]`
- External links: standard markdown — `[text](url)`
- Every permanent note must have at least 2 wikilinks (logs: one, the project index; handoff: one)
- First wikilink should point to the project-index or a concept note
- `technical` and `decision` notes must include at least one `file:line` citation (results ledgers, tagged `results-ledger`, cite their source log instead)
- `record` notes need at least one wikilink (the project index) and at least one `file:line` or commit citation

## Tagging conventions

- `project-index` notes: tag with the project name — `[my-project]`
- `concept` notes: tag with the domain — `[epidemiology, immunity]`
- `technical` and `decision` notes: tag with project + topic — `[[[my-project]], architecture]`; using wikilink to project index note for project tag.
- `record` notes: tag with project + topic, as `technical`; add `rule` when the record introduces an invariant stated in the project CLAUDE.md.
- `literature` notes: tag with domain — `[literature, immunity, epidemiology]`
- `workflow` notes: always include `[workflow]`

## Templates

All templates live in `templates/`. File names match the type:

- [[templates/project-index]]
- [[templates/concept]]
- [[templates/technical]]
- [[templates/decision]]
- [[templates/literature]]
- [[templates/workflow]]
- [[templates/fleeting]]
- [[templates/record]]
- [[templates/handoff]]
- [[templates/session-log]]
- [[templates/bug-pattern]]

## Lint

`scripts/lint_vault.py` checks the rules worth keeping: frontmatter present and valid YAML, a known `type`, the fields mandatory for that type, broken wikilinks, `file:line` citations in `technical` and `decision` notes, a `status` inside the vocabulary of the type and a note sitting in the home folder of its type. It runs from the vault post-commit hook and only reports, it never blocks a commit. `templates/`, `fleeting/archive/`, `CLAUDE.md` and `README.md` are skipped. Run it by hand with `python3 scripts/lint_vault.py` (`--summary` for counts only).

## Rationale

Keeping `concept` notes project-agnostic means they accumulate value across projects and survive archival. Keeping `technical` notes project-bound means they can be deprecated cleanly when the code changes. `record` notes exist so that dated change history has an atomic, linkable home outside the project CLAUDE.md (loaded every session) and outside `decision` notes (summarised by `/pickup decisions`). `workflow` notes are separated so they can be read by Claude as conventions without being mixed into domain or project content.

The `type: workflow, scope: claude` combination flags notes that Claude should treat as behavioural instructions during sessions — distinct from notes written for the user's own reference.
