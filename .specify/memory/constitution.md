<!--
Sync Impact Report
==================
Version change: 3.2.0 → 3.3.0
Modified principles:
  - I. Library-First — added an explicit, MUST-level requirement that README(s) and other
    project documentation be updated in the same change that introduces the behavior they
    describe, whenever a feature adds, changes, or removes user-facing or developer-facing
    behavior. This extends the principle's prior "documented well enough" language — which read
    as covering a library's initial creation — to explicitly cover every subsequent behavior
    change as well, so documentation is part of a task node's design/"done" state rather than
    optional follow-up cleanup.
Modified sections:
  - Development Workflow — a PR's principle-compliance statement MUST now also confirm README/doc
    updates were made for any user-facing or developer-facing behavior the PR adds, changes, or
    removes, or state explicitly that no such behavior changed. A PR that changes behavior
    without a corresponding documentation update MUST be sent back for rework, not merged with
    the documentation deferred to "a follow-up."
  - Multi-Agent Review Pipeline & Worktree Policy, Pass 1 — the `spec-judge` panel-seat
    description now explicitly includes verifying that README/documentation updates required
    under Principle I are present and accurate, flagging a missing or stale doc update as a
    blocking finding rather than a follow-up item.
Added sections: none
Removed sections: none
Prior version's Sync Impact Report entries below are preserved for history.
------
Version change: 3.1.0 → 3.2.0
Modified sections:
  - Additional Constraints — review/verification subagents (`spec-judge`, `security-reviewer`,
    `coverage-reviewer`, `PR Walkthrough`, `the-nitcracker`) now MAY also be registered as
    self-contained project-local copies in this repo's `.claude/agents/` in addition to their
    existing global registration (`~/.claude/agents/*.agent.md`) — the global copies were not
    deleted or replaced. Local copies exist so this repo is self-contained and portable
    (cloneable/usable without a machine-level `~/.claude/agents/` setup); the global copies
    remain the reusable default other repos should register against per v3.1.0's rationale. This
    revises v3.1.0's stance that panel seats live *only* globally — both may now exist side by
    side, and the local copy is authoritative for divergence within this repo.
  - Multi-Agent Review Pipeline & Worktree Policy, Pass 1 — updated the panel-seat registration
    description to reflect the same global-and-local coexistence instead of global-only.
Added sections: none
Removed sections: none
Prior version's Sync Impact Report entries below are preserved for history.
------
Version change: 3.0.0 → 3.1.0
Modified sections:
  - Additional Constraints — review/verification subagents now default to global registration
    (`~/.claude/agents/*.agent.md`) rather than project-local, so panel seats are reusable
    across repos instead of redefined per project.
  - Multi-Agent Review Pipeline & Worktree Policy, Pass 1 — panel seats now explicitly required
    to match the-nitcracker's rigor: numbered pipeline run in fixed order, verified/falsified/
    unverifiable claim checking, banned hedging vocabulary, a zero-new-findings red-team pass,
    an explicit refusal list, a "done" checklist, and a mechanical PASS/BLOCKED gate line.
    `spec-judge`, `security-reviewer`, and `coverage-reviewer` were rewritten to this standard
    and moved from this project's `.claude/agents/` to the global `~/.claude/agents/`.
Added sections: none
Removed sections: none
Prior version's Sync Impact Report entries below are preserved for history.
------
Version change: 2.1.0 → 3.0.0
Modified principles:
  - V. Concurrent Multi-Agent Orchestration — removed the Verity MCP server mandate (a paid,
    pay-per-call blockchain service requiring a funded crypto wallet and a private key in MCP
    config — discovered during install spike, rejected as a default). Claim-checking now
    performed by the `spec-judge` subagent via WebSearch/WebFetch (free, built-in).
