---

description: "Task list template for feature implementation"
---

# Tasks: [FEATURE NAME]

**Input**: Design documents from `/specs/[###-feature-name]/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/

**Coverage (Constitution Principle III — Test Coverage as Design)**: Coverage is NOT optional and
is NOT gated on being written before implementation. Every task node below MUST declare, in its
own line, which of unit (U) / integration (I) / e2e (E) coverage its design requires — `None` is
allowed only for tasks that are genuinely non-functional (e.g. docs, formatting config) and MUST
be justified inline when used. A task is not complete until the coverage it declared exists and
passes; the order in which the test and the implementation were written is not a constitutional
concern.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] [Cov:U/I/E/None] Description (Owns: <files>; Depends-on: <task IDs or "none">)`

- **[P]**: Can run in parallel — requires disjoint `Owns` file sets and no unmet `Depends-on`
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- **[Cov:...]**: Which coverage levels this task's design requires (comma-separate multiple, e.g. `Cov:U,I`); `None` requires a one-clause justification in the description
- **Owns**: The exact files/modules this task creates or modifies — this is the ownership declaration Constitution Principle V requires for safe concurrent execution. Two tasks with overlapping `Owns` sets MUST NOT be marked `[P]`, regardless of story grouping.
- **Depends-on**: Task IDs this task consumes output from (models it reads, contracts it implements against, etc.). A task MUST be marked sequential (no `[P]`) relative to anything it depends on; it MUST NOT be marked sequential relative to anything it does not depend on merely for caution or convenience.
- Include exact file paths in descriptions

## Path Conventions

- **Single project**: `src/`, `tests/` at repository root
- **Web app**: `backend/src/`, `frontend/src/`
- **Mobile**: `api/src/`, `ios/src/` or `android/src/`
- Paths shown below assume single project - adjust based on plan.md structure

<!--
  ============================================================================
  IMPORTANT: The tasks below are SAMPLE TASKS for illustration purposes only.

  The /speckit-tasks command MUST replace these with actual tasks based on:
  - User stories from spec.md (with their priorities P1, P2, P3...)
  - Feature requirements from plan.md
  - Entities from data-model.md
  - Endpoints from contracts/

  Tasks MUST be organized by user story so each story can be:
  - Implemented independently
  - Tested independently
  - Delivered as an MVP increment

  Every generated task MUST carry a [Cov:...] tag and an (Owns: ...; Depends-on: ...)
  annotation per the Format above — this is what makes the dependency graph required by
  Constitution Principle V machine-checkable instead of just descriptive prose. A task
  with an empty Owns set or a vague Depends-on ("everything before it") MUST be reworked
  before being handed to an implementation agent.

  DO NOT keep these sample tasks in the generated tasks.md file.
  ============================================================================
-->

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization and basic structure

- [ ] T001 [Cov:None — scaffolding, no logic] Create project structure per implementation plan (Owns: repo root layout; Depends-on: none)
- [ ] T002 [Cov:None — scaffolding, no logic] Initialize [language] project with [framework] dependencies (Owns: package manifest; Depends-on: T001)
- [ ] T003 [P] [Cov:None — tooling config] Configure linting and formatting tools (Owns: lint/format config files; Depends-on: T001)

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before ANY user story can be implemented

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

Examples of foundational tasks (adjust based on your project):

- [ ] T004 [Cov:I] Setup database schema and migrations framework (Owns: migrations/, schema config; Depends-on: T002)
- [ ] T005 [P] [Cov:U,I] Implement authentication/authorization framework (Owns: src/auth/; Depends-on: T002)
- [ ] T006 [P] [Cov:I] Setup API routing and middleware structure (Owns: src/api/router.*; Depends-on: T002)
- [ ] T007 [Cov:U] Create base models/entities that all stories depend on (Owns: src/models/base.*; Depends-on: T004)
- [ ] T008 [Cov:U] Configure error handling and logging infrastructure (Owns: src/lib/errors.*, src/lib/logging.*; Depends-on: T002)
- [ ] T009 [Cov:None — config only] Setup environment configuration management (Owns: config/env.*; Depends-on: T002)

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - [Title] (Priority: P1) 🎯 MVP

**Goal**: [Brief description of what this story delivers]

**Independent Test**: [How to verify this story works on its own]

### Coverage for User Story 1

Coverage is designed alongside implementation, not deferred — list what each task below
requires and let the panel/nitcracker review confirm it exists before merge, per Constitution
Principle III. Sequencing (test-first vs. alongside vs. after) is an implementation choice.

