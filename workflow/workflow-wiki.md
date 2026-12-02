---
title: "Workflow wiki"
tags: [workflow, wiki, claude-code]
created: "2026-12-02"
updated: "2026-12-02"
status: active
type: workflow
scope: claude
---

# Workflow wiki

The entry point for how Claude Code and this vault work together. Six short overview pages, each of which summarises and links to the note that holds the rule; a rule lives in one place only.

## The method in one paragraph

Every working session is bound to one project and one deliverable. It starts by reading a short state note and the open plans for the project (`/pickup`) and ends by writing a disposable session log, overwriting the state note and committing the vault (`/save`). Rules for how Claude behaves live in CLAUDE.md files that load automatically; knowledge (decisions, results, rules introduced by a change, recurring bugs, literature) lives in typed vault notes that are read on demand. A small set of shared skills and agents review plans, code and manuscripts before results leave the machine, and permission rules gate the actions that cannot be undone, such as reading protected data and submitting to the cluster.

## Pages

| Page | Answers |
|---|---|
| [[wiki-session-cycle]] | How a session starts, runs and ends; what `/pickup` and `/save` do; how sessions hand work to each other |
| [[wiki-note-lifecycle]] | Where a piece of knowledge goes, what each note type is for, what is read, what is disposable |
| [[wiki-instruction-layers]] | What belongs in the user-level CLAUDE.md, a project CLAUDE.md, the vault, auto-memory and the style rules |
| [[wiki-agents-and-skills]] | Each shared skill and agent: purpose, trigger, what it may write |
| [[wiki-guardrails]] | The protected-data gate, the cluster gate, the git and worktree rules, and their known gaps |
| [[wiki-vault-upkeep]] | Lint, the post-commit hook, the fleeting sweep, plan archiving, graphify labels |

## Authoritative notes

- [[note-type-taxonomy]]: note types, folders, fields, statuses, linking.
- [[claude-md-vs-vault-notes]] and [[memory-vault-split]]: what goes where.
- [[data-pipeline]]: the example project index; copy its shape for your own projects.

## Where things live

- Vault (this repo, notes only): `~/vault` in these pages; change the path in the skills if yours differs.
- Code repos: anywhere outside the vault (for example `~/projects/<name>`); each has its own `CLAUDE.md`.
- Shared Claude config (user CLAUDE.md, `settings.json`, `agents/`, `skills/`): `~/dotfiles/claude/`, symlinked into each profile directory (`~/.claude`, and any other `CLAUDE_CONFIG_DIR`). An example ships in this repo under `dotfiles/claude/`.