Modified sections (BACKWARD INCOMPATIBLE — replaces prior MUST-level tooling mandates):
  - Additional Constraints — added a standing policy: review/verification tooling defaults to
    simple markdown-defined custom subagents requiring no installation and no paid service;
    adopting anything that requires either is an explicit human-approved exception, never a
    default.
  - Multi-Agent Review Pipeline & Worktree Policy, Pass 1 (Panel of judges) — replaced the
    previously named standing panel (Semgrep MCP, Qodo PR-Agent, ad hoc general-purpose agent)
    with three new local, zero-install, zero-cost subagents created alongside this amendment:
    `spec-judge`, `security-reviewer`, `coverage-reviewer` (all in `.claude/agents/`), plus the
    already-available `PR Walkthrough`. CodeRabbit/Greptile/Aviator Verify and Semgrep/Qodo
    installs are no longer treated as a near-term capacity gap to close — they're now bucketed
    under the paid/install exception policy above and require explicit approval to adopt.
Added sections: none
Removed sections: none
Prior version's Sync Impact Report entries below are preserved for history.
------
Version change: 2.0.0 → 2.1.0
Modified sections:
  - Multi-Agent Review Pipeline & Worktree Policy, Pass 1 (Panel of judges) — named the
    standing panel composition: PR Walkthrough (built-in), Semgrep MCP/Guardian, Qodo
    PR-Agent, and an interim general-purpose/Plan-type agent for the spec-compliance seat.
    CodeRabbit, Greptile, and Aviator Verify explicitly deferred pending GitHub App/API
    integration work — recorded as a capacity gap, not a rejection.
Added sections: none
Removed sections: none
------
Version change: 1.2.0 → 2.0.0
Modified principles:
  - III. Test-First (NON-NEGOTIABLE) → III. Test Coverage as Design (BACKWARD INCOMPATIBLE
    redefinition: chronological test-first/TDD is no longer mandated; coverage — unit,
    integration, e2e — is instead required as part of a task's design, in the same lane as
    the code it protects. Disabling/skipping tests to reach green CI is explicitly barred.)
  - IV. Integration Testing → REMOVED as a standalone principle; its real-dependency
    (no-mocks-at-the-seams) requirement was folded into new Principle III.
  - Renumbered: old V. Observability & Simplicity → IV; old VI. Concurrent Multi-Agent
    Orchestration → V (content unchanged apart from principle-number cross-references).
Added sections/content:
  - Principle III now explicitly bars disabling/skipping tests as a way to reach green CI.
  - Multi-Agent Review Pipeline & Worktree Policy: added a green-CI precondition to Pass 1,
    a panel-of-judges composition/dissent rule (panel size = currently registered dedicated
    custom review agents; dissent forces reconciliation, not majority override or auto-block),
    and a new "Merge integration policy" (rebase-before-merge, re-run Pass 1 if main moved,
    serialized merges to main).
  - Additional Constraints: added a secrets-hygiene rule for agent-authored commits/PRs.
Removed sections:
  - Additional Constraints' reference to "the project's stated security review process" —
    removed as a dangling reference to a document that does not exist at this project stage.
Templates requiring follow-up:
  - .specify/templates/tasks-template.md — SHOULD be updated to express tasks as an explicit
    dependency graph (parallelizable vs. sequential) rather than a flat ordered list; not
    changed by this command per the constitution command's scope guard.
  - speckit-taskstoissues usage — teams should confirm task nodes are pushed to GitHub issues
    only once they've passed through design (spec → plan → tasks), per the existing gate.
  - .specify/templates/plan-template.md — no changes required; reads constitution at runtime.
  - .specify/templates/spec-template.md — no changes required.
  - .specify/templates/checklist-template.md — no changes required.
Deferred items / TODOs:
  - No dedicated built-in "rubber duck" or "spec-compliance judge" review agent exists in
    this environment. Panel-of-judges seats MUST be composed from general-purpose/Plan-type
    agents explicitly instructed for the role, until a purpose-built agent exists.
-->

# TaskFlow Constitution

