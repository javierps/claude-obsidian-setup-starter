# User-level Claude Code layer (example)

The skills, agents and rules that make the vault work across projects. Claude Code reads them from its config directory (`~/.claude/` by default); keeping the canonical copy in `~/dotfiles/claude/` and symlinking it in lets several profiles share one copy.

```
dotfiles/claude/
├── CLAUDE.md              user-level rules, loaded in every session
├── settings.json          permissions, sandbox and hooks: gate the protected folder and cluster commands, let sessions write to the vault
├── hooks/
│   ├── guard_protected.sh  refuses reads of the protected folder outside data-guardian; asks inside it
│   └── guard_hpc.sh        asks before sbatch/srun/salloc, copies towards a remote host, local Stan fits, submit scripts
├── rules/
│   ├── r-style.md         R style, loaded when an .R/.Rmd/.qmd file is touched
│   └── bash-style.md      bash and Slurm style, loaded when a .sh/.sbatch file is touched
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
    ├── bug-pattern.md     records recurring bugs in the vault's patterns/
    ├── data-guardian.md   the only reader of the protected folder; returns structure and summaries
    └── hpc-planner.md     prepares a cluster submission plan from dry runs; never submits
```

## Install

```bash
mkdir -p ~/dotfiles
cp -r ~/vault/dotfiles/claude ~/dotfiles/claude
for f in CLAUDE.md settings.json skills agents hooks rules; do
  [ -e ~/.claude/$f ] && mv ~/.claude/$f ~/.claude/$f.bak
  ln -s ~/dotfiles/claude/$f ~/.claude/$f
done
```

The move to `.bak` keeps anything already there. If you run more than one profile (`CLAUDE_CONFIG_DIR`), repeat the loop for each profile directory: one edit in `~/dotfiles/claude/` then reaches all of them. Auto-memory and history stay per profile.

## Adapt before use

- The skills and agents assume the vault is at `~/vault`. If yours is elsewhere, replace that path in `skills/` and `agents/`.
- `~/protected/` stands for the folder holding raw sensitive data. To rename it, change `PROTECTED` at the top of `hooks/guard_protected.sh` and the name in `CLAUDE.md`, `settings.json` (ask rule and sandbox `denyRead`) and `agents/data-guardian.md`. To drop the gate, remove those entries and the hook.
- The hooks need `jq` and GNU `realpath`. `guard_protected.sh` relies on the Bash sandbox to mask the folder in every Bash call; it refuses only the commands that name the folder, to say why. Keep `sandbox.enabled` on, or Bash reads it does not match (quoted paths, scripts that open the folder) go through.
- `guard_hpc.sh` asks on `run_*.sh` and `submit_*.sh` scripts, with no exception for dry-run flags. Add a case on the repo name for a repo whose dry-run form you trust. `hpc-planner` reads an optional per-repo checklist, `.claude/hpc-checks.md` (cluster login, checkout path, dry-run forms).
- Add your cluster login hosts to `sandbox.network.allowedDomains` if sessions should reach them over ssh from the sandbox.
- The review skills and critics were written for R and Stan analysis pipelines (configs, likelihood windows, MCMC chains). They read the project CLAUDE.md and an optional vault note `permanent/<project>-code-layout.md`; edit their checklists for your stack.
- `CLAUDE.md` is one person's working style. Keep the rules you want and delete the rest.

## Not included

- **Formatter hook.** The source setup runs a formatter (air) on every `.R` file Claude edits, through a PostToolUse hook; it is left out. `rules/r-style.md` says to run air by hand where a repo has an `air.toml`.
- **A cluster helper script.** The source setup's `hpc-planner` uses a read-only ssh wrapper for cluster checks; here it uses raw `ssh`, which the ask rule prompts for.
