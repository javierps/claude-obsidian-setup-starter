# User-level Claude Code layer (example)

The skills, agents and rules that make the vault work across projects. Claude Code reads them from its config directory (`~/.claude/` by default); keeping the canonical copy in `~/dotfiles/claude/` and symlinking it in lets several profiles share one copy.

```
dotfiles/claude/
├── CLAUDE.md              user-level rules, loaded in every session
├── settings.json          permissions: ask before reading the protected folder, let sessions write to the vault
├── skills/
│   ├── save/              /save: session log, state handoff, vault commit
│   ├── pickup/            /pickup: brief on a project's state and open plans
│   ├── plan-review/       /plan-review: three critics review a plan before approval
│   ├── inference-review/  /inference-review: what would invalidate inference, before a production batch
│   └── number-audit/      /number-audit: every manuscript number against its source table
└── agents/
    ├── plan-code-critic.md
    ├── plan-logic-critic.md
    ├── plan-validation-critic.md
    └── bug-pattern.md     records recurring bugs in the vault's patterns/
```

## Install

```bash
mkdir -p ~/dotfiles
cp -r ~/vault/dotfiles/claude ~/dotfiles/claude
for f in CLAUDE.md settings.json skills agents; do
  [ -e ~/.claude/$f ] && mv ~/.claude/$f ~/.claude/$f.bak
  ln -s ~/dotfiles/claude/$f ~/.claude/$f
done
```

The move to `.bak` keeps anything already there. If you run more than one profile (`CLAUDE_CONFIG_DIR`), repeat the loop for each profile directory: one edit in `~/dotfiles/claude/` then reaches all of them. Auto-memory and history stay per profile.

## Adapt before use

- The skills and agents assume the vault is at `~/vault`. If yours is elsewhere, replace that path in `skills/` and `agents/`.
- `~/protected/` stands for the folder holding raw sensitive data. Rename it in `CLAUDE.md`, `settings.json` and the skills, or remove the rule.
- The review skills and critics were written for R and Stan analysis pipelines (configs, likelihood windows, MCMC chains). They read the project CLAUDE.md and an optional vault note `permanent/<project>-code-layout.md`; edit their checklists for your stack.
- `CLAUDE.md` is one person's working style. Keep the rules you want and delete the rest.

## Not included

- **Guard hooks.** The source setup gates reads of the protected folder and cluster submissions with PreToolUse hooks. They have known gaps and are being reworked, so they are not published yet; the `settings.json` ask rule is the only gate here, and it covers the Read tool only.
- **Data and cluster agents.** An agent that is the only reader of the protected folder and one that prepares cluster submission plans are tied to one setup and are left out.
- **Style rules and formatter hook.** Language style guides loaded by path (`rules/`) are personal and are left out.
