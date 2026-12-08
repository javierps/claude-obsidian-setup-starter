#!/usr/bin/env bash
# User-level PreToolUse hook (Bash, Read, Grep, Glob). Gates every tool call
# that reads, lists or copies the protected folder ~/protected/, directly or
# through a symlink:
#   - Read, Grep and Glob ask the user inside the data-guardian agent and are
#     refused everywhere else (the hook input's agent_type field says which
#     agent made the call). A Grep or Glob rooted at ~ or above is refused too,
#     because it would walk into the folder.
#   - Bash is refused when the command names the folder outside quotes, or
#     names a path that resolves into it (through a symlink or a cd in the
#     command). Heredoc bodies and quoted strings are not checked: they are
#     text more often than reads. The Bash sandbox (settings.json,
#     sandbox.filesystem.denyRead) masks the folder in every Bash call, quoted
#     paths and scripts that open it included; the refusal says why, so an
#     empty listing is not mistaken for no data.
# Pairs with the permissions.ask rule "Read(~/protected/**)" and the sandbox
# denyRead entry in settings.json, and with agents/data-guardian.md.
# To use another folder name, change PROTECTED below and the same name in
# settings.json, CLAUDE.md and agents/data-guardian.md.
# Prints a permissionDecision "ask" (data-guardian) or "deny"; otherwise
# prints nothing and lets the normal permission flow decide.
PROTECTED=protected   # folder name under $HOME
set -euo pipefail
input=$(cat)
tool=$(jq -r '.tool_name // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
agent=$(jq -r '.agent_type // empty' <<<"$input")
[ -n "$cwd" ] && [ -d "$cwd" ] && cd "$cwd"
PROTECTED_REAL=$(realpath -m "$HOME/$PROTECTED")

decide() {  # $1 ask|deny, $2 reason
  jq -n --arg d "$1" --arg r "$2" '{hookSpecificOutput: {hookEventName: "PreToolUse",
    permissionDecision: $d, permissionDecisionReason: $r}}'
  exit 0
}
ask() { decide ask "$1"; }
BASH_DENY="Bash cannot read the protected folder ~/$PROTECTED/: the sandbox masks it with an empty folder in every Bash call. Do not retry another way; ask the user, or have the data-guardian agent read named files with the Read tool."
deny() { decide deny "$1 $BASH_DENY"; }
READ_DENY="Only the data-guardian agent reads ~/$PROTECTED/: send it a brief that names the files."
# gate <ask reason> <deny reason>: ask inside the data-guardian agent, deny
# anywhere else (agent_type absent counts as not data-guardian).
gate() {
  [ "$agent" = data-guardian ] && ask "$1"
  decide deny "$2"
}

