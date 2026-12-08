#!/usr/bin/env python3
"""Lint the vault for the rules worth keeping.

Checks (see workflow/note-type-taxonomy.md):
  yaml        frontmatter missing or not valid YAML
  type        `type` missing or not a known note type
  fields      fields mandatory for the type are missing
  links-min   fewer wikilinks than the type requires
  link-broken wikilink whose target is not a note or file in the vault
  file-line   technical / decision note without a `file:line` citation
  status      `status` outside the vocabulary of the type
  folder      note not in the home folder of its type

It reports and never blocks: the exit status is 1 when there is at least one
error-level finding, 0 otherwise, and the post-commit hook ignores it.

Usage:
  python3 scripts/lint_vault.py              full report
  python3 scripts/lint_vault.py --summary    counts per rule only
  python3 scripts/lint_vault.py --changed    only files touched by the last commit
  python3 scripts/lint_vault.py PATH ...     only these files
  python3 scripts/lint_vault.py --rule link-broken   one rule only
"""
import argparse
import re
import subprocess
import sys
from collections import Counter, defaultdict
from pathlib import Path

try:
    import yaml
except ImportError:  # keep the hook silent where PyYAML is missing
    print("lint_vault: PyYAML not installed, skipping", file=sys.stderr)
    sys.exit(0)

ROOT = Path(__file__).resolve().parent.parent
SKIP_DIRS = {".git", ".claude", ".obsidian", "chats", "graphify", "worktrees", "templates", "dotfiles",
             "node_modules", "__pycache__"}
SKIP_PREFIXES = ("fleeting/archive/",)
SKIP_FILES = {"CLAUDE.md", "README.md"}

KNOWN_TYPES = {"project-index", "concept", "technical", "decision", "literature",
               "workflow", "fleeting", "handoff", "record", "bug-pattern",
               "session-log", "log", "permanent"}
# `log` and `permanent` are legacy values still present in old notes.

STANDARD = ["title", "tags", "created", "updated", "status", "type"]
REQUIRED = {
    "project-index": STANDARD,
    "concept": STANDARD,
    "technical": STANDARD + ["project"],
    "decision": STANDARD + ["project"],
    "literature": STANDARD + ["doi", "authors", "year"],
    "workflow": STANDARD + ["scope"],
    "record": STANDARD + ["project", "date"],
    "bug-pattern": ["title", "type", "created"],
    "fleeting": ["title", "type", "created"],
    "handoff": ["title", "type", "kind", "project", "created", "updated"],
    "session-log": ["title", "type", "created", "project"],
    "log": ["title", "type", "created"],
    "permanent": ["title", "type"],
}
MIN_LINKS = {"project-index": 2, "concept": 2, "technical": 2, "decision": 2,
             "literature": 2, "workflow": 2, "record": 1, "handoff": 1,
             "session-log": 1, "log": 1, "bug-pattern": 1, "fleeting": 0,
             "permanent": 2}
NEEDS_FILE_LINE = {"technical", "decision"}

# Status vocabulary: plans have their own; other notes share one (taxonomy,
# "Status values"). Checked only where a status is present.
STATUS = {"active", "draft", "superseded", "archived"}
PLAN_STATUS = {"open", "in-progress", "done", "dropped"}
HOME = {
    "project-index": "permanent", "concept": "permanent", "technical": "permanent",
    "decision": "permanent", "permanent": "permanent", "literature": "references",
    "workflow": "workflow", "fleeting": "fleeting", "handoff": "handoff",
    "record": "records", "bug-pattern": "patterns", "session-log": "logs",
    "log": "logs",
}

WIKILINK = re.compile(r"!?\[\[([^\]\n]+?)\]\]")
FILE_LINE = re.compile(r"[\w./-]+\.[A-Za-z]{1,5}:\d+")
FENCE = re.compile(r"^(```|~~~).*?^\1[^\n]*$", re.S | re.M)
INLINE = re.compile(r"`[^`\n]*`")


def md_files():
    for p in sorted(ROOT.rglob("*.md")):
        rel = p.relative_to(ROOT)
        if set(rel.parts[:-1]) & SKIP_DIRS:
            continue
        if rel.name in SKIP_FILES:
            continue
        if str(rel).startswith(SKIP_PREFIXES):
            continue
        yield p


def link_targets():
    names = set()
    for p in ROOT.rglob("*"):
        rel = p.relative_to(ROOT)
        if not p.is_file() or set(rel.parts[:-1]) & {".git", ".obsidian", "graphify", "chats"}:
            continue
        names.add(p.name.lower())
        names.add(str(rel).lower())
        if p.suffix == ".md":
            names.add(p.stem.lower())
            names.add(str(rel.with_suffix("")).lower())
    return names


def split(text):
    """Return (frontmatter text or None, body)."""
    if not text.startswith("---"):
        return None, text
    m = re.match(r"---[ \t]*\n(.*?)\n---[ \t]*(?:\n|$)(.*)", text, re.S)
    if not m:
        return None, text
    return m.group(1), m.group(2)


