---
name: save
description: "Save the current session to the knowledge vault: write a session log, refresh the project's state handoff, commit and push the vault. Use when the user types /save or asks to save, log or wrap up the session."
---

# /save

Record this session in the knowledge vault at `~/vault` (the vault). Works from any project and any profile. Write from what is already in context: do not re-read code, logs or notes to prepare the log.

## Arguments

Words after `/save`, in any order. With none, only the default steps run and nothing is asked.

| Argument | Adds |
|---|---|
| `handoff` | Write a plan note `handoff/YYYY-MM-DD-<project-short>-<slug>.md` (`kind: plan`, `status: open`) for the pending work, from `templates/handoff.md`: goal, steps, files, what done looks like |
| `decisions` | Propose a `decision` note for each decision in the log, and a `record` only for a change that introduces a rule the project CLAUDE.md points at; write on the user's yes |
| `fleeting` | Ask for in-flight ideas or TODOs and write them to `fleeting/` |
| `sweep` | Retirement pass over `fleeting/` notes older than 14 days: promote, archive or delete, each on the user's yes |
| `full` | `decisions`, `fleeting` and `sweep` together |
| `no-push` | Commit but do not push |

## Default steps

1. **Project.** Take the project's vault name from the wikilink in the project CLAUDE.md (for example `[[my-project]]`). If there is none, use the repo folder name in kebab-case and say so. In the vault itself the project is `vault` (index note `permanent/vault.md`).

2. **Session log.** Write `logs/YYYY-MM-DD-<project-short>-<slug>.md` (today's date, kebab-case). Frontmatter: `title`, `type: session-log`, `created`, `project: "[[<project>]]"`, `tags` (`session-log`, the project name, two or three topic tags). Body, in this order:
   - `## What was done`: numbered, with commit SHAs, branch names and `file:line` where a change matters.
   - `## Results`: headline numbers produced in the session, each with the script or file it came from. Omit the section if there are none. If `permanent/<project-short>-results-ledger.md` exists, add a row there for each headline result that enters a manuscript, a decision or a supplement table, with this log as its source: logs are disposable, the ledger is not.
   - `## Decisions made`: each with the alternatives considered and whether results had been seen before the choice. Write "None" if none.
   - `## Pending`: what is left, in the order it should be done, and the single next step.
   - `## Notes`: wikilinks to vault notes created or changed.

   Internal links are wikilinks, never markdown links. Label anything not verified in the session as not verified.

3. **State handoff.** Overwrite `handoff/<project>-state.md` with at most ten lines: the current or deployed run, what is in flight, open questions, the next step, and a wikilink to the log just written. Frontmatter: `title`, `type: handoff`, `kind: state`, `project`, `created`, `updated`. Create the note if it does not exist. For each plan note in `handoff/` that this session worked on, set `status` to `in-progress` or `done`, and move a `done` one to `handoff/archive/` with `git mv`.

4. **Commit.** Run `git -C ~/vault status --short`. Stage only the files this save wrote or changed. List any other change in one line each and leave it unstaged. Commit with a one-line message starting with the project name. Push unless `no-push` was given.

5. **Report**, in five lines or fewer: the log path, whether the state handoff was updated, the commit SHA, what was pushed, and any step skipped with the reason.

## Rules

- The code repo is not committed by `/save`. If it has uncommitted changes, say so in the report.
- Never read `~/protected/`. Never delete a vault note.
- Read `workflow/note-type-taxonomy.md` and the matching file in `templates/` before writing a `decision` note or a `record`, and not otherwise.
- If the session's context is large, do not explore: one Write for the log, one Write for the state handoff, then the git commands.