## Core Principles

### I. Library-First
Every feature MUST begin life as a standalone library, not code embedded directly in an
application entry point. Libraries MUST be self-contained, independently testable, and
documented well enough that a new contributor can use them without reading the rest of the
codebase. Libraries MUST have a clear, singular purpose — organizational-only libraries (empty
wrappers created purely to satisfy this rule) are not permitted.

Documentation MUST be treated as an integral part of a feature's design and implementation, not a
deferred or optional cleanup step. Whenever a task adds, changes, or removes user-facing or
developer-facing behavior, the relevant README(s) and other project documentation MUST be updated
in the same change that introduces the behavior — as necessary to keep them accurate, not as a
blanket requirement to touch docs for every change. A task node under Principle V's dependency
graph is not considered done until its documentation reflects the behavior it ships, on the same
footing as the coverage required by Principle III.

**Rationale**: Isolating functionality into libraries keeps TaskFlow's features composable and
prevents logic from becoming entangled with any single interface (CLI, API, UI), which makes the
system easier to test, reuse, and reason about as it grows. Documentation that lags behind the
behavior it describes is worse than no documentation at all — it actively misleads the next
contributor — so keeping doc updates in the same change as the behavior they describe is what
makes a library usable "without reading the rest of the codebase" a durable property rather than
a one-time snapshot at creation.

### II. CLI Interface
Every library MUST expose its functionality through a CLI in addition to any other interface.
The CLI MUST follow a text in/out protocol: input via stdin or arguments, normal output to
stdout, and errors to stderr with a non-zero exit code. Every CLI MUST support both a
human-readable output format and a JSON output format so results can be scripted and composed.

**Rationale**: A consistent text-based protocol makes every library independently scriptable and
debuggable, and keeps automation (tests, tooling, CI) decoupled from any particular UI layer.

### III. Test Coverage as Design
Testing is not a separate phase, gate, or category bolted onto implementation afterward — it
MUST be designed alongside the code it exercises, at the same altitude as any other part of a
task's design (spec → plan → task). Every task node's design MUST specify what unit,
integration, and end-to-end coverage it requires before that node is considered complete.
Whether a given test is written before, alongside, or immediately after the code it covers is an
implementation detail, not a constitutional requirement — chronological test-first (TDD) is
explicitly NOT mandated. What IS mandated is that no task reaches the review pipeline (Principle
V / Multi-Agent Review Pipeline) with coverage missing at any level its design called for.

Integration and end-to-end coverage MUST exercise real dependencies (real database, real
library boundary, real serialized payloads, real service calls where feasible) rather than
mocks wherever the interaction under test is the point — inter-library communication, contract
changes, shared schemas — since that is exactly the risk a mock would hide.

Disabling, skipping, commenting out, or marking a test pending/xfail to unblock a merge is NEVER
an acceptable resolution, "temporarily" or otherwise. If a test is wrong, fix or replace it in
the same change; if it is flaking, fix the flake. A green CI run obtained by suppressing
coverage MUST be treated as a failed gate, not a passed one.

**Rationale**: Treating tests as a separate, deferred category is what lets coverage rot or get
skipped under pressure. Requiring coverage — unit, integration, e2e — as part of a task's design
keeps it in the same lane as the code it protects, while leaving agents free to sequence the
actual writing however suits the task.

### IV. Observability & Simplicity
All services and libraries MUST emit structured logs sufficient to reconstruct what happened
during a request or job without attaching a debugger. Because the CLI and library interfaces are
text-based, inputs and outputs MUST remain inspectable in plain text wherever feasible. Design
choices MUST start from the simplest solution that satisfies the current, real requirement
(YAGNI) — added complexity (new abstractions, services, dependencies) MUST be justified in the
relevant plan or PR description by a concrete need, not a speculative future one.

**Rationale**: A task-management system accumulates integrations and edge cases quickly;
keeping observability high and complexity low is what keeps it debuggable and maintainable as
scope expands.

