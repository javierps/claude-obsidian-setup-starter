---
title: "Wiki: the session cycle"
tags: [workflow, wiki, sessions]
created: "2026-12-02"
updated: "2026-12-02"
status: active
type: workflow
scope: claude
---

# Wiki: the session cycle

How one working session starts, runs and ends, and how sessions pass work to each other. Part of [[workflow-wiki]].

## The cycle

```mermaid
flowchart TD
    A["/pickup"] -->|reads| S["state note: handoff/project-state.md"]
    A -->|lists| P["open plan notes in handoff/"]
    A -->|checks| R["repo: branch, worktrees, unmerged branches, runs in flight"]
    A --> N["one proposed next step; user chooses"]
    N --> W["work: plan, /plan-review, implement, test"]
    W --> V["/save"]
    V -->|writes| L["logs/ session log (disposable)"]
    V -->|overwrites| S
    V -->|archives finished plans| H["handoff/archive/"]
    V -->|"optional: handoff"| P
    V --> C["commit vault (and push unless no-push)"]
```

## Start: `/pickup`

Defined in `~/dotfiles/claude/skills/pickup/SKILL.md` (shipped as `dotfiles/claude/skills/pickup/`). Reads the project's state note, lists open and in-progress plans from their frontmatter, reports the repo state, other sessions and runs in flight, then proposes one next step and waits. It writes nothing except setting a plan's `status` to `in-progress` when `/pickup <note>` picks it up. It does not read decisions, records or older logs unless asked (`/pickup decisions` adds a one-line summary of each decision note). Run inside the vault, it reports housekeeping instead (see [[wiki-vault-upkeep]]).

## End: `/save`

Defined in `~/dotfiles/claude/skills/save/SKILL.md` (shipped as `dotfiles/claude/skills/save/`). Default steps: write a session log, add results-ledger rows for headline numbers, overwrite the state note (at most ten lines), mark worked plans `in-progress` or `done` and `git mv` done ones to `handoff/archive/`, commit only the files it wrote, push. Arguments add steps:

| Argument | Adds |
|---|---|
| `handoff` | a plan note for the pending work |
| `decisions` | proposes `decision` notes and rule-introducing `record`s |
| `fleeting` | captures in-flight ideas in `fleeting/` |
| `sweep` | retires fleeting notes older than 14 days |
| `full` | `decisions` + `fleeting` + `sweep` |
| `no-push` | commit without pushing |

`/save` never commits the code repo; it only reports uncommitted changes there.

## Rules around the cycle

From the user-level CLAUDE.md (section "Sessions, models and context"), see [[wiki-instruction-layers]]:

- One session per deliverable. When the topic changes, `/save handoff` and start a new session.
- When a cluster run will take hours, `/save` and close; read the results later in a fresh session with `/pickup`.
- Plan and review on the strongest model, implement on a faster one; switch model at a session boundary, through a plan note.
- Parallel sessions each get their own git worktree and branch (see [[wiki-guardrails]]).

## Handoff notes

Two kinds, both in `handoff/`; the format is in [[note-type-taxonomy]] and [[templates/handoff]]:

- **state**: one per project, overwritten by every `/save`, never archived. It is what the next `/pickup` reads first.
- **plan**: one per piece of work, with goal, steps, files and "done when". Status runs `open` → `in-progress` → `done` (or `dropped`), then the note moves to `handoff/archive/`.

A plan is how one session hands a task to another; a fleeting note is not used for this.