def lint_file(path, targets):
    rel = str(path.relative_to(ROOT))
    out = []  # (rule, level, message)
    text = path.read_text(errors="replace")
    fm_text, body = split(text)
    if fm_text is None:
        return [("yaml", "error", "no frontmatter")], rel
    try:
        fm = yaml.safe_load(fm_text)
    except yaml.YAMLError as e:
        line = getattr(getattr(e, "problem_mark", None), "line", None)
        where = f" (frontmatter line {line + 1})" if line is not None else ""
        return [("yaml", "error", f"invalid YAML{where}: {str(getattr(e, 'problem', e))[:60]}")], rel
    if not isinstance(fm, dict):
        return [("yaml", "error", "frontmatter is not a mapping")], rel

    typ = fm.get("type")
    if typ is None:
        out.append(("type", "error", "no `type`"))
    elif typ not in KNOWN_TYPES:
        out.append(("type", "error", f"unknown type `{typ}`"))
    else:
        have = dict(fm)
        if typ in ("session-log", "log") and "created" not in have and "date" in have:
            have["created"] = have["date"]  # older logs use `date:`
        missing = [f for f in REQUIRED[typ] if f not in have or have[f] in (None, "")]
        if typ == "handoff":
            if fm.get("kind") == "plan" and "status" not in fm:
                missing.append("status")
            if fm.get("kind") not in (None, "state", "plan"):
                out.append(("fields", "warn", f"handoff kind `{fm.get('kind')}` is not state or plan"))
        if missing:
            out.append(("fields", "warn", f"{typ}: missing {', '.join(missing)}"))

        status = fm.get("status")
        if status is not None:
            allowed = PLAN_STATUS if (typ == "handoff" and fm.get("kind") == "plan") else STATUS
            if status not in allowed:
                out.append(("status", "warn", f"{typ}: status `{status}` not in {', '.join(sorted(allowed))}"))

        top = rel.split("/")[0]
        if top != HOME[typ]:
            out.append(("folder", "warn", f"{typ}: in `{top}/`, home is `{HOME[typ]}/`"))

    clean = INLINE.sub("", FENCE.sub("", body))
    links = [m.group(1) for m in WIKILINK.finditer(clean)]
    # the project field is a wikilink too: it counts for the minimum
    proj = fm.get("project")
    n_links = len(links) + (1 if isinstance(proj, str) and "[[" in proj else 0)
    if typ in MIN_LINKS and n_links < MIN_LINKS[typ]:
        out.append(("links-min", "warn", f"{typ}: {n_links} wikilink(s), minimum {MIN_LINKS[typ]}"))

    fm_links = [m.group(1) for m in WIKILINK.finditer(fm_text)]
    seen = set()
    for raw in links + fm_links:
        tgt = raw.replace("\\|", "|").split("|")[0].split("#")[0].strip()
        if not tgt or tgt in seen:
            continue
        seen.add(tgt)
        key = tgt.lower()
        if key.endswith(".md"):
            key = key[:-3]
        if key not in targets and key.split("/")[-1] not in targets:
            out.append(("link-broken", "warn", f"[[{tgt}]]"))
        elif "/" in key and key not in targets:
            out.append(("link-broken", "warn", f"[[{tgt}]]"))

    if typ in NEEDS_FILE_LINE:
        tags = fm.get("tags") or []
        ledger = isinstance(tags, list) and "results-ledger" in tags
        if not ledger and not FILE_LINE.search(body):
            out.append(("file-line", "warn", f"{typ}: no `file:line` citation"))
    return out, rel


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("paths", nargs="*")
    ap.add_argument("--summary", action="store_true", help="counts per rule only")
    ap.add_argument("--changed", action="store_true", help="only files in the last commit")
    ap.add_argument("--rule", help="report one rule only")
    ap.add_argument("--limit", type=int, default=15, help="examples per rule (default 15, 0 = all)")
    args = ap.parse_args()

    files = list(md_files())
    if args.changed:
        res = subprocess.run(["git", "-C", str(ROOT), "diff", "--name-only", "--diff-filter=AMR", "HEAD~1", "HEAD"],
                             capture_output=True, text=True)
        changed = {ROOT / line for line in res.stdout.split("\n") if line.endswith(".md")}
        files = [p for p in files if p in changed]
    elif args.paths:
        want = {Path(p).resolve() for p in args.paths}
        files = [p for p in files if p.resolve() in want]

    targets = link_targets()
    by_rule = defaultdict(list)
    levels = {}
    for p in files:
        findings, rel = lint_file(p, targets)
        for rule, level, msg in findings:
            if args.rule and rule != args.rule:
                continue
            by_rule[rule].append((rel, msg))
            levels[rule] = level

    errors = sum(len(v) for r, v in by_rule.items() if levels[r] == "error")
    total = sum(len(v) for v in by_rule.values())
    print(f"lint_vault: {len(files)} notes checked, {total} findings ({errors} errors)")
    for rule in sorted(by_rule, key=lambda r: (levels[r] != "error", r)):
        items = by_rule[rule]
        nfiles = len({rel for rel, _ in items})
        print(f"\n[{rule}] {levels[rule]}: {len(items)} in {nfiles} notes")
        if args.summary:
            if rule == "link-broken":
                c = Counter(m for _, m in items)
                for m, n in c.most_common(5):
                    print(f"  {n:4d}  {m}")
            continue
        shown = items if args.limit == 0 else items[:args.limit]
        for rel, msg in shown:
            print(f"  {rel}: {msg}")
        if len(shown) < len(items):
            print(f"  ... {len(items) - len(shown)} more (use --limit 0)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
