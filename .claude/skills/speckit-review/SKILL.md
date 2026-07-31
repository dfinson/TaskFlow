---
name: "speckit-review"
description: "Mediator skill: run the constitution's two-pass PR review gate for the current producer branch — fan out the panel-of-judges critics independently, aggregate their mechanical GATE verdicts by unanimity, loop findings back to the producer up to MAX=3 times, then run Pass 2 and escalate to a human for merge."
argument-hint: "Optional review guidance or explicit branch/PR context"
compatibility: "Requires spec-kit project structure with .specify/ directory and the panel-of-judges review agents in .claude/agents/"
metadata:
  author: "taskflow"
  source: ".specify/memory/constitution.md#multi-agent-review-pipeline--worktree-policy"
user-invocable: true
disable-model-invocation: false
---


## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## What this skill is

This is the **Mediator** in the constitution's review pipeline
(`.specify/memory/constitution.md`, "Multi-Agent Review Pipeline & Worktree Policy"). It is
**pure orchestrator-executed skill logic — NOT a registered agent.** You (the orchestrator/producer
session that invokes this skill) execute the loop directly. There is no separate "mediator agent"
to dispatch.

The pipeline it operationalizes (it does not reinvent it — read the constitution section first):

- **Producer** — the branch/worktree whose diff is under review. This is the same session that
  ran `speckit-implement` and fired the `after_implement` hook that got you here.
- **Critics** — the panel-of-judges review agents in `.claude/agents/` that each emit a mechanical
  `## GATE: PASS | BLOCKED` line derived from their findings.
- **Mediator** — this skill: routes critic findings back to the producer, collects a revision,
  re-submits, loops.
- **Gate** — the mechanical stop condition, aggregated across all critic seats by
  `.specify/scripts/powershell/collect-gates.ps1`.

**Scope = one `speckit-implement` invocation (one producer branch/PR).** This skill reviews exactly
the branch it was invoked on. When an orchestrator dispatches N producers concurrently in N
worktrees, each producer's own `speckit-implement` run fires its own `after_implement` hook and runs
its own independent `speckit-review` loop scoped only to its own branch. There is no shared loop
state — the MAX counter, iteration index, and diff snapshot are all local to this invocation.

### HARD REQUIREMENT — artifacts directory isolation (concurrency safety)

> This is the one place concurrent producers could silently corrupt each other's gate reads.
> Read it before doing anything else.

The review artifacts directory **MUST** be rooted inside the invoking producer's **own worktree**
(unique per branch by construction) and **MUST** be set freshly for this invocation. It is:

```
<worktree-root>/.speckit-review/iteration-<i>/
```

where `<worktree-root>` is the absolute root of the current worktree (`git rev-parse --show-toplevel`)
and `<i>` is the current iteration index (0-based; iteration 0 is the pre-panel green-CI check).

- **NEVER** inherit `COPILOT_ARTIFACTS_DIR` from an ambient/parent environment variable. Overwrite
  it explicitly, per iteration, before dispatching any critic:
  `COPILOT_ARTIFACTS_DIR = <worktree-root>/.speckit-review/iteration-<i>/`.
- **Belt and suspenders:** the panel agents resolve their output path as (1) explicit artifacts
  path in the caller's prompt, else (2) `COPILOT_ARTIFACTS_DIR`, else (3) a temp dir. Both set the
  env var **and** pass the same explicit absolute artifacts path in each critic's prompt, so a stale
  ambient env var can never win.
- If two producers ever resolved to the same path they would clobber each other's
  `spec-judge-review.md` / `security-review.md` / `coverage-review.md`. Rooting the path in the
  per-branch worktree makes that impossible. Do not "optimize" this into a shared or repo-root path.

## Pre-Execution Checks

Run these in order. Any refusal here stops the skill before a single panel invocation is spent.

**1. Worktree / branch guard — refuse on `main` or outside a dedicated worktree.**
- Run `git rev-parse --abbrev-ref HEAD` and `git rev-parse --show-toplevel`.
- If the branch is `main` (or `master`), **REFUSE**: review runs against a producer's isolated
  branch, never against the integration branch. Tell the caller to run `speckit-implement` from a
  dedicated task worktree first.
- If the worktree root is the repository's primary checkout (i.e. not a path under
  `.claude/worktrees/`), **REFUSE** for the same reason.

**2. Ensure a draft PR exists for this branch.**
- Per the constitution, a PR is the **sole valid end-output** of a write task. Check with
  `gh pr view --json number,isDraft,url 2>$null`.
- If no PR exists, create one: `gh pr create --draft --fill` (or with an explicit title/body). If
  `gh` is unavailable or there is no remote, record that the PR could not be created and surface it
  in the final escalation — do not silently skip it.

