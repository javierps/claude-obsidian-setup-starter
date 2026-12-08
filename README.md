# Claude Code Vault — Template Setup

A template Obsidian vault and a user-level Claude Code layer that give [Claude Code](https://claude.com/claude-code) durable, structured memory across sessions and projects.

The vault holds knowledge (decisions, results, plans, recurring bugs, literature) as typed notes; CLAUDE.md files hold instructions; two skills, `/pickup` and `/save`, open and close every session against the vault. How it all fits together is in the workflow wiki: start at [`workflow/workflow-wiki.md`](workflow/workflow-wiki.md).

Derived from [lucasrosati/claude-code-memory-setup](https://github.com/lucasrosati/claude-code-memory-setup).

---

## What you get

| Layer | Where | What it does |
|---|---|---|
| Obsidian vault | this repo | Notes only, with mandatory frontmatter, wikilinks and one home folder per note type |
| Note types and templates | `workflow/note-type-taxonomy.md`, `templates/` | Eleven types, among them `handoff` (state and plans between sessions), `record` (a change that introduces a rule), `bug-pattern` (a recurring class of bug) and a disposable `session-log` |
| Vault lint | `scripts/lint_vault.py`, `scripts/hooks/post-commit` | Checks frontmatter, types, fields, broken wikilinks, `file:line` citations, statuses and folders; the hook reports on each commit and never blocks |
| Session skills | `dotfiles/claude/skills/save`, `pickup` | `/pickup` briefs you on a project's state and open plans; `/save` writes the session log and state note and commits the vault |
| Review skills and agents | `dotfiles/claude/skills/`, `agents/` | `/plan-review` (three critics review a plan before approval), `/inference-review`, `/number-audit`, and a `bug-pattern` agent that keeps the catalogue in `patterns/` |
| User-level CLAUDE.md and settings | `dotfiles/claude/CLAUDE.md`, `settings.json` | Example rules for every project: numbers with sources, ask before cluster runs and protected reads, git and worktree discipline |
| Guard layer | `dotfiles/claude/hooks/`, `agents/data-guardian.md`, `agents/hpc-planner.md` | PreToolUse hooks and the Bash sandbox gate the protected folder (only `data-guardian` reads it, with your approval) and cluster commands (`hpc-planner` prepares the plan, never submits) |
| Style rules | `dotfiles/claude/rules/` | R and bash style guides, loaded when a matching file is touched |
| Workflow wiki | `workflow/workflow-wiki.md` and six `workflow/wiki-*.md` pages | Overview of the session cycle, where knowledge goes, the instruction layers, agents and skills, guardrails, upkeep |
| Graphify notes | `workflow/graphify-*.md`, `workflow/graphify-patches/` | Optional: the 3-layer query rule, community labelling that survives re-clustering, and R + Stan extractor patches for [graphify](https://pypi.org/project/graphifyy/) |

---

## Prerequisites

- [Claude Code](https://claude.com/claude-code), installed and authenticated.
- [Obsidian](https://obsidian.md) (free).
- Python ≥ 3.10 with PyYAML (`pip install pyyaml`) for the lint script.
- Git.
- Optional: [`graphifyy`](https://pypi.org/project/graphifyy/) (`pipx install graphifyy`) for code graphs.

---

## Quick start

```bash
# 1. Clone the template as your vault
git clone https://github.com/<you>/<your-vault>.git ~/vault
cd ~/vault

# 2. Install the lint hook and check the vault
ln -sf ../../scripts/hooks/post-commit .git/hooks/post-commit
python3 scripts/lint_vault.py --summary

# 3. Install the user-level layer (skills, agents, hooks, rules, CLAUDE.md, settings.json)
#    Read dotfiles/claude/README.md first: it backs up what is already in ~/.claude
mkdir -p ~/dotfiles && cp -r ~/vault/dotfiles/claude ~/dotfiles/claude
for f in CLAUDE.md settings.json skills agents hooks rules; do
  [ -e ~/.claude/$f ] && mv ~/.claude/$f ~/.claude/$f.bak
  ln -s ~/dotfiles/claude/$f ~/.claude/$f
done

# 4. Open ~/vault in Obsidian (File → Open vault as folder)
```

Then, for each code project:

1. Copy `templates/claude-md.md` to `<repo>/CLAUDE.md` and fill it in (`data-pipeline/CLAUDE.md` is a worked example). Give it a wikilink to the project's index note, `[[<project>]]`: `/save` and `/pickup` take the project name from it.
2. Create `permanent/<project>.md` from `templates/project-index.md` (example: `permanent/data-pipeline.md`).
3. Open Claude Code in the repo and run `/pickup`. At the end of the session, `/save`.

The skills assume the vault is at `~/vault`; if yours is elsewhere, change the path in `dotfiles/claude/` before installing. Remove the dummy `data-pipeline/` folder and `permanent/data-pipeline.md` once you have a real project.

Full fresh-clone steps (plugins, graph colours, link updating): [`workflow/vault-setup-from-clone.md`](workflow/vault-setup-from-clone.md).

---

## Vault structure

```
vault/
├── CLAUDE.md          vault-level instructions (loaded in sessions run inside the vault)
├── README.md
├── permanent/         project indexes, concepts, technical and decision notes, results ledgers
├── references/        literature notes, one per paper
├── handoff/           state notes and plans one session writes for another
│   └── archive/       finished or dropped plans
├── records/           dated records of changes that introduce a rule
├── patterns/          recurring bug patterns
├── logs/              session logs (disposable)
├── fleeting/          quick notes, retired within ~14 days
│   └── archive/
├── templates/         one template per note type, plus the project CLAUDE.md template
├── workflow/          vault conventions and the workflow wiki
├── scripts/           lint_vault.py and the post-commit hook
├── dotfiles/claude/   example user-level layer (install to ~/dotfiles/claude)
└── data-pipeline/     dummy project's CLAUDE.md (in real use it lives in the code repo)
```

---

## Read next

| Page | Answers |
|---|---|
| [`workflow-wiki`](workflow/workflow-wiki.md) | The method in one paragraph, and the map of the pages below |
| [`wiki-session-cycle`](workflow/wiki-session-cycle.md) | How a session starts, runs and ends; what `/pickup` and `/save` do |
| [`wiki-note-lifecycle`](workflow/wiki-note-lifecycle.md) | Where a piece of knowledge goes and how long each note type lives |
| [`wiki-instruction-layers`](workflow/wiki-instruction-layers.md) | User-level CLAUDE.md, project CLAUDE.md, vault, auto-memory |
| [`wiki-agents-and-skills`](workflow/wiki-agents-and-skills.md) | Each shipped skill and agent: purpose, trigger, what it may write |
| [`wiki-guardrails`](workflow/wiki-guardrails.md) | Protected data, cluster submission, git rules, and their known gaps |
| [`wiki-vault-upkeep`](workflow/wiki-vault-upkeep.md) | Lint, the post-commit hook, the fleeting sweep, plan archiving |
| [`note-type-taxonomy`](workflow/note-type-taxonomy.md) | The authoritative note conventions |

---

## Changes from earlier versions of this template

- **Removed:** the automatic chat-import pipeline (Stop hook, `claude_to_obsidian.py`, `chats/`) and the Obsidian mirror of graphify graphs (`graphify/`, `post-commit-graphify`). Both produced thousands of generated notes that were rarely read. Graphify output now stays in each code repo's `graphify-out/`.
- **Replaced:** the `/save` and `/resume` prompts in the vault CLAUDE.md are now user-level skills, `/save` and `/pickup` (`/resume` is a built-in Claude Code command).
- **Added:** the `handoff`, `record`, `bug-pattern` and `session-log` note types, the lint script and hook, the review skills and agents, the workflow wiki, and the guard layer (PreToolUse hooks, Bash sandbox, `data-guardian` and `hpc-planner` agents) with the R and bash style rules.

---

## Credits

Based on [lucasrosati/claude-code-memory-setup](https://github.com/lucasrosati/claude-code-memory-setup). Additions: note-type taxonomy and templates, session skills and handoff notes, vault lint, plan and inference review skills, R/Stan graphify patches and durable community labels, and the split between CLAUDE.md and vault notes.

[graphifyy](https://pypi.org/project/graphifyy/) by [@safishamsi](https://github.com/sponsors/safishamsi).
