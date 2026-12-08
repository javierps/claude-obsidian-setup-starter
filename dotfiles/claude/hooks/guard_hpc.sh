#!/usr/bin/env bash
# User-level PreToolUse hook (Bash). Asks the user before any cluster
# submission, a copy towards the cluster, or a local Stan fit:
#   1. sbatch, srun, salloc; scp or rsync whose destination is a remote host
#      (host:path), i.e. a copy towards the cluster. Bringing outputs back
#      (remote source, local destination) is not asked here.
#   2. A local Stan fit: Rscript on a *run_stan*.R script, or inline R that
#      calls $sample().
#   3. Running (not reading) a {run,submit}_*.sh script, which may submit
#      jobs; a dry-run flag earns no exception. Exempt:
#      analysis/bash/run_status.sh (read-only job status).
# Adapt rule 3 to your repos' submit scripts: a case on the repo name (the
# main checkout's folder, below) lets one repo exempt its dry-run forms.
# Prints a permissionDecision "ask"; otherwise prints nothing and lets the
# normal permission flow decide.
set -euo pipefail
input=$(cat)
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
[ -z "$cmd" ] && exit 0
cwd=$(jq -r '.cwd // empty' <<<"$input")
[ -n "$cwd" ] && [ -d "$cwd" ] && cd "$cwd"

ask() {
  jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse",
    permissionDecision: "ask", permissionDecisionReason: $r}}'
  exit 0
}

# Main checkout's folder name (a worktree resolves to its main repo); for
# repo-specific cases in rule 3.
common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null || true)
repo=""
[ -n "$common" ] && repo=$(basename "$(dirname "$common")")

# "Runs" a script: in command position, or after bash/sh/source/nohup/exec/time or ".".
run_pos='(^|[;&|(][[:space:]]*|(bash|sh|source|nohup|exec|time|\.)[[:space:]]+)'

# 1. Submissions
if grep -Eq '(^|[^[:alnum:]_.-])(sbatch|srun|salloc)([^[:alnum:]_.-]|$)' <<<"$cmd"; then
  ask "HPC submission or allocation (sbatch, srun, salloc): the user approves every submission."
fi
# scp / rsync towards a remote host: in each simple command (split on ; & | and
# newlines) that runs scp or rsync, the last word is the destination; host:path
# (or user@host:path) is remote. Code reaches the cluster only through git.
while IFS= read -r seg; do
  read -ra w <<<"$seg" || true
  [ "${#w[@]}" -eq 0 ] && continue
  has=0
  for x in "${w[@]}"; do
    case "${x##*/}" in scp|rsync) has=1; break ;; esac
  done
  [ "$has" -eq 1 ] || continue
  dest=${w[${#w[@]}-1]}
  dest=${dest//[\"\']/}
  if [[ "$dest" =~ ^([^/:@[:space:]]+@)?[^/:[:space:]]+: ]]; then
    ask "Copies to a remote host (${dest}) with scp or rsync: code reaches the cluster only through git, and the user approves every copy towards it."
  fi
done < <(tr ';&|\n' '\n\n\n\n' <<<"$cmd")

# 2. Local Stan fits (fits run on the cluster only)
if grep -Eq 'Rscript[^;&|]*run_stan[[:alnum:]_]*\.R' <<<"$cmd" \
   || { grep -Eq 'Rscript|(^|[[:space:]])R[[:space:]]' <<<"$cmd" && grep -Eq '\$sample\(' <<<"$cmd"; }; then
  ask "Launches a local Stan MCMC fit; fits run on the cluster (local fits take hours to days)."
fi

# 3. Submit scripts
case "$repo" in
  *)
    # Drop analysis/bash/run_status.sh paths (read-only), so the rest of the command is still checked.
    cmd3=$(sed -E 's#(^|[[:space:];&|(])([^[:space:];&|]*/)?analysis/bash/run_status\.sh([^[:alnum:]_.-]|$)#\1\3#g' <<<"$cmd")
    if grep -Eq "${run_pos}([^[:space:];&|]*/)?(run|submit)_[[:alnum:]_]+\.sh" <<<"$cmd3"; then
      ask "Runs a run_/submit_ script, which may submit cluster jobs: the user approves every submission."
    fi
    ;;
esac
exit 0
