---
name: number-audit
description: "Audit every number in a manuscript or supplement against its source tables, and check its statements (counts, scope, availability, cross-references, methods versus config). Read-only auditors run in parallel; the report goes to reviews/number-audit/ in the repo. Run before every submission render. Use when the user types /number-audit, or asks to audit, check or verify the numbers or statements of a manuscript, supplement or response letter."
---

# /number-audit

Check that every number in a document comes from the run it claims to report, and that
its statements are true. Reports findings; never edits the document.

## Arguments

| Form | Does |
|---|---|
| `/number-audit` | Audit the manuscript and supplement sources found in the repo |
| `/number-audit <file> [<file> ...]` | Audit only these sources (`.Rmd`, `.qmd`, `.tex`, `.md`, `.docx` via its text) |
| `/number-audit ... run=<id>` | Name the run whose tables are the source of truth |
| `/number-audit ... numbers` or `statements` | Only one of the two checks |

## When

Before every submission render: a build meant for submission, resubmission, a
co-author round or a preprint. If the newest report in `reviews/number-audit/` is
older than the last commit touching the document or its source tables, say so and run
the audit before rendering.

## Steps

1. **Source of truth.** Find the run the document reports: the deploy or manuscript
   config (`manuscript*.yml`, the deploy YAML), the report tables it reads, and their
   paths. If the document and the config disagree on the run, or more than one run is
   cited, stop and ask which run is the source. Record the commit of the repo.

2. **Inventory.** List every number in the sources, with `file:line`: running text,
   tables, captions, figure annotations, abstract, response letter. Mark each as
   *literal* (typed by hand) or *computed* (inline code, table built from data). Write
   the inventory to `reviews/number-audit/YYYY-MM-DD-<doc>-inventory.csv`
   (`id, file, line, snippet, value, kind, section`). Skip reference years, section
   numbers and citation numbers.

3. **Number auditors.** Split the inventory by section into chunks of about 50 and
   start one read-only auditor per chunk, in parallel (Agent tool,
   `model: "sonnet"`, at most five at a time). Each auditor gets its chunk, the
   source paths and the run id, and returns for each number:
   - verdict: `match`, `mismatch`, `rounding` (differs only in rounding),
     `stale` (matches an earlier run), `no-source` (nothing in the tables backs it);
   - the source: table path with row and column, or the command that reproduces it;
   - the expected value when it is not `match`.
   Computed numbers are checked by tracing the expression to its input, not by
   re-rendering. Auditors read; they never edit, render, or run a fit.

4. **Statement auditor.** One more read-only auditor, in parallel with the others,
   checks the statements:
   - counts and scope ("over 1,400 locations", "all countries", "every fit")
     against the data and config;
   - methods text against the deploy config: priors, likelihood, sampler settings
     (chains, iterations, warmup), convergence thresholds, exclusions;
   - totals against the sum of their parts, percentages against their counts,
     text against tables against figures;
   - cross-references: every Table, Fig. and Data S-number cited exists, and its
     content matches the citing sentence;
   - data and code availability statements against what is actually released
     (release manifest, licences, files that cannot be shared).

5. **Verify.** Re-check every `mismatch`, `stale`, `no-source` and failed statement
   yourself at the cited lines before it goes in the report. Drop what does not hold
   and say how many were dropped.

6. **Report.** Write `reviews/number-audit/YYYY-MM-DD-<doc>.md`:
   - header: document, run id, repo commit, date, numbers checked, auditors used;
   - **Mismatches and stale numbers**: `file:line`, as written, expected, source;
   - **Statements that do not hold**: `file:line`, the statement, what the source says;
   - **No source found**: numbers nobody could trace;
   - **Rounding**: one line each, only where the convention is inconsistent;
   - a count of verified numbers.
   Show the user the first two sections and the report path.

## After the report

Propose a fix for each finding; apply only the ones the user accepts, one commit per
accepted edit. Do not render until the user says so. A mismatch that came from a
pipeline bug rather than a typo is a fix that affected results: hand it to the
`bug-pattern` agent to record once it is fixed.
