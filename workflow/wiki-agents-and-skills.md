---
title: "Wiki: agents and skills"
tags: [workflow, wiki, claude-code, agents]
created: "2026-12-02"
updated: "2026-12-08"
status: active
type: workflow
scope: claude
---

# Wiki: agents and skills

The shared skills (slash commands) and agents (subagents with their own tools and model), what each is for and when it runs. Part of [[workflow-wiki]]. All live in `~/dotfiles/claude/` and reach every profile ([[wiki-instruction-layers]]); this repo ships them under `dotfiles/claude/`. Each file's own text is authoritative; this page is the index.

A skill runs in the calling session and follows its instructions there. An agent runs separately with a fixed tool list and model, gets only the brief it is handed, and returns a report.

## Skills (`~/dotfiles/claude/skills/<name>/SKILL.md`)

| Skill | For | Runs | Writes |
|---|---|---|---|
| `pickup` | brief on a project's state and propose a next step | start of a session | only a plan's `status` |
| `save` | session log, state note, vault commit | end of a session | vault notes, vault commit and push |
| `plan-review` | review a plan before approval with three critics in parallel; verify findings, revise the plan | automatically before presenting a plan that touches data preparation, models, simulators, reported numbers, configs, priors, thresholds, Stan files or fixtures (user-level CLAUDE.md, "Numbers and claims") | a `## Review` section in the plan, nothing else |
| `inference-review` | find what would invalidate inference while the code still runs (dates, scaling, indexing, likelihood windows, filters, effects reaching the model, inits and chains) | offered before each production batch | `reviews/inference/` in the code repo; asks `bug-pattern` for missing tests |
| `number-audit` | check every number and statement of a manuscript against its source tables | offered before every submission render | `reviews/number-audit/` in the code repo |
| `graphify` | build a knowledge graph of a code repo (third-party skill, not shipped here) | on `/graphify` | `graphify-out/` in the code repo (see [[wiki-vault-upkeep]]) |

## Agents (`~/dotfiles/claude/agents/<name>.md`)

| Agent | Model | For | Limits |
|---|---|---|---|
| `plan-code-critic` | sonnet | code problems in a plan: reuse missed, oversized change, contract breaks, step order, route to the cluster | read-only; run by `plan-review` |
| `plan-logic-critic` | opus | the scientific logic: unstated results changes, undefined thresholds, estimand moves, weakened convergence gates | read-only; run by `plan-review` |
| `plan-validation-critic` | opus | whether the plan will show the science is right: recovery, known-answer cases, invariants, end-to-end run, stale fixtures | read-only; run by `plan-review` |
| `bug-pattern` | sonnet | RECORD an instance after any fix that affected results (automatic); PROPOSE missing validation tests for a repo | writes only `patterns/*.md` in the vault; proposes tests, never writes them; never pushes |
| `data-guardian` | sonnet | the only reader of the protected folder: structure and summaries of the files a brief names ([[wiki-guardrails]]) | Read only, each read approved by the user; never raw records; never edits, copies or moves |
| `hpc-planner` | sonnet | a cluster submission plan from dry runs, config checks and read-only cluster checks | never submits, pushes, pulls or syncs; never starts a watcher |

Model values are the `model:` lines in each agent file. Three critics with separate briefs catch more than one general reviewer: code, scientific logic and validation each need a different reading of the plan. The pattern catalogue they and `inference-review` draw on is in `patterns/` (one note per recurring bug, from [[templates/bug-pattern]]).

## When they chain

- A plan on the results path → `plan-review` → three critics → revised plan → user approval.
- Before a production batch → a dry run of the submission and the offer of `inference-review` (which calls `bug-pattern` PROPOSE) → user approval → submission.
- After a fix that affected results → `bug-pattern` RECORD.
- Before a submission render → offer `number-audit`.
