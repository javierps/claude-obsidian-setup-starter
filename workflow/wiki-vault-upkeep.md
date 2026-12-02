---
title: "Wiki: vault upkeep"
tags: [workflow, wiki, vault, lint]
created: "2026-12-02"
updated: "2026-12-02"
status: active
type: workflow
scope: vault
---

# Wiki: vault upkeep

What keeps the vault consistent without manual review: the lint script, the post-commit hook, the fleeting sweep, plan archiving, and graphify labels in the code repos. Part of [[workflow-wiki]]; the conventions checked are those of [[note-type-taxonomy]].

## Lint: `scripts/lint_vault.py`

Checks every note (skipping `templates/`, `fleeting/archive/`, `dotfiles/`, every `CLAUDE.md` and `README.md`) against these rules:

| Rule | Level | Checks |
|---|---|---|
| `yaml` | error | frontmatter present and valid YAML |
| `type` | error | `type` present and known |
| `fields` | warning | fields mandatory for the type |
| `links-min` | warning | wikilink minimum for the type |
| `link-broken` | warning | wikilink target exists in the vault |
| `file-line` | warning | `technical` and `decision` notes cite a `file:line` |
| `status` | warning | `status` inside the type's vocabulary |
| `folder` | warning | note in its type's home folder |

Levels are as the script's own report prints them. Usage: `python3 scripts/lint_vault.py` (full), `--summary` (counts), `--changed` (files of the last commit), `--rule <name>`, or a list of paths. It never blocks: exit 1 only on an error-level finding. It needs PyYAML (`pip install pyyaml`) and exits silently without it.

## Post-commit hook: `scripts/hooks/post-commit`

Runs the lint with `--changed` on every vault commit and prints findings to stderr; silent when there are none, skipped during a rebase, always exits 0. Install once per clone: `ln -sf ../../scripts/hooks/post-commit .git/hooks/post-commit` (setting up a fresh clone: [[vault-setup-from-clone]]).

## Housekeeping cycle

- **Fleeting sweep:** `/save sweep` offers each fleeting note older than 14 days for promotion, archive (`fleeting/archive/`) or deletion, each on the user's yes.
- **Plans:** `/save` moves a plan it finished to `handoff/archive/`; a plan that will not be carried out gets `status: dropped` and is archived too.
- **Report:** `/pickup` run in the vault lists fleeting notes older than 14 days and prints the lint summary, instead of a project brief ([[wiki-session-cycle]]).
- **State:** work on the vault itself gets its own state note, `handoff/vault-state.md`, written by `/save` like any project's.

## Graphify labels in the code repos

Graphify output lives in each code repo's `graphify-out/`, rebuilt by `graphify update` or a post-commit hook in that repo; the vault keeps no mirror. After a `/graphify` run or `graphify update` that changes the community structure, each community gets a two-to-five-word name in `graphify-out/.graphify_labels.json`, per [[graphify-community-labeling]]. Parser fixes are in [[graphify-parser-patches]].