### V. Concurrent Multi-Agent Orchestration
Safe concurrency across multiple coding agents is a primary design goal, not an optimization
applied after the fact. Every feature MUST be decomposed into a task dependency graph (a DAG),
not a flat ordered list: each task node MUST declare the files/modules it owns and the inputs it
consumes, so independent agents can claim and execute non-dependent nodes in parallel without
undeclared shared mutable state or two agents writing the same file concurrently. A task MUST
be marked sequential only when a real data or contract dependency requires it — never by default
or for convenience. Task-generation artifacts (tasks.md and equivalent planning output) MUST
surface this graph explicitly (e.g., grouped "parallel" batches vs. "sequential" chains) so that
implementation agents can be dispatched concurrently against it.

Every unit of work produced in this dependency graph MUST be validated by dedicated agents
before it is considered done, in addition to the tests required by Principle III, following the
two-pass gate defined in "Multi-Agent Review Pipeline & Worktree Policy" below:
- A **panel-of-judges** pass MUST independently confirm the PR matches its originating spec and
  satisfies all stated acceptance criteria, including checking any verifiable factual or
  technical claim introduced (e.g., claims about external APIs, libraries, or data) against live
  sources so that agent-authored claims are not taken on faith. This is the `spec-judge` panel
  seat's job (see the Review Pipeline section) — it uses WebSearch/WebFetch, not a paid service.
- **the-nitcracker** custom agent MUST then attach to the PR as the final, human-in-the-loop
  review layer — anchoring inline findings to specific lines and surfacing design-judgment
  calls separately from mechanical issues. Nitcracker's output is what a human actually reads;
  a human MUST NOT merge until it is attached.

**Rationale**: Multi-agent throughput is only safe if the work is structured so agents cannot
collide, and only trustworthy if independent agents check each other's output. Designing the
dependency graph up front — rather than discovering conflicts at merge time — is what makes
concurrent agent teams a net speedup instead of a source of race conditions and rework.

## Additional Constraints

Technology and dependency choices MUST be documented and justified against a concrete
requirement at the time they are introduced — recorded in the relevant implementation plan
rather than assumed. New runtime dependencies, frameworks, or external services MUST be
evaluated against Principle IV (Simplicity) before being added: prefer the standard library or an
already-adopted dependency unless the new one removes clearly more complexity than it adds.

Agent-authored commits, branches, and pull requests MUST NOT include credentials, API keys,
tokens, or other secret material (e.g. `.env` contents) under any circumstance. An agent that
would need a secret to complete a task MUST stop and surface this to a human rather than
embedding it.

Review and verification tooling (panel-of-judges seats, coverage checks, security checks, and
any future addition to the review pipeline) MUST default to simple, markdown-defined custom
subagents that require no installation and no paid service. The reusable default registration is
global (`~/.claude/agents/*.agent.md`), so the same review agents are available across every
repository instead of being redefined per project. A repository MAY additionally keep a
self-contained, project-local copy of any or all of these agents (this repo's `.claude/agents/`)
so the repo remains fully usable on its own — e.g. cloned onto a machine without the global
agents installed — without deleting or replacing the global copies. When both a global and a
local copy of the same agent exist, the local copy is authoritative for work done in this repo;
divergence between the two MUST be reconciled deliberately (update one from the other), not left
silently inconsistent. Adopting an external tool that requires a local install (a binary, a
package manager dependency, a Docker image) or a paid/metered service (API billing, pay-per-call,
or anything requiring funding an account or wallet) is an exception to this default and MUST be
explicitly approved by a human before being adopted or written into this constitution — it is
never a default choice an agent makes on its own, regardless of how well the tool fits the role.

## Development Workflow

Every change proposed via a pull request MUST state which core principles it touches and how it
complies, including what unit/integration/e2e coverage the task's design called for under
Principle III (Test Coverage as Design) and confirmation that coverage exists at every level
called for — not that it was written in any particular chronological order. Reviewers MUST
verify that required coverage is present and passing, and that any added complexity is justified
per Principle IV (Observability & Simplicity). A PR that cannot show this MUST be sent back for
rework rather than merged with the justification deferred to "a follow-up."

Every pull request MUST also state, per Principle I (Library-First), whether it adds, changes, or
removes any user-facing or developer-facing behavior and, if so, confirm that the relevant
README(s) and other project documentation were updated in the same change — or explicitly state
that no such behavior changed. Reviewers MUST verify this confirmation is accurate, not merely
present. A PR that changes behavior without a corresponding documentation update MUST be sent
back for rework rather than merged with the documentation deferred to "a follow-up."

Per Principle V, every feature's task breakdown MUST show its dependency graph (which tasks are
parallelizable, which are strictly sequential and why) before implementation agents are
dispatched. Every PR MUST record that CI was green (not merely made to appear green — see
Principle III on test suppression) before the panel-of-judges pass began, and that both the
panel-of-judges pass and **the-nitcracker** pass completed. A PR missing any of these records
MUST be sent back rather than merged on trust.

