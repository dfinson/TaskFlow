---
name: "speckit-guard-worktree"
description: "before_implement guard: mechanically refuse to implement on `main` or outside a dedicated `.claude/worktrees/` worktree, enforcing the constitution's write-agent worktree/branch mandate."
argument-hint: "None"
compatibility: "Requires spec-kit project structure with .specify/ directory and git"
metadata:
  author: "taskflow"
  source: ".specify/memory/constitution.md#multi-agent-review-pipeline--worktree-policy"
user-invocable: true
disable-model-invocation: false
---


## Purpose

This is the `before_implement` **worktree guard** — a small, mechanical precondition wired into
`.specify/extensions.yml`. It closes the "Producer: Partial" gap: the constitution mandates that
write/implementation agents create a fresh worktree + branch per task node before writing code
(constitution.md, "Worktree and branch policy"), but nothing enforced it mechanically. This does.

It is intentionally **separate and independently revertible** from the `speckit-review` mediator
work — removing this one hook entry from `extensions.yml` disables the guard without touching review.

## Execute

Run the mechanical guard script from the repo root and act on its **exit code** — this is not a
judgment call:

```
pwsh .specify/scripts/powershell/guard-worktree.ps1
```

- **Exit 0 (OK):** HEAD is a dedicated task branch inside a `.claude/worktrees/` worktree. Proceed —
  `speckit-implement` may continue to its Outline.
- **Exit 1 (BLOCK):** on `main`/`master`, or in the primary checkout (not a dedicated worktree).
  **REFUSE to implement.** Report the script's reason and instruct the caller to create a fresh
  worktree + branch scoped to exactly one task node, then re-run implementation from there.
- **Exit 2 (ERROR):** not a git work tree / git unavailable. Report it and let the caller decide;
  do not silently proceed as if the guard passed.

## Done When

- [ ] `guard-worktree.ps1` was run and its exit code observed.
- [ ] On BLOCK, implementation was refused with the guard's reason surfaced to the caller.
- [ ] On OK, control returned to `speckit-implement` to proceed.
