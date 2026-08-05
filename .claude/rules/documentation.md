---
description: README content policy - only information that never goes stale
paths:
  - "README.md"
---

# README Policy

The README must stay correct no matter when it is read. It carries only what a
reader cannot get from the code, and only what they would be blocked without.

## Do not write

- **Values that live in code.** Tool versions (`.mise.toml`), variable defaults
  (`variables.tf`), resource names, bucket names, project IDs. Name the file that
  holds the value instead of copying the value. Copies drift.
- **Time-dependent phrasing.** "Currently", "for now", "as a PoC", "planned".
  These are true the day they are written and wrong afterward.
- **Change history, TODOs, roadmaps.** Git log and issues hold these.
- **Anything derivable from the code.** Resource inventories, variable tables.

## Do write

- Layer structure and apply order
- Prerequisites a reader must satisfy before any command works
- Command sequences, referencing values rather than inlining them
- **Why a non-obvious value was chosen, with a link to the primary source.** A
  rationale cannot be derived from code and does not go stale
- Links to another repository's procedure instead of a copy of it

## When to update

Update the README when a change makes an existing statement false, not merely
because something was added. A new resource earns an entry only when a reader is
blocked without it.
