---
title: "Wiki: the layers of instructions"
tags: [workflow, wiki, claude, memory]
created: "2026-12-02"
updated: "2026-12-08"
status: active
type: workflow
scope: claude
---

# Wiki: the layers of instructions

Where an instruction or a fact is written so that it reaches the sessions that need it, once. Part of [[workflow-wiki]]. The authoritative notes are [[claude-md-vs-vault-notes]] (CLAUDE.md versus vault) and [[memory-vault-split]] (auto-memory versus vault).

## The layers

| Layer | Path | Loaded | Holds |
|---|---|---|---|
| User-level CLAUDE.md | `~/dotfiles/claude/CLAUDE.md` | every session, every project, every profile | rules that hold everywhere: working style, numbers and claims, data and cluster, git, sessions and models, code style, the vault |
| Style rules (optional) | `~/dotfiles/claude/rules/` (for example `r-style.md`) | when a file matching their `paths:` is touched | language style; `r-style.md` and `bash-style.md` ship in `dotfiles/claude/rules/` |
| Project CLAUDE.md | `<repo>/CLAUDE.md` | every session in that repo | project invariants that break silently if forgotten, and one-line pointers into the vault; adds to the user level, does not repeat it |
| Vault notes | `~/vault` | on demand (a tool call), or by `/pickup` | knowledge: decisions, results, state and plans, records, patterns, concepts (see [[wiki-note-lifecycle]]) |
| Auto-memory | `~/.claude*/projects/<project>/memory/` | its index, every session in that project and profile | feedback on how to work with the user, pointers to external resources, the odd gotcha with no vault home |

## How the layers reach the three profiles

Each profile directory (`~/.claude`, and any other directory used through `CLAUDE_CONFIG_DIR`) symlinks `CLAUDE.md`, `settings.json`, `agents/` and `skills/` to `~/dotfiles/claude/`, so one edit there reaches all of them (install steps: `dotfiles/claude/README.md`). Auto-memory and history are not shared: each profile keeps its own. That is why a rule meant for every project belongs in the user-level CLAUDE.md, not in memory.

## Deciding where something goes

- It tells Claude what to do → a CLAUDE.md (user level if every project, else the project).
- It describes how something works, why it was chosen, or what a result was → a vault note, and the CLAUDE.md gets at most a one-line pointer.
- It is feedback about working with the user in one project and profile → auto-memory.
- A memory that restates a vault note is deleted; a memory that states a rule for every project moves to the user-level CLAUDE.md.
- Dated change history never goes in a CLAUDE.md; it goes in a `record` ([[note-type-taxonomy]]).

The template for a new project CLAUDE.md is [[templates/claude-md]]; the example project's is `data-pipeline/CLAUDE.md`.

## The vault's own CLAUDE.md

`CLAUDE.md` at the vault root tells sessions working in the vault what it is, where the code repos are, the note conventions in summary, and points to `/save` and `/pickup`. The canonical conventions are in [[note-type-taxonomy]].
