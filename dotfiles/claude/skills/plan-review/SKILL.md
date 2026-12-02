---
name: plan-review
description: "Review an implementation plan before the user approves it: three read-only critics run in parallel (plan-code-critic for code, plan-logic-critic for the scientific logic of the pipeline, plan-validation-critic for scientific validation and tests); their findings are verified, the plan is revised for confirmed ones, and a ## Review section is appended to the plan. Use when the user types /plan-review, asks to review or critique a plan, or when CLAUDE.md requires it for a plan on the results path. Not for a finished diff: that is /code-review, /inference-review or contract-reviewer."
---

# /plan-review

Check a plan before the user approves it: does it change code the right way, keep the
scientific logic of the analysis, and show that the science is right? The critics
propose; you verify and revise. The only thing written is the plan itself.

## Arguments

| Form | Reviews |
|---|---|
| `/plan-review` | The current plan-mode file (the plan file of this session); if there is none, ask |
| `/plan-review <path>` | That plan file, for example a vault `handoff/` plan note |

## Steps

1. **Plan.** Resolve the plan path and read the plan. Say in one line which case of the
   CLAUDE.md trigger applies, or that the user asked for the review.
2. **Brief.** Resolve the checkout the plan applies to (the repo it names, else the
   current one): absolute path, `git rev-parse --short HEAD`, `git branch --show-current`,
   and `git status --short` (count and first ten lines). Collect the user's decisions for
   this plan verbatim: answers from the question dialog and the user's own words in chat
   that the plan rests on, each quoted with where it came from. Never pass the
   conversation itself.
3. **Critics.** Start `plan-code-critic`, `plan-logic-critic` and
   `plan-validation-critic` in parallel (Agent tool, one message), each with the same
   brief: the plan path, the repo state from step 2, the quoted decisions, the critics'
   common block (below) verbatim, and the instruction to follow its own definition. Do
   not add your view of the plan.
4. **Verify.** Read every cited `file:line` yourself. Mark each finding *confirmed*,
   *plausible* (say what would settle it: data, a fit, git history) or *rejected* (say
   why). Merge duplicates across critics into one finding that names every critic that
   raised it. Check claims about commits that the critics could not check (`git log`,
   `git show`).
5. **Revise.** Edit the plan for each confirmed finding. A finding that would change a
   decision the user made is not applied: put it to the user through the question dialog
   (batched, with options), and apply the answer.
6. **Record.** Append `## Review` to the plan, with the date and the HEAD reviewed:
   - each finding: the critic(s), severity, checklist item, verdict, and what changed in
     the plan (or the user's answer, or why nothing changed);
   - the number of rejected findings;
   - each critic's "Checked, clean" and "Could not check", one line per critic.
   Write nothing anywhere else: no review file, no note, no commit.
7. **Show.** Tell the user the confirmed findings, the plan changes and any open
   *plausible* finding, then present the plan for approval as usual.

## Critics' common block

Pass this text verbatim in every critic's brief. It holds what the three critics share;
each critic's definition keeps its own checklist and the report wording that differs.

```markdown
## Hard limits

- Read-only: Read, Grep, Glob. You cannot run git or any command; the brief gives the
  checkout path, HEAD, branch and dirty state. Claims about commits go under "Could not
  check".
- Never read `~/protected/`, nor data folders the project CLAUDE.md bans.
- You propose. You never write code, tests or plan text.
- Every `file:line` you cite, you have read at that line.
- The brief carries the plan path, the repo state and the user's decisions for this plan,
  quoted. The plan's own reasons are claims to check, not facts.
- Decisions the brief lists as already made are not re-argued. Exception: a decision on
  chain selection, a convergence gate, inits, a definition that drives results, skipped
  validation or model selection always gets a *risk* note naming the alternatives.
- A plan value that differs from a quoted user decision is a finding.

## Report

Findings ranked most severe first, at most 7, no quota; "No findings" is a valid result.
Each finding:

- plan quote;
- `file:line` read;
- what is wrong, and the consequence, worded as your definition's `## Report` says;
- one fix, with any detail your definition's `## Report` adds;
- severity and checklist item;
- label: `verified` (the consequence follows from code read) or `hypothesis` (needs data,
  a fit or git history; say which).

Then **Checked, clean** (checklist items with no finding, one line each), any section
your definition's `## Report` adds, and **Could not check**. Under 600 words.

End with: "Nothing was edited."
```

## Rules

- Critics are read-only and never see the conversation; the brief is all they get.
- A critic finding is a claim until you have read its line.
- No cap is lifted: at most 7 findings per critic, and "no findings" is a valid result.
- Never read `~/protected/`.
