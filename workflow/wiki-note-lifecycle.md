---
title: "Wiki: where knowledge goes"
tags: [workflow, wiki, zettelkasten]
created: "2026-12-02"
updated: "2026-12-02"
status: active
type: workflow
scope: vault
---

# Wiki: where knowledge goes

Which note a piece of knowledge belongs in, and how long each kind lives. Part of [[workflow-wiki]]. The authoritative definitions (fields, statuses, linking minimums) are in [[note-type-taxonomy]]; this page is the map.

## Routing

```mermaid
flowchart TD
    K["something learned or done in a session"] --> Q1{"an instruction for how Claude behaves?"}
    Q1 -->|"every project"| U["user-level CLAUDE.md"]
    Q1 -->|"one project"| PC["project CLAUDE.md"]
    Q1 -->|"feedback or pointer, one profile"| M["auto-memory"]
    Q1 -->|no| Q2{"what kind of knowledge?"}
    Q2 -->|"why X over Y"| D["decision (permanent/)"]
    Q2 -->|"how a component works now"| T["technical (permanent/)"]
    Q2 -->|"a change that introduces a rule"| RC["record (records/)"]
    Q2 -->|"a headline number"| LG["results ledger row"]
    Q2 -->|"a recurring class of bug"| BP["bug-pattern (patterns/)"]
    Q2 -->|"domain knowledge across projects"| CO["concept (permanent/)"]
    Q2 -->|"a paper"| LI["literature (references/)"]
    Q2 -->|"work for a later session"| PL["handoff plan (handoff/)"]
    Q2 -->|"an idea not yet sorted"| FL["fleeting (fleeting/)"]
    Q2 -->|"what this session did"| SL["session log (logs/)"]
```

The first split (instructions versus knowledge) is the subject of [[wiki-instruction-layers]].

## Lifecycles

| Type | Written by | Read by | Lives |
|---|---|---|---|
| `project-index` | hand | sessions navigating a project | one per project, kept current |
| `concept`, `literature` | hand | on demand | permanent; survives the project |
| `technical` | hand | on demand | rewritten as the code changes |
| `decision` | hand or `/save decisions` | on demand; `/pickup decisions` | amended with dated updates |
| `record` | `/save decisions`, only for a change that introduces a rule | grep or the project index; not `/pickup` | immutable; superseded by a later record |
| results ledger (`technical`, tag `results-ledger`) | `/save`, one row per headline result | manuscripts, decisions | permanent; the durable copy of a number |
| `bug-pattern` | `bug-pattern` agent | `bug-pattern` agent, `/inference-review` | grows an instance row per fix |
| `handoff` state | `/save` | `/pickup` first | overwritten every save |
| `handoff` plan | `/save handoff` or hand | `/pickup` lists open ones | archived when done or dropped |
| `session-log` | `/save` | `/pickup` only as fallback | disposable; nothing may depend on it |
| `fleeting` | hand or `/save fleeting` | `/save sweep` | retired within about 14 days |
| `workflow` | hand | sessions working on the method | permanent; these wiki pages are of this type |

## Three rules that follow

- A number that matters goes in the project's results ledger, with the log as its source; the log may be deleted (one ledger per project, `permanent/<project>-results-ledger.md`).
- A dated change goes in a `record` only if it introduces a rule the project CLAUDE.md points at; otherwise git history and the log are enough.
- Plans are `handoff` notes, never fleeting notes.

Templates for every type are in `templates/`, one per type name (for example [[templates/decision]]).
