---
name: pickup
description: "Start work on a project from the knowledge vault: state handoff, open plan notes, other sessions and branches, runs in flight, then one proposed next step. Use when the user types /pickup, or asks to resume, pick up or catch up on a project."
---

# /pickup

Brief the user on where a project stands and propose the next step. Reads the knowledge vault at `~/vault` and the current repo. Writes nothing and starts no work until the user chooses; the one write it makes is the `status` of a plan note the user picks up.

Named `pickup` because `/resume` is a built-in Claude Code command.

## Arguments

| Form | Does |
|---|---|
| `/pickup` | The brief below |
| `/pickup <note>` | The brief, then read the plan note `handoff/<note>.md` and restate its plan as steps; on the user's yes, set its `status` to `in-progress` and start |
| `/pickup decisions` | The brief, plus a one-line summary of each decision note of the project |

## Gathering

Where the Agent tool is available, hand steps 1 to 7 to one read-only subagent on the cheapest available model and ask for the brief in the format below, 300 words at most. Otherwise do them inline under the same limits. Read sections, not whole notes.

1. **Project.** Vault name from the wikilink in the project CLAUDE.md; else the repo folder name in kebab-case.
2. **State.** `handoff/<project>-state.md` and its `updated` date. If it is missing, the `## Pending` section of the newest file in `logs/` whose name contains the project's short name. Nothing older.
3. **Plans.** Notes in `handoff/` (not `handoff/archive/`) with `kind: plan`, this project, and `status` `open` or `in-progress`: title, status and `created` only.
4. **Repo.** Current branch, `git status --short` (count, first ten lines), commits ahead of and behind the upstream, `git worktree list`, and branches not merged into the main branch.
5. **Other sessions.** If session-listing tools exist in this environment, list the other open sessions whose folder is this repo or one of its worktrees: title, last activity, running or idle. Mark those that share this checkout. If no such tool exists, write "not available here" and do not infer sessions from anything else.
6. **Runs in flight.** If the repo has a run-status script, run it and keep its summary lines. Otherwise write "no run-status script". Never connect to a cluster or submit anything.
7. **Agent reports.** The newest report of each project agent that writes one (for example a fit assessment), by path and date only.

## The brief

Fixed order, short lines, no preamble:

- **State** (as of the date in the note). Say so if that date is older than the newest log.
- **Open plans**: count, then one line each, in-progress first, then oldest first.
- **Repo and sessions**: branch, uncommitted changes, unmerged branches, other sessions. Put a warning first if another session shares this checkout or the branch is not the one the state note expects.
- **Runs in flight**.
- **Proposed next step**: one, with the reason in a clause, and at most two alternatives.

Then ask which to take, and wait.

## In the vault itself

When the working directory is the vault, skip steps 4 to 7 and report housekeeping instead: the number of notes in `fleeting/` and those with `created` older than 14 days, and the summary line of `scripts/lint_vault.py --summary`.

## Rules

- Never read `~/protected/`.
- Do not read decision notes, records or older logs unless the user asks or the argument says so.
- State what could not be checked. Do not fill a gap with a guess.
