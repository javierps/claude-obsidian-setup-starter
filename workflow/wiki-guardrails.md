---
title: "Wiki: guardrails"
tags: [workflow, wiki, claude-code, guardrails]
created: "2026-12-02"
updated: "2026-12-08"
status: active
type: workflow
scope: claude
---

# Wiki: guardrails

The gates on the actions that are hard to undo: reading protected data, submitting to the cluster, and changing shared git history. Part of [[workflow-wiki]]. The rules are stated in the user-level CLAUDE.md (example in `dotfiles/claude/CLAUDE.md`, sections "Data and cluster" and "Git and parallel sessions"); this page says how they are enforced and where enforcement is incomplete.

## Protected data

- **Rule:** raw sensitive inputs live in one protected folder (`~/protected/` in the example). Only the `data-guardian` agent reads it, each read approved by the user, and it returns structure and summaries, never raw records ([[wiki-agents-and-skills]]). Never copy, link or route around the gate.
- **Enforcement, three layers:**
  - the PreToolUse hook `dotfiles/claude/hooks/guard_protected.sh` on Read, Grep, Glob and Bash. It resolves paths and symlinks. Read, Grep and Glob into the folder ask inside `data-guardian` and are refused elsewhere; a Grep or Glob rooted at `~` or above is refused. A Bash command that names the folder outside quotes, or a path that resolves into it, is refused.
  - the Bash sandbox (`sandbox.filesystem.denyRead` in `settings.json`), which masks the folder in every Bash call, including reads the hook does not match.
  - the ask rule `Read(~/protected/**)` in `settings.json`.

## Cluster submission

- **Rule:** ask before any `sbatch` or any driver that submits; the `hpc-planner` agent prepares the plan from dry runs, then show it and wait for a yes. Code reaches the cluster only through commit, push and pull in a clean cluster checkout; `rsync` only brings outputs back. Long model fits do not run on the local machine.
- **Enforcement:** the PreToolUse hook `dotfiles/claude/hooks/guard_hpc.sh` asks before `sbatch`, `srun`, `salloc`, `scp` or `rsync` towards a remote host, a local Stan fit, and running a `run_*.sh` or `submit_*.sh` script. The ask rules in `settings.json` cover the same commands and `ssh` and `git push`.

## Git and parallel sessions

Rules only, no hook: pull with merge, never rebase; check the branch and that no merge is in progress before merge, commit or push; push an explicit refspec; one worktree and branch per parallel session, one session owns the main checkout; stage by explicit path, never `git add -A`. Approval delegated to another session covers commits and renders, never cluster runs or pushes.

## Known gaps

- The protected-folder hook does not match quoted paths (`cat "$HOME/protected/x"`), a bare folder name after a `cd` (`cd ~ && ls protected`), or scripts that open the folder themselves. The Bash sandbox masks those reads, so it must stay enabled with `allowUnsandboxedCommands: false`.
- Read, Grep and Glob are not sandboxed; only the hook stops them. A symlink is resolved, but a bind mount or a copy made outside Claude Code is not seen.
- The cluster hook matches command text: a submit script under another name, or a submission inside a script the hook does not recognise, is asked only if the command is not already allowed.
- A project `settings.local.json` that allows broad reads (for example everything under the home directory) or `git push` may weaken the user-level rules. Check each project's settings.
- None of this has been tested in bypass-permissions mode, where prompts do not appear.
- If `~/dotfiles` has no git remote, the shared config has no off-machine copy.
