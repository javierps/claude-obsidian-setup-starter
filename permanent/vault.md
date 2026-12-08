---
title: Vault
tags:
  - project-index
  - vault
created: 2026-12-08
updated: 2026-12-08
status: active
type: project-index
stack: Markdown notes (Obsidian) + Python lint script
---

# Vault

The vault's own project note. Sessions run inside the vault itself (conventions, templates, lint, workflow pages) are saved under the project `vault`: `/save` writes `project: "[[vault]]"` in their logs and state note, so this note keeps those links resolving. Conventions for every note type are in [[note-type-taxonomy]], and the whole workflow in [[workflow-wiki]].

## State

Current state and next step: `handoff/vault-state.md` (written by the first `/save` run in the vault, overwritten by every later one). Open plans: `handoff/` notes with `kind: plan` and `project: "[[vault]]"`.

## Key technical notes

- `scripts/lint_vault.py` and `scripts/hooks/post-commit` — the lint and its commit hook ([[wiki-vault-upkeep]])
- `dotfiles/claude/` — the example user-level layer: skills, agents, hooks, rules ([[wiki-agents-and-skills]], [[wiki-guardrails]])

## Decisions

- `<[[decision-note]]>` — vault conventions you change go here as `decision` notes

## Records

Changes that introduce a rule a CLAUDE.md points at: `records/*-vault-*`.