**3. Green-CI precondition (best-effort on this repo — see note).**
- Per the constitution, Pass 1 MUST NOT begin until build, lint, and required coverage are green.
  Disabling/skipping/xfail-ing a test to fake green is NEVER acceptable; if a run was greened that
  way, that is a blocking finding, not a passed gate.
- **This repo has no remote CI and no `package.json` build/lint/test tooling** (it is a spec-kit
  governance repo of markdown + PowerShell). So "green CI" is interpreted as **local build/lint/test,
  best-effort**: if a runnable build/lint/test surface exists (e.g. a `package.json` `scripts` block,
  a `Makefile`, a `*.Tests.ps1` Pester suite, a lint config), run it and require it green. If none
  exists, treat this precondition as satisfied-by-absence and **say so explicitly** in the report
  rather than blocking on tooling that does not exist.
- If the green-CI check **fails**, do **not** spend panel invocations on a red build. Treat the
  failure as **iteration-0 feedback** and hand it straight back to the producer (see the loop's
  BLOCKED branch), then re-run this check before starting Pass 1.

## Outline — the mediator loop

Set `i = 1` (Pass-1 iterations are 1-based; the green-CI check above is iteration 0). `MAX = 3`.

Repeat until a terminal state (PASS, escalate, or refuse):

**A. Snapshot the diff under review.**
```
git diff $(git merge-base main HEAD)..HEAD
```
This is the exact producer diff the panel judges. Capture the merge-base SHA and HEAD SHA so every
seat reviews the same snapshot.

**B. Set the isolated artifacts directory for this iteration (HARD REQUIREMENT above).**
- `ARTIFACTS = <worktree-root>/.speckit-review/iteration-<i>/`, create it if absent.
- Set `COPILOT_ARTIFACTS_DIR = ARTIFACTS` freshly (overwrite, never inherit).

**C. Discover the gate-emitting panel seats at runtime.**
- Do **not** hardcode the seat list. Enumerate `.claude/agents/*.agent.md` and select every agent
  whose file defines the gate convention — a `## GATE: PASS | BLOCKED` line:
  ```
  grep -l "## GATE:" .claude/agents/*.agent.md
  ```
- This currently resolves to `spec-judge`, `security-reviewer`, and `coverage-reviewer`. A future
  4th gate seat that adopts the same `## GATE:` convention is picked up automatically.
- `PR Walkthrough` (`pr-walkthrough.agent.md`) and `the-nitcracker` (`the-nitcracker.agent.md`)
  define **no** gate line — they are advisory only and are **not** panel gate seats. `the-nitcracker`
  runs later, in Pass 2.

**D. Fan out the seats independently (preserve independence).**
- Dispatch each discovered seat **in parallel**, each as its own subagent invocation.
- Each seat's prompt gets **only**: the branch ref + merge-base/HEAD SHAs (the diff snapshot to
  review) and its own explicit absolute artifacts path
  (`<worktree-root>/.speckit-review/iteration-<i>/<seat>-review.md`). A seat **MUST NOT** see any
  other seat's output — independence is a constitution requirement. Do not summarize one seat's
  findings into another's prompt.
- Each seat writes its verdict file and emits its own `## GATE:` line, derived mechanically from its
  findings.

**E. Aggregate the gate — mechanically, via the script (not a judgment call).**
```
pwsh .specify/scripts/powershell/collect-gates.ps1 -ArtifactsDir <worktree-root>/.speckit-review/iteration-<i>
```
- The script greps each `*-review.md` for its `## GATE:` line, prints a per-seat table, and **exits
  with a code reflecting the aggregate**: exit 0 = PASS, non-zero = BLOCKED.
- **Aggregate rule — unanimity:** PASS **iff every** gate-emitting seat PASSes. Any single BLOCKED
  → overall BLOCKED. A lone BLOCKED holds; there is **no majority override and no silent
  auto-block** (constitution dissent-reconciliation). A BLOCKED finding clears **only** by the
  producer fixing it (re-review clears it on the next iteration) or the raising seat explicitly
  retracting it on re-run.
- The gate decision is the **script's exit code**, not your interpretation of the prose.

**F. Branch on the aggregate:**

- **PASS (exit 0):** go to **Pass 2** (section below). Terminal for the loop.