# True when path $1 (after ~ expansion and symlink resolution) lies in ~/protected/.
resolves_to_protected() {
  local p=$1 r
  p=${p/#\~/$HOME}; p=${p/#\$HOME/$HOME}; p=${p/#\$\{HOME\}/$HOME}
  r=$(realpath -m -- "$p" 2>/dev/null) || return 1
  [[ "$r" == "$PROTECTED_REAL" || "$r" == "$PROTECTED_REAL"/* ]]
}

# True when directory $1 is ~/protected/'s parent or a higher ancestor (~, /home, /):
# a recursive search rooted there walks into ~/protected/.
contains_protected() {
  local p=$1 r
  p=${p/#\~/$HOME}; p=${p/#\$HOME/$HOME}; p=${p/#\$\{HOME\}/$HOME}
  r=$(realpath -m -- "$p" 2>/dev/null) || return 1
  [[ "$r" == / || "$PROTECTED_REAL" == "$r"/* ]]
}

# Read / Grep / Glob: check file_path, path and the Glob pattern.
case "$tool" in
  Read|Grep|Glob)
    p=$(jq -r '.tool_input.file_path // .tool_input.path // empty' <<<"$input")
    pat=""
    [ "$tool" = Glob ] && pat=$(jq -r '.tool_input.pattern // empty' <<<"$input")
    for q in "$p" "$pat" "${p:+$p/}$pat"; do
      [ -z "$q" ] && continue
      if resolves_to_protected "$q"; then
        gate "$tool path or pattern resolves into the protected folder ~/$PROTECTED/ (possibly via a symlink): the user approves every read (data-guardian agent)." \
          "$tool path or pattern resolves into the protected folder ~/$PROTECTED/ (possibly via a symlink). $READ_DENY"
      fi
    done
    # A search rooted at ~ or above (path, or the Glob pattern's fixed prefix
    # before its first wildcard) would walk into ~/protected/.
    if [ "$tool" != Read ]; then
      root=${p:-$PWD}
      case "$pat" in
        /*|\~*|\$HOME*|\$\{HOME\}*) root=${pat%%[*?[{]*} ;;
      esac
      if contains_protected "$root"; then
        gate "$tool searches from ${root}, which contains the protected folder ~/$PROTECTED/: the user approves every read (data-guardian agent)." \
          "$tool: this search starts at ${root}, which contains ~/$PROTECTED/: narrow the path."
      fi
    fi
    exit 0
    ;;
esac

# Bash (or an unnamed tool that carries a command).
cmd=$(jq -r '.tool_input.command // empty' <<<"$input")
[ -z "$cmd" ] && exit 0

home_re=$(printf '%s' "$HOME" | sed 's/[][\.*^$/]/\\&/g')
protected_path="(~|\\\$HOME|\\\$\\{HOME\\}|${home_re})/+${PROTECTED}([^[:alnum:]_.-]|\$)"
# Heredoc bodies dropped: they are text written somewhere, not commands run
# here. A heredoc starts at <<WORD, <<-WORD, <<'WORD', <<"WORD" or <<\WORD
# outside quotes on its line (<<< is a here-string, not a heredoc); the marker
# line is kept and checked; body lines go up to the line that is WORD alone
# (leading tabs allowed after <<-). A body with no terminator line is kept.
# A heredoc that feeds an interpreter (bash <<EOF) is no longer refused: the
# sandbox masks the read, as for script files below.
cmd_nh=$(awk -v sq="'" '
  # Drop the quotes around a heredoc word (<<'\''EOF'\'' -> <<EOF) before the
  # quoted strings are removed, so the marker survives that removal.
  function unquote_markers(s, q,   re, m, out) {
    re = "<<-?[ \t]*" q "[A-Za-z_][A-Za-z0-9_]*" q
    out = ""
    while (match(s, re)) {
      m = substr(s, RSTART, RLENGTH); gsub(q, "", m)
      out = out substr(s, 1, RSTART - 1) m
      s = substr(s, RSTART + RLENGTH)
    }
    return out s
  }
  nw > 0 {
    buf[++nb] = $0
    l = $0
    if (tabs[cur]) sub(/^\t+/, "", l)
    if (l == words[cur]) { nb = 0; if (++cur > nw) nw = 0 }
    next
  }
  {
    print
    s = $0
    gsub(/<<</, "", s)
    gsub(/<<-?[ \t]*\\/, "<<", s)
    s = unquote_markers(unquote_markers(s, sq), "\"")
    gsub(sq "[^" sq "]*" sq, "", s)
    gsub(/"[^"]*"/, "", s)
    nw = 0; cur = 1; nb = 0
    while (match(s, /<<-?[ \t]*[A-Za-z_][A-Za-z0-9_]*/)) {
      m = substr(s, RSTART, RLENGTH)
      tabs[++nw] = (substr(m, 3, 1) == "-")
      sub(/^<<-?[ \t]*/, "", m)
      words[nw] = m
      s = substr(s, RSTART + RLENGTH)
    }
  }
  END { for (i = 1; i <= nb; i++) print buf[i] }
' <<<"$cmd")
# Quoted strings dropped, one line at a time: a path inside quotes is a search
# pattern or message text more often than a read, and the sandbox blocks the
# read either way. A quoted string that spans lines is not dropped.
cmd_nq=$(sed -E "s/'[^']*'//g; s/\"[^\"]*\"//g" <<<"$cmd_nh")

# A command that names ~/protected/ outside quotes.
if grep -Eq "$protected_path" <<<"$cmd_nq"; then
  deny "The command names ~/$PROTECTED/."
fi
# Directories a relative path may be relative to: the cwd, and every `cd DIR`
# inside the command (cd ~ && cat protected/x).
bases=(.)
while IFS= read -r d; do
  [ -z "$d" ] && continue
  d=${d/#\~/$HOME}; d=${d/#\$HOME/$HOME}; d=${d/#\$\{HOME\}/$HOME}
  bases+=("$d")
done < <(grep -oE '(^|[;&|(][[:space:]]*)cd[[:space:]]+[^;&|()[:space:]]+' <<<"$cmd_nq" | sed -E 's/^.*cd[[:space:]]+//')
grep -Eq '(^|[;&|(][[:space:]]*)cd[[:space:]]*($|[;&|)])' <<<"$cmd_nq" && bases+=("$HOME")

# Every path-like token, relative to each base.
while IFS= read -r tok; do
  [ -z "$tok" ] && continue
  for b in "${bases[@]}"; do
    case "$tok" in /*|\~*|\$*) q=$tok ;; *) q=$b/$tok ;; esac
    if resolves_to_protected "$q"; then
      deny "The command names ${tok}, which resolves into ~/$PROTECTED/ (through a symlink or a cd in the command)."
    fi
  done
done < <(grep -oE '[[:alnum:]_.~$/{}+-]*/[[:alnum:]_.~$/{}+-]*' <<<"$cmd_nq" | sort -u)

# Scripts that open the folder themselves, and repo symlinks named only by
# their basename, are left to the sandbox.
exit 0
