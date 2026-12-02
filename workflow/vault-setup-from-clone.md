---
title: Vault setup from a fresh clone
tags: [workflow, setup, obsidian]
created: 2026-05-22
updated: 2026-12-02
status: active
type: workflow
scope: vault
---

# Vault setup from a fresh clone

`.obsidian/workspace*.json` is gitignored. After cloning this vault on a new machine, Obsidian opens with the tracked configuration and a fresh pane layout. Follow these steps to restore a working setup. The vault is notes only: code repos are cloned separately, outside it.

## 1. Clone

```bash
git clone <your-fork-url> ~/vault
cd ~/vault
```

## 2. Install the lint hook

```bash
ln -sf ../../scripts/hooks/post-commit .git/hooks/post-commit
pip install pyyaml          # the lint script needs it; without it the hook stays silent
python3 scripts/lint_vault.py --summary
```

The hook lints the notes each commit touches and only reports ([[wiki-vault-upkeep]]).

## 3. Install the user-level layer

The `/save` and `/pickup` skills, the review skills and agents, and the user-level `CLAUDE.md` live in `~/dotfiles/claude/` and are symlinked into each Claude profile. Steps: `dotfiles/claude/README.md`. Skip this on a machine where `~/dotfiles/claude/` is already set up.

## 4. Open in Obsidian

Open the `vault/` folder as a vault (**File → Open vault as folder**).

## 5. Install community plugins

Go to **Settings → Community plugins → Browse** and install:

| Plugin | Purpose |
|--------|---------|
| Dataview | Query frontmatter across notes (open plans, records of a project) |
| Templater | Note templates in `templates/` |
| Calendar | Journal/date navigation |

Enable each plugin after installing.

## 6. Configure graph view

In **Graph view → Filters → Colors**, set up these display groups:

| Query | Color |
|-------|-------|
| `path:permanent` | green |
| `path:handoff` | purple |
| `path:fleeting` | yellow |
| `path:logs` | gray |
| `path:references` | orange |
| `path:patterns` | red |

## 7. Enable `alwaysUpdateLinks`

**Settings → Files & Links → Automatically update internal links** → On.

(This is needed so that `git mv` operations on notes — frequent during fleeting-note promotion and plan archiving — keep wikilinks intact.)

## Related

- [[note-type-taxonomy]] — vault conventions (frontmatter, folders, wikilinks)
- [[workflow-wiki]] — how the vault and Claude Code work together
