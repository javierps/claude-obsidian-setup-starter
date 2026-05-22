---
title: Vault setup from a fresh clone
tags: [workflow, setup, obsidian]
created: 2026-05-22
updated: 2026-05-22
status: active
type: workflow
scope: vault
---

# Vault setup from a fresh clone

`.obsidian/workspace*.json` and `graphify/*/` are gitignored. After cloning
this vault on a new machine, Obsidian will open with the tracked
configuration but the workspace layout and graph mirror will be empty.
Follow these steps to restore a working setup.

## 1. Clone (with submodules if you use them)

```bash
git clone --recurse-submodules <your-fork-url> ~/vault
cd ~/vault
```

If you already cloned without `--recurse-submodules`:

```bash
git submodule update --init --recursive
```

## 2. Open in Obsidian

Open the `vault/` folder as a vault (**File → Open vault as folder**).
Obsidian will read whatever `.obsidian/` config is tracked in this repo
(community-plugin list, file types, etc.) and create a fresh
`workspace.json` for your local pane layout.

## 3. Install community plugins

Go to **Settings → Community plugins → Browse** and install:

| Plugin | Purpose |
|--------|---------|
| Dataview | Query frontmatter across notes |
| Templater | Note templates in `templates/` |
| Calendar | Journal/date navigation |
| Folders to Graph | Include folder nodes in graph view |
| BRAT | Install beta plugins by repo URL |
| 3D Graph | 3D graph view |

Enable each plugin after installing.

## 4. Configure graph view

In **Graph view → Filters → Colors**, set up these display groups:

| Query | Color |
|-------|-------|
| `tag:graphify/code` | muted blue |
| `path:graphify` | muted blue |
| `path:permanent` | green |
| `path:fleeting` | yellow |
| `path:logs` | gray |
| `path:references` | orange |

Hide chats and graphify nodes from the default view with
`-path:chats -path:graphify`.

## 5. Enable `alwaysUpdateLinks`

**Settings → Files & Links → Automatically update internal links** → On.

(This is needed so that `git mv` operations on notes — frequent during
fleeting-note promotion — keep wikilinks intact.)

## 6. Rebuild the graphify mirror

`graphify/*/` is gitignored — the per-node `.md` files and
`_COMMUNITY_*.md` notes are auto-generated on every commit and were
creating large noisy diffs with no recovery value (they are always
rebuildable from the graph and labels JSON). The mirror directories will
be **absent after a fresh clone** and must be rebuilt manually.

```bash
# From inside your project working tree:
cd <your-project>
graphify cluster-only <scoped dirs>     # e.g. analysis/ tests/ notebooks/
```

This re-runs extraction, clustering, and `to_obsidian()` using the labels
stored in `graphify-out/.graphify_labels.json`. If that file is also
absent (it can be gitignored in the project), run a full relabel pass
first per [[graphify-community-labeling]].

Alternatively, make any trivial commit in the project — the post-commit
hook will rebuild the graph and regenerate the mirror automatically.

## Related

- [[graphify-community-labeling]] — how community labels are assigned and maintained
- [[note-type-taxonomy]] — vault conventions (frontmatter, folders, wikilinks)