- [ ] T010 [P] [US1] [Cov:I] Contract test for [endpoint] in tests/contract/test_[name].py (Owns: tests/contract/test_[name].py; Depends-on: T006)
- [ ] T011 [P] [US1] [Cov:E] Integration/e2e test for [user journey] in tests/integration/test_[name].py (Owns: tests/integration/test_[name].py; Depends-on: T006, T007)

### Implementation for User Story 1

- [ ] T012 [P] [US1] [Cov:U] Create [Entity1] model in src/models/[entity1].py (Owns: src/models/[entity1].py; Depends-on: T007)
- [ ] T013 [P] [US1] [Cov:U] Create [Entity2] model in src/models/[entity2].py (Owns: src/models/[entity2].py; Depends-on: T007)
- [ ] T014 [US1] [Cov:U,I] Implement [Service] in src/services/[service].py (Owns: src/services/[service].py; Depends-on: T012, T013)
- [ ] T015 [US1] [Cov:I] Implement [endpoint/feature] in src/[location]/[file].py (Owns: src/[location]/[file].py; Depends-on: T014, T010)
- [ ] T016 [US1] [Cov:U] Add validation and error handling (Owns: src/services/[service].py; Depends-on: T014)
- [ ] T017 [US1] [Cov:None — logging only, covered by T008's tests] Add logging for user story 1 operations (Owns: src/services/[service].py; Depends-on: T008, T014)

**Checkpoint**: At this point, User Story 1 should be fully functional, independently testable, and its declared coverage should be green

---

## Phase 4: User Story 2 - [Title] (Priority: P2)

**Goal**: [Brief description of what this story delivers]

**Independent Test**: [How to verify this story works on its own]

### Coverage for User Story 2

- [ ] T018 [P] [US2] [Cov:I] Contract test for [endpoint] in tests/contract/test_[name].py (Owns: tests/contract/test_[name].py; Depends-on: T006)
- [ ] T019 [P] [US2] [Cov:E] Integration/e2e test for [user journey] in tests/integration/test_[name].py (Owns: tests/integration/test_[name].py; Depends-on: T006, T007)

### Implementation for User Story 2

- [ ] T020 [P] [US2] [Cov:U] Create [Entity] model in src/models/[entity].py (Owns: src/models/[entity].py; Depends-on: T007)
- [ ] T021 [US2] [Cov:U,I] Implement [Service] in src/services/[service].py (Owns: src/services/[service2].py; Depends-on: T020)
- [ ] T022 [US2] [Cov:I] Implement [endpoint/feature] in src/[location]/[file].py (Owns: src/[location]/[file2].py; Depends-on: T021, T018)
- [ ] T023 [US2] [Cov:E] Integrate with User Story 1 components (if needed) (Owns: src/[location]/[file2].py; Depends-on: T015, T022)

**Checkpoint**: At this point, User Stories 1 AND 2 should both work independently, each with its declared coverage green

---

## Phase 5: User Story 3 - [Title] (Priority: P3)

**Goal**: [Brief description of what this story delivers]

**Independent Test**: [How to verify this story works on its own]

### Coverage for User Story 3

- [ ] T024 [P] [US3] [Cov:I] Contract test for [endpoint] in tests/contract/test_[name].py (Owns: tests/contract/test_[name].py; Depends-on: T006)
- [ ] T025 [P] [US3] [Cov:E] Integration/e2e test for [user journey] in tests/integration/test_[name].py (Owns: tests/integration/test_[name].py; Depends-on: T006, T007)

### Implementation for User Story 3

- [ ] T026 [P] [US3] [Cov:U] Create [Entity] model in src/models/[entity].py (Owns: src/models/[entity3].py; Depends-on: T007)
- [ ] T027 [US3] [Cov:U,I] Implement [Service] in src/services/[service].py (Owns: src/services/[service3].py; Depends-on: T026)
- [ ] T028 [US3] [Cov:I] Implement [endpoint/feature] in src/[location]/[file].py (Owns: src/[location]/[file3].py; Depends-on: T027, T024)

**Checkpoint**: All user stories should now be independently functional, each with its declared coverage green

---

[Add more user story phases as needed, following the same pattern]

---

## Phase N: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [ ] TXXX [P] [Cov:None — docs] Documentation updates in docs/ (Owns: docs/; Depends-on: none)
- [ ] TXXX [Cov:None — refactor, existing coverage must still pass] Code cleanup and refactoring (Owns: varies — split into per-file tasks if touching multiple owners; Depends-on: all prior tasks touching the same files)
- [ ] TXXX [Cov:I] Performance optimization across all stories (Owns: varies; Depends-on: all story phases)
- [ ] TXXX [P] [Cov:U] Additional unit tests (if gaps found) in tests/unit/ (Owns: tests/unit/; Depends-on: relevant implementation tasks)
- [ ] TXXX [Cov:I] Security hardening (Owns: varies; Depends-on: all story phases)
- [ ] TXXX [Cov:E] Run quickstart.md validation (Owns: none — validation only; Depends-on: all story phases)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories can then proceed in parallel (if staffed)
  - Or sequentially in priority order (P1 → P2 → P3)
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P2)**: Can start after Foundational (Phase 2) - May integrate with US1 but should be independently testable
- **User Story 3 (P3)**: Can start after Foundational (Phase 2) - May integrate with US1/US2 but should be independently testable

