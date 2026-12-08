# Vault — Instructions for Claude Code

## What is this vault
Centralized knowledge base for all projects.
Persistent memory across sessions.

## Project stacks
- Project data-pipeline: `<your stack>` (dummy example; replace with your projects)

## Protected data
- Raw sensitive inputs live in one protected folder (`~/protected/` in the example user-level config). Every read there is refused outside the `data-guardian` agent, whose reads ask the user first (the `settings.json` ask rule and the `guard_protected.sh` hook); only that agent reads the folder, and it returns structure and summaries, never raw records. Never copy, link or route around the gate.

**This vault is notes-only.** The project code repos live *outside* the vault (for example `~/projects/<name>`). The vault keeps only knowledge notes; each code repo has its own `CLAUDE.md` (example: `data-pipeline/CLAUDE.md`).

## Workflow Rules and Description

Folder workflow/ contains instructions related to workflow across projects.

**Overview:** [[workflow-wiki]] is the entry point to how the Claude and vault workflow works (session cycle, where knowledge goes, instruction layers, agents and skills, guardrails, upkeep). It summarises and links; the rules stay in the notes it points to.

**Full taxonomy and conventions:** [[workflow/note-type-taxonomy]] — authoritative source for note types, mandatory fields, status values, tagging, and linking standards. Read it before creating any note.

Graphify output stays in each code repo's `graphify-out/`; the vault keeps no mirror of it. Labelling rules are in [[graphify-community-labeling]] and [[graphify-parser-patches]].

The vault is linted by `scripts/lint_vault.py` (frontmatter, `type`, broken wikilinks, `file:line` in technical and decision notes). A post-commit hook runs it on the files each commit touches and only reports; install it with `ln -sf ../../scripts/hooks/post-commit .git/hooks/post-commit`.

### Note creation (summary)
- Use wikilinks: [[note-name]] (not markdown links)
- Mandatory YAML frontmatter on every note — use a template from `templates/`
- Filenames in kebab-case: `auth-flow.md`, not `Auth Flow.md`
- 1 concept per permanent note (atomicity)
- Minimum 2 wikilinks per note (dense linking)
- `technical` and `decision` notes must include at least one `file:line` citation

### Note types and home folders
| type | folder | purpose |
|------|--------|---------|
| `project-index` | `permanent/` | Entry point for one project |
| `concept` | `permanent/` | Project-agnostic domain knowledge |
| `technical` | `permanent/` | Architecture, fragilities, design decisions |
| `decision` | `permanent/` | Architectural/methodological choices |
| `literature` | `references/` | One note per paper |
| `workflow` | `workflow/` | Vault conventions and meta-decisions |
| `fleeting` | `fleeting/` | Low-friction dump for TODOs, ideas, open questions — minimal frontmatter, retired within ~14 days |
| `record` | `records/` | Dated, immutable record of one change that introduces a rule the project CLAUDE.md points at (ADR-style); not for changes without a rule; not read by `/pickup` |
| `bug-pattern` | `patterns/` | One recurring class of bug: how it shows, instances, guard, coverage; written by the `bug-pattern` agent |
| `handoff` | `handoff/` | A note one session writes for another: the project's current state (`kind: state`, overwritten by `/save`) or the plan for one piece of work (`kind: plan`) |
| `session-log` | `logs/` | Session records, disposable; headline results go to the project's results ledger (`permanent/<project>-results-ledger.md`) |

### Never do
- Don't delete notes without asking
- Don't use markdown links for internal notes (use wikilinks)
- Don't create notes without frontmatter
- Don't change folder structure without documenting it

## Session Commands

Saving and picking a project up again are user-level skills in `~/dotfiles/claude/skills/` (example in `dotfiles/claude/`), shared by every project and profile.

- **`/save`** runs the `save` skill: a session log in `logs/`, the project's state note in `handoff/`, then commit and push. Its arguments add steps: `decisions` (propose `decision` notes or `record`s), `fleeting` (dump in-flight ideas), `sweep` (retire fleeting notes older than 14 days: promote, archive or delete), `handoff` (write a plan note for pending work), `full` (`decisions`, `fleeting` and `sweep` together), `no-push` (commit without pushing).
- **`/pickup`** runs the `pickup` skill (named so because `/resume` is a built-in Claude Code command). It reads the project's state note and open plan notes in `handoff/`, reports the repo and other sessions, and proposes a next step. Run in this vault, it reports housekeeping instead: `fleeting/` notes older than 14 days, and the findings of `scripts/lint_vault.py --summary`.