## Multi-Agent Review Pipeline & Worktree Policy

This section defines, concretely, how Principle V is executed day to day.

**1. Design-then-track gate.** A task node MUST complete design (spec → plan → task breakdown)
before it is tracked as a GitHub issue. Issues MUST NOT be opened for undesigned work; use
task-to-issue conversion only once a task has a spec-approved place in the dependency graph.

**2. Worktree and branch policy, by agent role:**
- **Read-only research/exploration agents** (codebase search, design review, spec analysis,
  cross-referencing) MUST run against the latest `main` worktree and MUST NOT create a new
  worktree or branch — there is nothing to isolate since they mutate nothing. These agents
  SHOULD be run as concurrently as possible (parallel subagents/forks) precisely because
  read-only work on a shared worktree carries no collision risk.
- **Write/implementation agents** (any agent that will create or modify files) MUST, by
  definition, create a fresh git worktree and a fresh branch scoped to exactly one task node
  before writing any code. One task node maps to one worktree and one branch — never shared
  across concurrent write tasks, so parallel implementers never collide on disk.
- A write task is not complete until its agent has opened a pull request on GitHub from that
  branch. A PR is the only valid end-output of a write task; there is no "done" state that
  skips opening one.

**3. Two-pass PR review gate.** Review and verification agents for a given PR MUST operate on
the exact same worktree and branch the implementing agent used — they MUST NOT create their own
worktree — since they are validating that implementer's actual working state, not a
reconstruction of it.
- **Precondition — green CI.** Pass 1 MUST NOT begin until the PR's CI is green: build, lint,
  and all coverage required under Principle III passing. Per Principle III, disabling, skipping,
  or marking a test pending/xfail to obtain a green run is NEVER an acceptable substitute for
  passing it. If the panel or the-nitcracker later discovers a run was greened this way, that
  MUST be raised as a blocking finding, not accepted as a passed gate.
