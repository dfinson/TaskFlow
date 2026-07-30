<!--
Sync Impact Report
==================
Version change: 1.1.0 → 1.2.0
Modified principles:
  - VI. Concurrent Multi-Agent Orchestration — clarified that the-nitcracker's review is
    specifically the final human-in-the-loop pass, occurring after a panel-of-judges
    spec-compliance pass (not a standalone diff review).
Added sections:
  - Multi-Agent Review Pipeline & Worktree Policy (new top-level section: GitHub issue
    tracking gate, read-only-research-on-main policy, write-task worktree/branch policy,
    and the two-pass PR review gate — panel of judges, then the-nitcracker).
Removed sections: none
Templates requiring follow-up:
  - .specify/templates/tasks-template.md — SHOULD be updated to express tasks as an explicit
    dependency graph (parallelizable vs. sequential) rather than a flat ordered list; not
    changed by this command per the constitution command's scope guard.
  - speckit-taskstoissues usage — teams should confirm task nodes are pushed to GitHub issues
    only once they've passed through design (spec → plan → tasks), per the new gate.
  - .specify/templates/plan-template.md — no changes required; reads constitution at runtime.
  - .specify/templates/spec-template.md — no changes required.
  - .specify/templates/checklist-template.md — no changes required.
Deferred items / TODOs:
  - No dedicated built-in "rubber duck" review agent exists in this environment, and the
    Verity MCP server is a fact-checking tool, not a reasoning-partner reviewer. The
    "panel of judges" pass below MUST be composed from general-purpose/Plan-type agents
    explicitly instructed to assess spec compliance, since no purpose-built agent covers
    this role yet.
-->

# TaskFlow Constitution

## Core Principles

### I. Library-First
Every feature MUST begin life as a standalone library, not code embedded directly in an
application entry point. Libraries MUST be self-contained, independently testable, and
documented well enough that a new contributor can use them without reading the rest of the
codebase. Libraries MUST have a clear, singular purpose — organizational-only libraries (empty
wrappers created purely to satisfy this rule) are not permitted.

**Rationale**: Isolating functionality into libraries keeps TaskFlow's features composable and
prevents logic from becoming entangled with any single interface (CLI, API, UI), which makes the
system easier to test, reuse, and reason about as it grows.

### II. CLI Interface
Every library MUST expose its functionality through a CLI in addition to any other interface.
The CLI MUST follow a text in/out protocol: input via stdin or arguments, normal output to
stdout, and errors to stderr with a non-zero exit code. Every CLI MUST support both a
human-readable output format and a JSON output format so results can be scripted and composed.

**Rationale**: A consistent text-based protocol makes every library independently scriptable and
debuggable, and keeps automation (tests, tooling, CI) decoupled from any particular UI layer.

### III. Test-First (NON-NEGOTIABLE)
Test-Driven Development is mandatory for all functional code. The cycle MUST be: write tests →
get them reviewed and approved → confirm the tests fail → implement until they pass → refactor
(Red-Green-Refactor). No implementation code may be merged without a preceding test that failed
for the right reason. This principle is non-negotiable and applies regardless of deadline
pressure.

**Rationale**: Writing tests first forces requirements to be explicit before code exists,
catches regressions immediately, and keeps the test suite from becoming an afterthought that is
retrofitted around implementation quirks.

### IV. Integration Testing
Integration tests are REQUIRED for: new library contract tests, any change to an existing
contract, inter-service or inter-library communication paths, and shared data schemas.
Integration tests in these focus areas MUST exercise real dependencies (real database, real
library boundary, real serialized payloads) rather than mocks, since the risk being tested is
exactly the interaction that a mock would hide.

**Rationale**: Unit tests verify logic in isolation, but most production failures in a
multi-library system happen at the seams between components — integration tests are the only
check that actually exercises those seams.

### V. Observability & Simplicity
All services and libraries MUST emit structured logs sufficient to reconstruct what happened
during a request or job without attaching a debugger. Because the CLI and library interfaces are
text-based, inputs and outputs MUST remain inspectable in plain text wherever feasible. Design
choices MUST start from the simplest solution that satisfies the current, real requirement
(YAGNI) — added complexity (new abstractions, services, dependencies) MUST be justified in the
relevant plan or PR description by a concrete need, not a speculative future one.

**Rationale**: A task-management system accumulates integrations and edge cases quickly;
keeping observability high and complexity low is what keeps it debuggable and maintainable as
scope expands.

### VI. Concurrent Multi-Agent Orchestration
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
  satisfies all stated acceptance criteria, using the **Verity MCP server** (`verity_verify`,
  `verity_deep_check`, `verity_batch`, `verity_agent`) to check any verifiable factual or
  technical claim introduced (e.g., claims about external APIs, libraries, or data) so that
  agent-authored claims are not taken on faith.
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
evaluated against Principle V (Simplicity) before being added: prefer the standard library or an
already-adopted dependency unless the new one removes clearly more complexity than it adds.
Security- and privacy-sensitive handling (credentials, user data, authentication) MUST follow the
project's stated security review process before merging, with no exceptions carved out for
expediency.

## Development Workflow

Every change proposed via a pull request MUST state which core principles it touches and how it
complies, including how Test-First (Principle III) was satisfied. Reviewers MUST verify that:
tests were present and demonstrably written before the corresponding implementation, integration
tests exist for any change in the Principle IV focus areas, and any added complexity is
justified per Principle V. A PR that cannot show this MUST be sent back for rework rather than
merged with the justification deferred to "a follow-up."

Per Principle VI, every feature's task breakdown MUST show its dependency graph (which tasks are
parallelizable, which are strictly sequential and why) before implementation agents are
dispatched. Every PR MUST record that the panel-of-judges pass and **the-nitcracker** pass both
completed (Verity MCP server invoked wherever a verifiable claim was introduced). A PR missing
either record MUST be sent back rather than merged on trust.

## Multi-Agent Review Pipeline & Worktree Policy

This section defines, concretely, how Principle VI is executed day to day.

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
- **Pass 1 — Panel of judges.** Multiple independent review agents assess the PR against its
  originating spec and acceptance criteria in parallel, checking verifiable claims via the
  Verity MCP server. Because no purpose-built "spec-compliance judge" agent exists yet in this
  environment, this panel MUST be composed from general-purpose/Plan-type agents explicitly
  instructed to verify spec match and acceptance-criteria satisfaction — not merely to review
  code style. The panel's combined judgment, not raw per-agent output, is what feeds Pass 2.
- **Pass 2 — the-nitcracker, human-in-the-loop attachment.** the-nitcracker runs last and
  attaches directly to the PR as the artifact a human reviewer reads: inline comments anchored
  to lines, a separate channel for design-judgment calls, and the narrative writeup — informed
  by the panel's Pass 1 findings, not produced in isolation from them.
- A human MUST merge only after both passes are attached to the PR. Neither pass may be
  skipped, reordered, or deferred to "a follow-up."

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

**Version**: 1.2.0 | **Ratified**: 2026-07-30 | **Last Amended**: 2026-07-30
