---
paths:
  - "**/*.R"
  - "**/*.Rmd"
  - "**/*.qmd"
---

# R style (all projects)

Applies to new code and to the lines you change. Do not restyle code you were not asked to change. A project CLAUDE.md may add rules on top (test prefixes, file naming); it does not repeat these.

## Formatting

air, width 80, 2-space indent, persistent line breaks. Where the repo has an `air.toml`, run air on the `.R` files you edit (or install a PostToolUse hook that does). Elsewhere, write to the same settings by hand and leave other lines alone.

## File header

Every `.R` file opens with this block. Scratch files keep the first line only. `.Rmd` and `.qmd` files have no header.

```r
# <file>.R — <what it does; at most 2 lines>
#
# Usage:                                 runnable files (scripts, tools, tests)
#   Rscript <path>/<file>.R -C <config.yml>
#
# Provides:                              sourced modules, instead of Usage:
#   main_entry(), other_entry()          one line per public entry point
#
# Details:
#   <at most 8 lines: inputs, outputs, the contract a reader must know>
#
# See: <optional, one line: where the longer explanation lives>
```

Use these labels, in this order, with a bare `#` line between blocks. No file-level roxygen `#'`.

## Sections

- Runnable step scripts use numbered sections: `# 1. Preamble ----`, padded with dashes to 80 characters. Section 1 is always `Preamble` and holds every `library()` and `source()` call, except a load that must stay conditional. Then one section per main step, numbered 2, 3, and so on. Sub-steps take letters (`3a`, `3b`). Comments refer to them as "section 3".
- All other R files use unnumbered sections: `# Title ----`, padded to 80.
- No `# ====` banners, no bare `# ----` rules, no `##` comments.

## Names

- snake_case for files, objects and functions, with `_` as the only separator.
- SCREAMING_CASE for constants.
- A leading dot for private functions (`.helper()`).

## Code

- Assign with `<-`. Use double quotes and `TRUE`/`FALSE` (never `T`/`F`). Write `} else {` on one line.
- Return implicitly. Use `return()` only for an early exit.
- Use `|>` in new files and new functions. Existing `%>%` stays. Never mix the two pipes inside one function.
- Call `pkg::fun()` in sourced modules. Load packages with `library()` in the Preamble of scripts.

## Function comments

- Functions in sourced modules get roxygen: a sentence-case title, a short description, `@param` and `@return`. Keep it under 30 lines, with no `@export` and no `@examples`.
- Script-local functions and test helpers get a plain `#` comment, or none.

## Comment prose

- State the contract or the reason (why, not what).
- No dates, run names or change history: those go to the vault.
- No commented-out code.
- Refer to code as `file.R::fn()` or "section 3", never `file.R:123`.
- Own-line comments start with a capital letter. Full sentences end with a period. Lines stay within 80 characters.
- `TODO(name):` is the only task marker. Write comments in English.
