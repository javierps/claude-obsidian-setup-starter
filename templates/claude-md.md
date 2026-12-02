<!--
Template for a project CLAUDE.md, built from two R + Stan analysis projects and
stripped of their specifics. Copy it to <repo>/CLAUDE.md,
fill the {{...}} fields, and delete this comment and any section that does not apply.

What does NOT go in a project CLAUDE.md:
- Rules that hold in every project (no initiatives, the protected-data gate, ask before HPC,
  git pull with merge, no local fits, numbers with sources, worktrees, model
  routing). They live in the user-level CLAUDE.md (~/dotfiles/claude/CLAUDE.md).
- Code style shared by all projects. It belongs in user-level rules
  (~/dotfiles/claude/rules/); put only project additions here (e.g. test prefixes).
- Dated history, run logs and current state. History goes to vault `record` notes,
  choices to `decision` notes, current state to the vault handoff state note that
  /save overwrites.
- Long explanations. Put them in the vault code-layout note and link it.
Keep the file under about 250 lines: it is loaded on every request.
-->
# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Instructions

<!-- Only project-specific bans and limits; delete the section if there are none.
Prefer permissions.deny in a committed .claude/settings.json over prose for data folders. -->
- __YOU ARE NOT ALLOWED TO READ ANY FILES__ in `{{data folder}}/`. Discuss data only through the schema and the column names used in the scripts.
- {{other project-specific limit, e.g. "Run simulations with at most 4 worker processes"}}

## Project Overview

{{Two or three sentences: what is estimated, from what data, with which model, for what purpose.}}

**Driving question**: *{{the question the analysis answers}}*

**Status**: {{phase: exploratory / production runs / manuscript revision}}. Current state is in the vault state note, not here.

## Data sources and key dates

- **{{Data source}}**: {{origin, vintage, window, units, known gaps}}.
- **Key dates**: {{analysis window, interventions, surveys}}.
- **Time convention**: {{how dates map to model time, if it matters}}.
- Artefact names come from `{{paths helper}}`, never built by hand.

## Code map

Full map of every script, module and driver: vault note [[{{project}}-code-layout]]. Read it before exploring the code, and pass its path (`~/vault/permanent/{{project}}-code-layout.md`) to every exploration subagent.

- `analysis/NN_<stem>.R`: runnable steps; a number means it runs, no number means it is sourced.
- `analysis/utils/` (or `utils.R`): sourced modules. {{key modules, one line each}}
- `analysis/configs/`: one YAML per run; defaults in `{{config_defaults.yml}}`.
- `analysis/scratchpads/`: exploration only; nothing numbered calls it.
- `tests/`: {{test framework}}; folder rules in `tests/CLAUDE.md` if any.
- `.claude/`: project subagents (below), hooks and settings.

## Entry-point commands

```bash
Rscript analysis/00_make_configs.R                     # {{what it does}}
Rscript analysis/01_{{step}}.R -c <config.yml>          # {{what it does}}
Rscript {{test command}}                                # tests (fast; skips model fits)
```

## Subagents

<!-- Name every project agent with the moment to run it. User-level agents
(bug-pattern, the plan critics) are listed only when this project uses them.
The first three rows are examples of project agents; replace them with yours. -->

| Agent | Run it |
|---|---|
| `gate-runner` | after any edit under `analysis/` or `tests/`, before committing it |
| `contract-reviewer` | before merging a branch into `main` |
| `fit-assessor` | on every batch that comes back from the cluster, before any number from it is reported |
| `plan-code-critic`, `plan-logic-critic`, `plan-validation-critic` (user level) | through `/plan-review`, before presenting a plan on the results path; they propose and never edit |

## Model structure

{{Formula or compartment structure, observation model, priors, sampler settings, estimand.
Point to the deployed configs or term-set file that holds the source of truth.}}

## Rules

<!-- Numbered invariants only: one line each, each one a trap someone fell into.
The change behind each rule is a vault `record` tagged `rule`. -->

1. {{invariant}}
2. Refactors are golden-first and must prove identical output.
3. Thresholds and priors are config values, never code constants.

The change behind each rule is a vault `record` tagged `rule`.

## Convergence and chain selection

<!-- Keep in every project that fits MCMC models. -->

- A fit that feeds a reported result (manuscript, report, slides) passes a convergence check when it is produced: R-hat, bulk and tail ESS and divergences over all chains, through {{the gate or agent}}.
- Never subset chains without saying so. Before any subset, state that picking chains after the fact understates non-convergence, and lay out the alternatives: more chains or a longer warm-up, an ordering or relabelling constraint, stacking across modes, or reporting the multimodality as a result.
- A chain is dropped only under a vault decision note on chain exclusion ([[{{chain-exclusion-decision}}]]): record which chains and why with the run, and report the all-chains diagnostics and estimates alongside.
- Downgrading a convergence gate is a result-driving change: state it and ask first. A prior is never changed to favour the mode of the kept chains.

## Test suite

{{framework, location, how to run, which tests are slow and skipped by default}}

## Decisions (knowledge vault)

Decision notes: [[{{decision-note}}]] · [[{{chain-exclusion-decision}}]]. Technical: [[{{project}}-code-layout]]. Change records: `records/*-{{project}}-*`.

## Open methodological questions

- {{question}}

## Key R packages

{{packages}}

## Session Management (Knowledge Vault)

Vault: `~/vault`; project index [[{{project}}]]. Start a session with `/pickup` (state note, open plans, other sessions, runs in flight) and end it with `/save` (session log, state note, commit). Both are user-level skills; the rules shared by all projects are in the user-level CLAUDE.md.