- **BLOCKED and `i < MAX`:**
  1. **Consolidate** the findings from every BLOCKED seat into a single, de-duplicated, actionable
     hand-back (group by file/finding; keep each seat's blocking reason attributable). If any seat
     dissents from another, surface the dissent explicitly — it is not resolved by majority vote;
     it is resolved by the producer addressing the finding or the seat retracting it.
  2. **Hand it back to the same producer session/branch to fix.** This is the mediator routing step:
     the producer revises the code on the same branch (no new worktree — same working state the
     panel judged).
  3. **Re-run the green-CI precondition** (Pre-Execution check 3) on the revised branch. If red,
     hand back again before re-panelling.
  4. `i = i + 1`; loop back to **A**.

- **BLOCKED and `i == MAX`:** stop iterating. **Escalate to a human** with the consolidated
  blocking summary across all iterations (what blocked, which seat, what was attempted). Then
  **still run Pass 2** (an informed human reviewer wants the-nitcracker's narrative even on a
  blocked change). The skill does **not** merge and does **not** silently pass.

## Pass 2 — the-nitcracker (human-in-the-loop attachment)

Runs **last**, after Pass 1 reaches PASS or exhausts MAX. Per the constitution, Pass 2 is informed
by Pass 1, not produced in isolation from it.

- Invoke **`the-nitcracker`** on the same branch/diff snapshot, feeding it the **final Pass-1
  consolidated findings** (the reconciled panel judgment) as context so its narrative is informed.
- It writes `nitcracker-review.md` into the final iteration's artifacts dir and produces inline
  comments + a design-judgment channel + a narrative writeup.
- **Attach Pass 2 to the PR** (e.g. `gh pr comment` with the narrative / the artifact path) as the
  artifact a human reviewer reads.
- **Escalate to the human for merge. The skill never merges.** A human merges only after both
  passes are attached to the PR.

## Mandatory Post-Execution Hooks

**You MUST complete this section before reporting completion to the user.**

Check if `.specify/extensions.yml` exists in the project root.
- If it does not exist, or no hooks are registered under `hooks.after_review`, skip to the
  Completion Report.
- If it exists, read it and look for entries under the `hooks.after_review` key.
- If the YAML cannot be parsed or is invalid, skip hook checking silently and continue to the
  Completion Report.
- Filter out hooks where `enabled` is explicitly `false`. Treat hooks without an `enabled` field as
  enabled by default.
- For each remaining hook, do **not** attempt to interpret or evaluate hook `condition` expressions:
  - If the hook has no `condition` field, or it is null/empty, treat the hook as executable
  - If the hook defines a non-empty `condition`, skip the hook and leave condition evaluation to the
    HookExecutor implementation
- When constructing command invocations from hook command names, replace dots (`.`) with hyphens
  (`-`). For example, `speckit.git.commit` → `/speckit-git-commit`.
- For each executable hook, output the following based on its `optional` flag:
  - **Mandatory hook** (`optional: false`) — **You MUST emit `EXECUTE_COMMAND:` for each mandatory hook**:
    ```
    ## Extension Hooks

    **Automatic Hook**: {extension}
    Executing: `/{command}`
    EXECUTE_COMMAND: {command}
    ```
    After emitting the block above you MUST actually invoke the hook and wait for it to finish before
    continuing. Run it the same way you would run the command yourself in this agent/session (the
    invocation may differ from the literal `{command}` id shown above, e.g. a skills-mode agent runs
    it as `/skill:speckit-...` or `$speckit-...`). Emitting the block alone does not run the hook.
  - **Optional hook** (`optional: true`):
    ```
    ## Extension Hooks

    **Optional Hook**: {extension}
    Command: `/{command}`
    Description: {description}

    Prompt: {prompt}
    To execute: `/{command}`
    ```

## Completion Report

Report final status: the terminal state reached (PASS / escalated-at-MAX), the per-seat gate table
from the final iteration, the number of iterations run, the PR URL, and whether Pass 2 was attached.
Never claim merge — merge is the human's decision.

## Done When

- [ ] Pre-execution guards passed: not on `main`, in a dedicated worktree, a draft PR exists, and
      the green-CI precondition was run (or explicitly recorded as satisfied-by-absence).
- [ ] Each iteration used a fresh, worktree-rooted `COPILOT_ARTIFACTS_DIR`
      (`<worktree-root>/.speckit-review/iteration-<i>/`), never an inherited ambient value.
- [ ] Gate-emitting seats were discovered at runtime, dispatched independently, and aggregated by
      `collect-gates.ps1`'s exit code under the unanimity rule.
- [ ] The loop reached a terminal state: PASS, or BLOCKED-escalated-to-human at `i == MAX` — never
      an auto-merge and never a silent pass.
- [ ] Pass 2 (`the-nitcracker`) ran, informed by the final Pass-1 findings, and was attached to the PR.
- [ ] Merge was left to a human. This skill never merges.
- [ ] Extension hooks dispatched or skipped according to the rules in Mandatory Post-Execution Hooks above.
