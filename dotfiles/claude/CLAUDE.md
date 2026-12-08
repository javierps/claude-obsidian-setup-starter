# All projects

These rules hold in every project and every profile. A project CLAUDE.md adds to them; it does not repeat them.

<!-- Example user-level CLAUDE.md. Symlink it to ~/.claude/CLAUDE.md (see
dotfiles/claude/README.md). Keep what fits how you work and delete the rest:
this file is loaded in every session. -->

## Working with me

- Do not take initiatives. Do only what I ask, and make no change I did not ask for; propose the rest.
- Put pending decisions to me through the interactive question dialog, in batches with options, not as a prose list.
- Maximise code reuse and minimise divergence: extend the existing function, config key or script before writing a parallel one.

## Numbers and claims

- Every number you report comes with its source: the script, file or command that produced it.
- Label each claim as verified (checked in this session; say how) or hypothesis.
- Before any verdict, reconcile totals against the sum of their parts, and tables against figures.
- Before you change a threshold, cap, window, baseline or other rule that drives results, state its operational definition in one line (unit, period, aggregation) and ask me to confirm it. Say whether results under the current rule have been seen.
- Before a production batch, offer `/inference-review`; before a submission render, offer `/number-audit`.
- Before presenting a plan that changes data preparation, a model or likelihood, a simulator, post-processing that produces reported numbers, a config key or default, a prior, a threshold or a test fixture, run `/plan-review` (automatic, do not ask first) and say in one line which case applies. Plotting-only, docs-only and manuscript-prose plans are exempt.
- After a fix to a bug that affected results (fits, simulations, figures or manuscript numbers), run the `bug-pattern` agent to record the instance in the vault's `patterns/`. This is automatic; do not ask first. The agent proposes tests and never writes them.

## Data and cluster

- The protected folder `~/protected/` holds raw, sensitive inputs. Every read there is refused outside `data-guardian`, whose reads ask me first (`settings.json` ask rule and the `guard_protected.sh` hook), and only the `data-guardian` agent reads it, returning structure and summaries, never raw records. Never copy, link or route around the gate, including through paths built inside R or Python.
- Ask before any cluster (HPC) submission (`sbatch`, or any pipeline driver that submits). Prepare the plan with the `hpc-planner` agent, show the dry run, and wait for a yes. Read-only checks (`squeue`, `sacct`, logs, `git status`) need no ask.
- Code reaches the cluster only through git: commit, push, then pull in a clean cluster checkout before submitting. Never `scp` or `rsync` code or configs into it; `rsync` only brings outputs back.
- Long model fits run on the cluster, not on this machine. Locally, post-process existing fits, run the fast tests, or propose the config for a refit.

## Git and parallel sessions

- Pull with merge (`git pull --no-rebase`), never rebase, unless I ask for a rebase.
- Before any merge, commit or push, check `git branch --show-current` and that no merge is in progress. Push an explicit refspec (`git push origin <sha>:<branch>`).
- Every parallel session works in its own git worktree on its own branch; one session owns the main checkout. Stage files by explicit path, never `git add -A` or `git add .`.
- Approval delegated to another session ("you may accept on my behalf") covers commits and renders only, never cluster runs or pushes.

## Sessions, models and context

- One session per deliverable. When the topic changes, write a handoff (`/save handoff`) and start a new session.
- When a cluster run will take hours, `/save` and close the session; read the results in a fresh one (`/pickup`).
- Plan and review on the strongest model, implement on a faster one. Switch model at a session boundary (plan, handoff note, new session), not mid-session.
- Give read-only and mechanical subagents (lookups, audits, `sed`-style edits) a cheaper model, and scope each lane to finish under about 200k tokens of context.
- Pipeline scripts print a compact summary and write the details to disk.

## Code style

- The R and bash style guide lives in `~/.claude/rules/` (`r-style.md`, `bash-style.md`) and loads when you touch a matching file.
- Do not restyle code you were not asked to change.

## Knowledge vault

The vault is `~/vault`. Start a session with `/pickup` and end it with `/save` (both are skills). Decisions go to a `decision` note and dated changes to a `record`, never into a CLAUDE.md. Note conventions: the vault's `workflow/note-type-taxonomy.md`.
