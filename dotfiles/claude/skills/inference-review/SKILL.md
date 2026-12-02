---
name: inference-review
description: "Review model and pipeline code for what would invalidate inference, against a fixed checklist: dates, scaling, parameter indexing, likelihood windows, admin-level filters, effects reaching the model, inits and chains. Read-only reviewers run in parallel; findings are verified, then written to reviews/inference/ in the repo. Run before each production batch. Use when the user types /inference-review or asks what would invalidate inference. Not for style or general bugs: that is /code-review."
---

# /inference-review

Find what would make a fit or its results wrong while the code still runs. Fixed scope,
fixed report location. Reports findings; never fixes them.

## Arguments

| Form | Reviews |
|---|---|
| `/inference-review` | The diff since the last production batch: `git diff <base>...HEAD`, where base is the commit of the newest batch config or run manifest; ask if it cannot be found |
| `/inference-review <ref>` | The diff since `<ref>` |
| `/inference-review full` | The whole path from raw inputs to the likelihood and on to the reported results |
| `... batch=<config>` | Also check that this batch config reaches the code as intended |

For a diff, also read the unchanged code on the same data path that the changed code
feeds or depends on: a bug often sits at the seam.

## The checklist (the whole scope)

1. **Dates.** Week and epiweek conversions, date origins, inclusive or exclusive
   period ends, lags and leads, time zones, reference dates (survey, campaign,
   release); start and end in config versus in the data actually used.
2. **Scaling.** Standardisation reused at prediction with the fit's centre and
   scale, units and denominators, offsets, log versus natural scale, rate versus count,
   per-capita bases.
3. **Parameter indexing.** Index arrays in Stan data, 1- versus 0-based, factor
   level order between R and Stan, group ids, joins or sorts that reorder rows after
   ids are set, draw and chain order in post-processing.
4. **Likelihood windows.** Which observations enter the likelihood and when, relative
   to the events they depend on (exposure before outcome, vaccination after the
   campaign); censoring and truncation; rows dropped or duplicated on the way.
5. **Admin-level filters.** Mixed ADM0, ADM1 and ADM2 rows; parents counted with
   their children; units missing from a fit (anti-join the fit's units against the
   panel); malformed or changed ids.
6. **Effects reaching the model.** Every fixed effect, covariate, random effect and
   prior declared in config reaches the formula, the Stan data, and the simulator or
   kernel that replays the fit; silent fallbacks to defaults; unknown or misspelt keys;
   placeholder values (0, -999, NA read as 0) reaching the model.
7. **Inits and chains.** Identical or warm-started inits across chains, seeds,
   chain subsetting after the fact, convergence gates downgraded to warnings.

Before starting, read the `## Instances` of every note in
`~/vault/patterns/` and add the ones for this project to the
reviewers' briefs as known failure points. Anything outside the checklist (style,
performance, refactoring, naming) is not reported.

## Steps

1. **Scope.** Resolve the diff or the full data path, list the files, and say in one
   line what will be reviewed. Read the project CLAUDE.md and its code-layout note,
   and pass the layout note to the reviewers.
2. **Reviewers.** Start three read-only reviewers in parallel (Agent tool,
   `model: "sonnet"`), one per pair of checklist areas: 1+4, 2+3, 5+6; area 7 goes to
   whichever has the least code. Each gets the scope, its areas, the known failure
   points and the layout note, and returns findings as: area, `file:line`, what is
   wrong, a concrete failure scenario (input, then wrong output), and severity
   (*invalidates* a result, *biases* it, or *risk* not yet realised). Reviewers read,
   grep and run `git`; they never edit, render or fit.
3. **Verify.** Read every cited line yourself. Mark each finding *confirmed*,
   *plausible* (needs data or a fit to settle; say what), or *rejected*. Drop the
   rejected ones and say how many.
4. **Report.** Write `reviews/inference/YYYY-MM-DD-<scope>.md`:
   - header: scope (diff range or `full`), repo commit, batch config if given, date;
   - findings ranked by severity, then area, each with its verdict, `file:line`,
     failure scenario and the check that would settle a *plausible* one;
   - a one-line clean result for each checklist area with no finding.
   Commit nothing in the repo. Show the user the confirmed findings and the report path.
5. **Missing validation tests.** Start the `bug-pattern` agent with job PROPOSE, the
   repo path, and the batch config if one was given. Append its proposals to the
   report as `## Missing validation tests`. The agent updates that project's
   `## Coverage` rows in the vault's `patterns/` notes and commits them there; that
   vault commit is the only commit this skill causes.

## After the report

The user decides what to fix. For each fix that affects results, hand the instance to
the `bug-pattern` agent once the fix lands, and ask it to propose the test that would
have caught it.
