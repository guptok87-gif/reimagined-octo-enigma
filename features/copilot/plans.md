# Copilot Background Tasks Plan

## Overview

This document outlines the plan for assigning background tasks to GitHub Copilot. Background tasks allow Copilot to work autonomously on well-defined work items without requiring constant user interaction.

## Goals

- Enable Copilot to handle routine, well-scoped tasks independently
- Reduce manual developer overhead for repetitive or formulaic changes
- Improve iteration speed by parallelising Copilot work with human review

## Proposed Background Tasks

### 1. Bug Fixes

Assign Copilot to resolve issues that have a clear description, reproduction steps, and expected outcome. The agent investigates the codebase, implements a fix, and opens a pull request for review.

### 2. Dependency Updates

Copilot checks for outdated dependencies, updates them to the latest compatible versions, verifies that existing tests pass, and submits a pull request with a changelog summary.

### 3. Test Generation

For functions or modules with low or missing test coverage, Copilot generates unit and integration tests, following existing test patterns in the repository.

### 4. Documentation Updates

When code changes are merged, Copilot updates related documentation files (README, inline docs, API references) to reflect the new behaviour.

### 5. Code Refactoring

Copilot performs well-defined refactoring tasks such as extracting repeated logic into shared utilities, renaming symbols for clarity, or migrating deprecated API usage.

## Workflow

1. **Issue creation** — A developer creates a GitHub issue with a clear description and acceptance criteria.
2. **Assignment** — The issue is assigned to Copilot (via `@github-copilot` mention or label).
3. **Background execution** — Copilot works autonomously: reads the issue, explores the codebase, implements changes, runs validations.
4. **Pull request** — Copilot opens a pull request linked to the issue with a description of the changes made.
5. **Human review** — A developer reviews, requests changes if needed, and merges.

## Acceptance Criteria for a Task to be Assigned to Copilot

- The task is self-contained and does not require external system access beyond the repository.
- Expected inputs and outputs are clearly defined in the issue.
- There are existing tests or linting rules that Copilot can use to validate its changes.
- The scope is small to medium (ideally under 200 lines changed).

## Active Session Control

While Copilot is executing a background task, the developer retains full control over the active session. The following mechanisms are available:

### Pause

A developer can pause a running Copilot session at any time. Copilot saves its current state (files read, changes staged, next planned step) so that the session can be resumed without restarting from scratch.

### Resume

A paused session can be resumed by the same or a different developer. Copilot reads the saved state and continues from where it stopped.

### Cancel

A developer can cancel an active session entirely. Any uncommitted changes made by Copilot are discarded, and the working branch is reset to its pre-task state.

### Redirect

While a session is running, a developer can send a follow-up message to redirect Copilot. Examples:
- Narrow or expand the scope of the task.
- Provide clarifying context that changes the approach.
- Ask Copilot to skip a specific file or module.

Copilot incorporates the new instructions into its ongoing session without starting over.

### Inspect

At any point during execution, a developer can request a status summary. Copilot reports:
- Steps completed so far.
- Files modified and a diff summary.
- The next planned action.
- Any blockers or ambiguities encountered.

### Session Lifecycle States

| State       | Description                                              |
|-------------|----------------------------------------------------------|
| `queued`    | Task assigned; Copilot has not yet started.              |
| `running`   | Copilot is actively executing the task.                  |
| `paused`    | Execution suspended; state preserved.                    |
| `redirected`| Developer has sent new instructions; Copilot is adapting.|
| `completed` | Task finished; pull request opened.                      |
| `cancelled` | Session terminated; changes discarded.                   |
| `failed`    | Copilot encountered an unrecoverable error.              |

### Notifications

Copilot sends notifications to the developer on key lifecycle transitions (e.g., session started, blocked on ambiguity, pull request opened). Notifications are delivered via GitHub issue comments and, optionally, IDE notifications.

## Out of Scope

- Tasks requiring access to production systems or secrets not stored in the repository.
- Architectural decisions that require broad team alignment.
- Tasks with ambiguous or conflicting requirements.
