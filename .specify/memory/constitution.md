<!--
Sync Impact Report

- Version change: N/A (template) → 0.1.0
- Modified principles: N/A (template) → Established 7 MacSnap principles
- Added sections: Product Scope, Engineering Standards
- Removed sections: None
- Templates requiring updates:
  - ✅ updated: .specify/templates/plan-template.md
  - ✅ updated: .specify/templates/tasks-template.md
  - ✅ updated: .specify/templates/spec-template.md
- Follow-up TODOs (deferred):
  - TODO(RATIFICATION_DATE): initial adoption date not recorded yet
  - TODO(DOCS): add README.md + CHANGELOG.md once repo content lands
-->

# MacSnap Constitution

## Core Principles

### I. Reliability First (Zero Crashes)
- MacSnap MUST not crash. Errors MUST be caught, logged, and surfaced as non-blocking notifications.
- The app MUST remain usable even when permissions are missing or window enumeration fails.
- Failure modes MUST degrade safely (no partial/incorrect tiling).

Rationale: A window manager is always-on; crashes and blocking errors break trust.

### II. Deterministic Tiling
- Given identical inputs, layout computation MUST produce identical window frames.
- Core layout math and assignment MUST be implemented as pure functions.
- Hot paths MUST not depend on non-deterministic ordering (e.g., unstable window lists).

Rationale: Determinism makes behavior predictable, debuggable, and testable.

### III. User-Initiated Resize Only
- MacSnap MUST NOT resize windows unless the user initiates a snap/tiling action.
- Background activity MUST NOT change window frames (no polling-based reshuffles).

Rationale: Unprompted resizing feels buggy and undermines user control.

### IV. Purposefully Small Scope (Just Works)
- The product MUST prioritize "it just works" behavior over feature sprawl.
- Non-goals are non-negotiable:
	- No nested layouts.
	- No "spaces manager".
	- No automation around macOS full-screen (green button) entry/exit.
- Snap groups with more than 4 windows MUST do nothing (no reshuffle).

Rationale: Fewer features enables reliability and a crisp UX.

### V. UX Consistency (Equal Splits)
- For 2 windows: MUST be a 50/50 split.
- For 3 windows: MUST be equal-sized within the chosen region strategy.
- For 4 windows: MUST be equal-sized.
- "Maximize" MUST fill the visible screen area (respect notch/menu bar/dock) without entering macOS full-screen.

Rationale: Consistent rules build muscle memory.

### VI. Test Discipline (Non-Negotiable for the Layout Engine)
- Core tiling math and layout assignment MUST be unit-tested (pure functions).
- Integration tests MUST cover permission state + basic window enumeration (where feasible).
- Every bug fix affecting layout MUST include a regression test for the layout engine.

Rationale: Determinism + tests are how we sustain "zero crashes" velocity.

### VII. Privacy-First, Local-Only
- MacSnap MUST be local-only: no network calls.
- MacSnap MUST request only minimum permissions required (Accessibility).
- MacSnap MUST NOT record keystrokes.
- MacSnap MUST NOT persist or log window titles beyond what is required for operation.

Rationale: Window tooling is sensitive; least-privilege and local-only are required.

## Product Scope

### Goals

- Deliver a fast, reliable macOS window tiling tool with snap zones (left/right/top).
- Support auto reflow up to 4 windows per display.

### Non-Goals

- No nested layouts.
- No "spaces manager".
- No macOS full-screen (green button) entry/exit automation.
- No changes for >4 windows in the same snap group (must do nothing).

## Engineering Standards

### Performance

- Snap response MUST feel instant: target <50ms for layout computation and <150ms end-to-end on typical machines.
- Polling is discouraged; prefer event-driven hooks.
- Avoid heavy accessibility queries in hot loops; cache window metadata where safe.

### Error Handling

- All errors MUST be caught and logged.
- User-visible failures MUST be surfaced as non-blocking notifications.

### Documentation

- README MUST cover install, permissions, how snapping works, and troubleshooting.
- The project MUST keep a changelog and a short "known limitations" section.

## Governance
<!-- Example: Constitution supersedes all other practices; Amendments require documentation, approval, migration plan -->

- This constitution supersedes all other project practices.
- Every feature spec and plan MUST include a "Constitution Check" section confirming compliance.
- Any change that affects layout behavior MUST document:
	- Determinism expectations (same inputs → same frames)
	- UX rules (2/3/4 window equal sizing)
	- The >4 windows no-op rule
	- Tests added/updated to enforce the behavior
- Amendments:
	- MUST include a rationale and explicit impact assessment.
	- MUST update dependent templates under .specify/templates/ when requirements or gates change.
	- MUST follow semantic versioning:
		- MAJOR: breaking governance changes or principle redefinitions.
		- MINOR: new principle/section or materially expanded requirements.
		- PATCH: clarification/wording fixes.
- Reviews MUST reject work that violates:
	- Local-only/no-network policy
	- User-initiated resize-only policy
	- >4 windows no-op policy
	- Required tests for layout engine changes

**Version**: 0.1.0 | **Ratified**: TODO(RATIFICATION_DATE): set when initially adopted | **Last Amended**: 2026-01-15