### Within Each User Story

- Coverage tasks and implementation tasks are peers in the same dependency graph — neither is
  required to precede the other chronologically; both must be Depends-on-correct and both must
  be green before the story's checkpoint is met (Constitution Principle III)
- Models before services (per `Depends-on`, not convention)
- Services before endpoints (per `Depends-on`, not convention)
- Core implementation before integration
- Story complete before moving to next priority

### Parallel Opportunities (the Task Dependency Graph)

This is the DAG Constitution Principle V requires made explicit: a task is `[P]` if and only if
its `Owns` set is disjoint from every other task's `Owns` set in the same batch AND its
`Depends-on` list is already satisfied. Do not mark a task sequential "to be safe" — if the
`Owns`/`Depends-on` declarations don't force it, it belongs in the parallel batch.

- All Setup tasks marked [P] can run in parallel (disjoint Owns, no cross-depends)
- All Foundational tasks marked [P] can run in parallel (within Phase 2)
- Once Foundational phase completes, all user stories can start in parallel (disjoint file ownership across stories is what makes this safe, not just team capacity)
- All coverage tasks for a user story marked [P] can run in parallel
- Models within a story marked [P] can run in parallel
- Different user stories can be worked on in parallel by different agents/worktrees, per the Constitution's worktree policy (one task node = one worktree = one branch for write agents)

---

## Parallel Example: User Story 1

```bash
# Launch all coverage tasks for User Story 1 together (disjoint Owns, satisfied Depends-on):
Task: "[Cov:I] Contract test for [endpoint] in tests/contract/test_[name].py (Owns: tests/contract/test_[name].py)"
Task: "[Cov:E] Integration/e2e test for [user journey] in tests/integration/test_[name].py (Owns: tests/integration/test_[name].py)"

# Launch all models for User Story 1 together (disjoint Owns):
Task: "[Cov:U] Create [Entity1] model in src/models/[entity1].py (Owns: src/models/[entity1].py)"
Task: "[Cov:U] Create [Entity2] model in src/models/[entity2].py (Owns: src/models/[entity2].py)"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL - blocks all stories)
3. Complete Phase 3: User Story 1 (coverage and implementation tasks dispatched per the DAG, not in a fixed test-then-code order)
4. **STOP and VALIDATE**: Confirm User Story 1's declared coverage is green and its independent test passes
5. Deploy/demo if ready

### Incremental Delivery

1. Complete Setup + Foundational → Foundation ready
2. Add User Story 1 → Validate coverage + independent test → Deploy/Demo (MVP!)
3. Add User Story 2 → Validate coverage + independent test → Deploy/Demo
4. Add User Story 3 → Validate coverage + independent test → Deploy/Demo
5. Each story adds value without breaking previous stories

### Parallel Multi-Agent Strategy

Per Constitution Principle V and the Multi-Agent Review Pipeline & Worktree Policy:

1. Read-only research/planning agents establish the graph above concurrently on the latest `main` worktree (no new worktree/branch needed since nothing is mutated)
2. Team/agents complete Setup + Foundational together
3. Once Foundational is done, dispatch each parallelizable task node to its own write agent, each in a fresh worktree + fresh branch scoped to that node:
   - Agent A: User Story 1 tasks
   - Agent B: User Story 2 tasks
   - Agent C: User Story 3 tasks
4. Each write agent's task node ends in a PR, which then goes through the two-pass review gate (panel of judges, then the-nitcracker) before merge
5. Stories complete and integrate independently, subject to the Constitution's merge integration policy (rebase before merge, serialized merges to `main`)

---

## Notes

- [P] tasks require disjoint `Owns` file sets and satisfied `Depends-on` — that is the whole rule, not "different files" as a rule of thumb
- [Cov:...] tags are mandatory per task; `None` requires an inline justification
- [Story] label maps task to specific user story for traceability
- Each user story should be independently completable and testable
- Confirm each task's declared coverage passes before considering it done — sequencing relative to implementation is not the concern, completeness is
- Commit after each task or logical group
- Stop at any checkpoint to validate story independently
- Avoid: vague tasks, undeclared or overlapping `Owns` sets between tasks marked `[P]`, cross-story dependencies that break independence, and `Cov:None` used without justification
