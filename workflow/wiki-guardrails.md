---
title: "Wiki: guardrails"
tags: [workflow, wiki, claude-code, guardrails]
created: "2026-12-02"
updated: "2026-12-02"
status: active
type: workflow
scope: claude
---

# Wiki: guardrails

The gates on the actions that are hard to undo: reading protected data, submitting to the cluster, and changing shared git history. Part of [[workflow-wiki]]. The rules are stated in the user-level CLAUDE.md (example in `dotfiles/claude/CLAUDE.md`, sections "Data and cluster" and "Git and parallel sessions"); this page says how they are enforced and where enforcement is incomplete.

## Protected data

- **Rule:** raw sensitive inputs live in one protected folder (`~/protected/` in the example). Every read there asks the user. Never copy, link or route around the gate.
- **Enforcement:** the ask rule `Read(~/protected/**)` in `dotfiles/claude/settings.json`.

## Cluster submission

- **Rule:** ask before any `sbatch` or any driver that submits; show the dry run, wait for a yes. Code reaches the cluster only through commit, push and pull in a clean cluster checkout; `rsync` only brings outputs back. Long model fits do not run on the local machine.
- **Enforcement:** the rule in the user-level CLAUDE.md ([[wiki-instruction-layers]]), and Claude Code's normal permission prompt for any Bash command not on an allow list.

## Git and parallel sessions

Rules only, no hook: pull with merge, never rebase; check the branch and that no merge is in progress before merge, commit or push; push an explicit refspec; one worktree and branch per parallel session, one session owns the main checkout; stage by explicit path, never `git add -A`. Approval delegated to another session covers commits and renders, never cluster runs or pushes.

## Known gaps

- The ask rule covers the Read tool only. Grep, Glob and Bash commands (`cat`, `cp`, a script that reads the folder internally) are not covered by it. A PreToolUse hook on Bash, Read, Grep and Glob that resolves paths and symlinks closes part of this; the one in the source setup still has gaps and is not shipped here yet.
- Nothing but the CLAUDE.md rule stops a cluster submission whose command is already allowed. A PreToolUse hook that asks on `sbatch` (and `srun`, `salloc`, `scp`, `rsync` into the cluster) is the next layer; it is not shipped here yet.
- A project `settings.local.json` that allows broad reads (for example everything under the home directory) or `git push` may weaken the user-level rules. Check each project's settings.
- None of this has been tested in bypass-permissions mode, where prompts do not appear.
- If `~/dotfiles` has no git remote, the shared config has no off-machine copy.
