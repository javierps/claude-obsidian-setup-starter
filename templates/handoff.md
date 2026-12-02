---
title: "{{title}}"
type: handoff
kind: plan
project: 
created: "{{date}}"
updated: "{{date}}"
status: open
---

# {{title}}

<!--
A note one session writes for another session to act on.

kind: plan   One piece of work. Filename handoff/YYYY-MM-DD-<project-short>-<slug>.md.
             status: open | in-progress | done | dropped.
             /pickup <note> sets in-progress; /save sets done and moves the note
             to handoff/archive/.
kind: state  One per project: handoff/<project>-state.md. Overwritten by /save,
             never archived, no status field. At most ten lines: current run,
             what is in flight, open questions, next step, link to the latest log.
             Drop the sections below for a state note.

One wikilink is enough (the project index). No 14-day retirement.
-->

Project: [[]]

## Goal

What this work is for, in one or two sentences.

## Steps

1. 

## Files

- `path/to/file`: what changes there

## Done when

The check that tells the next session the work is finished.

## Context

Decisions already made, things ruled out, links to logs or notes.