- **Pass 1 — Panel of judges.** The panel consists of every dedicated custom review agent
  currently registered — panel size is not fixed at a specific number, it tracks whatever
  review agents exist at review time. Per the Additional Constraints section above, panel seats
  default to simple, markdown-defined subagents requiring no installation and no paid service,
  registered globally (`~/.claude/agents/*.agent.md`) so they are available in any repository, and
  additionally kept as self-contained project-local copies in this repo's `.claude/agents/` for
  portability — the same dual-registration mechanism `the-nitcracker` and `PR Walkthrough` already
  use. Invoke panel seats by name; which copy resolves is up to the invoking environment, and the
  local copy is authoritative for this repo if the two ever diverge. Each panel-seat agent MUST
  hold itself to the same rigor `the-nitcracker` does: a numbered pipeline run in a fixed order, a
  severity/verification gate where every claim is checked against actual evidence (not asserted),
  banned hedging vocabulary, a red-team self-check pass with zero new findings introduced during
  it, an explicit "what to refuse" list, a "what done looks like" checklist, and a mechanical
  PASS/BLOCKED gate line that is derived from the findings rather than asserted independently.
  The standing panel is:
  - **PR Walkthrough** (built-in, no setup) — architecture/design-fork seat: surfaces implicit
    bets and design forks for reviewer judgment.
  - **`spec-judge`** — spec/acceptance-criteria compliance seat: verifies the PR against its
    originating spec/plan/task line by line, checks verifiable factual/technical claims via
    WebSearch/WebFetch, and confirms that README/documentation updates required under Principle I
    (Library-First) are present and accurate for any user-facing or developer-facing behavior the
    PR adds, changes, or removes — a missing or stale doc update MUST be raised as a blocking
    finding, not deferred as a follow-up.
  - **`security-reviewer`** — security seat: manual OWASP-style review (injection, secrets,
    authz, deserialization, SSRF, crypto misuse) using only local read/grep/bash tooling.
  - **`coverage-reviewer`** — coverage-adequacy seat: confirms the task's declared `[Cov:...]`
    requirement is met with real (non-mocked-at-the-seam) tests, and that nothing was
    skipped/xfail'd to fake a green run.

  Paid or install-requiring tools (e.g. hosted review services requiring a GitHub App, or
  metered/pay-per-call APIs) MAY be added as additional panel seats in the future, but only
  after explicit human approval per the Additional Constraints policy above — none are adopted
  by default.

  If any panelist dissents from the group's assessment, that dissent MUST NOT be resolved by
  majority override or silent auto-block: it forces a reconciliation conversation among the
  panel until the dissent is either withdrawn or the finding it raised is addressed. Pass 1 is
  not complete while a dissent is unresolved. The panel's combined, reconciled judgment — not
  raw per-agent output — is what feeds Pass 2.
- **Pass 2 — the-nitcracker, human-in-the-loop attachment.** the-nitcracker runs last and
  attaches directly to the PR as the artifact a human reviewer reads: inline comments anchored
  to lines, a separate channel for design-judgment calls, and the narrative writeup — informed
  by the panel's Pass 1 findings, not produced in isolation from them.
- A human MUST merge only after both passes are attached to the PR. Neither pass may be
  skipped, reordered, or deferred to "a follow-up."

**4. Merge integration policy.** Safe concurrency during work does not by itself guarantee safe
integration at merge time.
- A write task's branch MUST be rebased onto the current tip of `main` before merge.
- If `main` has moved since the-nitcracker's Pass 2 attached, Pass 1 MUST be re-run against the
  rebased branch, and Pass 2 MUST be re-attached if the rebase produced any non-trivial diff
  beyond a clean replay.
- Merges to `main` MUST be serialized (one at a time, e.g. via a merge queue) so that two PRs
  are never integrated concurrently against a moving target.

## Governance

This constitution supersedes any conflicting team convention, style guide, or prior informal
practice. Amendments MUST be proposed in writing (a PR against this file), state the semantic
version bump and rationale, and be approved before merging. Versioning follows semantic
versioning applied to governance:

- **MAJOR**: Backward-incompatible governance changes — removing or redefining a principle.
- **MINOR**: Adding a new principle or materially expanding existing guidance.
- **PATCH**: Wording, clarification, or typo fixes with no semantic change.

All pull requests and code reviews MUST verify compliance with this constitution before
approval. Any complexity that deviates from these principles MUST be explicitly justified in the
PR or plan description; unjustified deviation is grounds for rejection. Amendments take effect
immediately upon merge and MUST update the version and `Last Amended` date below in the same
change.

**Version**: 3.3.0 | **Ratified**: 2026-07-30 | **Last Amended**: 2026-07-30
