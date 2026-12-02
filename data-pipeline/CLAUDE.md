# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> **Template note.** This is the project-level `CLAUDE.md` for the dummy `data-pipeline` project that ships with the vault template, laid out as `templates/claude-md.md`. In a real setup it sits at the root of the code repo, not in the vault. Sections marked `<…>` are placeholders: fill them in for your real project, or delete the section if it does not apply. Rules that hold in every project live in the user-level CLAUDE.md (`dotfiles/claude/CLAUDE.md`) and are not repeated here.

## Instructions

- __YOU ARE NOT ALLOWED TO READ ANY FILES__ in `data/raw/`. Discuss data only through the schema and the column names used in the scripts.
- `<other project-specific limit, e.g. "Run simulations with at most 4 worker processes">`

## Project Overview

`<Two or three sentences: what the project produces, from what data, with which method, for what purpose.>`

**Driving question**: *`<the question the analysis answers>`*

**Status**: `<phase: exploratory / production runs / manuscript revision>`. Current state is in the vault state note (`handoff/data-pipeline-state.md`), not here.

## Data sources and key dates

- **`<Data source>`**: `<origin, vintage, window, units, known gaps>`.
- **Key dates**: `<analysis window, interventions, surveys>`.
- Artefact names come from `<paths helper>`, never built by hand.

## Code map

Full map of every script, module and driver: vault note `[[data-pipeline-code-layout]]` (write it once the code settles). Read it before exploring the code, and pass its path to every exploration subagent.

- `analysis/NN_<stem>.R` (or `.py`): runnable steps; a number means it runs, no number means it is sourced.
- `analysis/utils/`: sourced modules. `<key modules, one line each>`
- `analysis/configs/`: one YAML per run; defaults in `<config_defaults.yml>`.
- `tests/`: `<test framework>`.

## Entry-point commands

```bash
<command-1>                          # <what it does>
<command-2> -c <config.yml>          # <what it does>
<test command>                       # tests (fast)
```

## Subagents

| Agent | Run it |
|---|---|
| `plan-code-critic`, `plan-logic-critic`, `plan-validation-critic` (user level) | through `/plan-review`, before presenting a plan on the results path; they propose and never edit |
| `bug-pattern` (user level) | after a fix that affected results (RECORD); before a production batch (PROPOSE) |

## Rules

<!-- Numbered invariants only: one line each, each one a trap someone fell into.
The change behind each rule is a vault `record` tagged `rule`. -->

1. `<invariant>`
2. Refactors are golden-first and must prove identical output.
3. Thresholds and priors are config values, never code constants.

## Context Navigation (Graphify)

Follow [[project-level-graphify-instructions]]:

1. **First** — query `graphify-out/graph.json` or `graphify-out/wiki/index.md` for code structure and connections.
2. **Second** — query the vault for decisions, progress, and project context (`permanent/`, `handoff/`, `references/`).
3. **Third** — read raw code only when editing, or when the first two layers don't have the answer.

The graph covers `<directory 1>` and `<directory 2>`; everything else is excluded via `.graphifyignore`.

## Test suite

`<framework, location, how to run, which tests are slow and skipped by default>`

## Decisions (knowledge vault)

Decision notes: `<[[decision-note]]>`. Results ledger: `permanent/data-pipeline-results-ledger.md`. Change records: `records/*-data-pipeline-*`.

## Session Management (Knowledge Vault)

Vault: `~/vault`; project index [[data-pipeline]]. Start a session with `/pickup` (state note, open plans, other sessions, runs in flight) and end it with `/save` (session log, state note, commit). Both are user-level skills; the rules shared by all projects are in the user-level CLAUDE.md.
