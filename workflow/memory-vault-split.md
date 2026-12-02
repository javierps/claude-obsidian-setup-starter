---
title: Auto-memory vs vault vs CLAUDE.md
tags: [workflow, claude, memory]
created: 2026-12-01
updated: 2026-12-01
status: active
type: workflow
scope: claude
---

# Auto-memory vs vault vs CLAUDE.md

Which of the three stores a fact belongs in. Each fact goes in one place only.

## Convention

| Store | Holds | Does not hold |
|---|---|---|
| **Auto-memory** (`~/.claude*/projects/<project>/memory/`) | Behavioural feedback about how Claude should work with the user in that project (`feedback_*`), short pointers to external resources (`reference_*`), and the odd operational gotcha with no vault home (a cluster package-install recipe). | Decisions, results, run states, plans, change history, literature. These are all vault content. |
| **Vault** (this repo) | Decisions ([[note-type-taxonomy]] `decision`), results (the per-project results ledger), run state and plans (`handoff/`), rules introduced by a change (`records/`), literature, bug patterns. | Instructions on how Claude must behave. Those go in a CLAUDE.md. |
| **User-level CLAUDE.md** (`~/dotfiles/claude/CLAUDE.md`, shared by all profiles) | Rules that must hold in every project: HPC only through commit, push, pull; ask before any submission; verify the branch before a merge; no local Stan fits; ask interactively. | Project specifics; those go in the project CLAUDE.md. |

Rules of thumb:
- A `project_*` memory that restates a vault note is deleted. It costs context in every session and drifts from the note.
- A memory that states a rule for every project moves to the user-level CLAUDE.md. Memory is per profile and per project, so a rule kept there reaches only one profile.
- Vault notes never wikilink to memory files, because Obsidian cannot resolve them. Copy the content into the note instead.
- Keep `MEMORY.md` index lines under about 200 characters. The index is loaded in every session.

## Rationale

Auto-memory grows quietly. Left alone, a project's memory folder fills with `project_*` files that restate vault notes, and its index (loaded in every session) grows to many kilobytes. Auto-memory is also per profile (`~/.claude` and any other `CLAUDE_CONFIG_DIR`), so what one profile learned the others never see. The vault and the shared user-level CLAUDE.md reach every profile.

## Scope

Claude-facing, all projects and all profiles.

## Examples

- Cleaning an overgrown project memory: delete the `project_*` files that restate vault notes and the stale ones; keep the few with no vault home (an editor gotcha, a cluster package-install recipe); move bug classes to `bug-pattern` notes; back up the folder first.
- Correct: "the user wants dry-run output shown before any submission" → `feedback_*` memory.
- Incorrect: "run 21 LOO favours model X" → memory. It belongs in the project results ledger.

## Related

- [[claude-md-vs-vault-notes]]: the same split between CLAUDE.md and vault notes
- [[note-type-taxonomy]]: where each kind of vault content lives
