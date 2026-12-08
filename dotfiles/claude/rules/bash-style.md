---
paths:
  - "**/*.sh"
  - "**/*.sbatch"
---

# Bash and Slurm style (all projects)

Applies to new code and to the lines you change. Do not restyle code you were not asked to change. No formatter runs on these files.

- Start with `#!/bin/bash`, then the header `# <path>.sh — <what it does>`, a bare `#` line and a `Usage:` block.
- Put `set -euo pipefail` in every runnable script. Sourced libraries are exempt.
- Test with `[[ ]]`, not `[ ]`.
- Define functions as `name() {` and declare their variables with `local`.
- Parse flags with `case`.
- Indent with 2 spaces.
- Comment prose follows the R rule: why rather than what, no dates or history, no commented-out code, stable references (never `file:123`), capitalised sentences, lines up to 80 characters, and `TODO(name):` as the only task marker.
