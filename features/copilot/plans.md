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

At any point during execution, a developer can request a status summary. Copilot responds with a structured report covering all aspects of the active session.

#### What the Inspect report contains

| Field                  | Description                                                                 |
|------------------------|-----------------------------------------------------------------------------|
| **Session ID**         | Unique identifier for the active task session.                              |
| **Current state**      | One of the lifecycle states (e.g., `running`, `paused`).                    |
| **Task description**   | The original issue title and a one-line summary of the goal.                |
| **Steps completed**    | Ordered list of actions taken so far (e.g., "read file X", "edited Y").     |
| **Files modified**     | List of files changed with a line-count diff summary (+/- lines).           |
| **Next planned action**| The immediate next step Copilot intends to take.                            |
| **Remaining steps**    | Estimated number of steps left to complete the task.                        |
| **Blockers**           | Any ambiguities, missing context, or errors that are preventing progress.   |
| **Elapsed time**       | How long the session has been running.                                      |

#### How to trigger an Inspect

There are three ways to request an Inspect report:

**1. Via GitHub issue comment**

Post a comment on the linked GitHub issue. Copilot monitors the issue thread and responds within seconds.

| Command | Effect |
|---------|--------|
| `@github-copilot inspect` | Full status report |
| `/inspect` | Shorthand alias; same output |
| `/inspect --short` | One-line summary (state + next action only) |
| `/inspect --diff` | Full status report plus a complete unified diff of all changes so far |

The response is posted as a follow-up comment on the same issue.

**2. Via IDE (VS Code / JetBrains)**

1. Open the **GitHub Copilot** side panel.
2. Navigate to the **Active Sessions** tab.
3. Select the running session.
4. Click **"Inspect"** (or press the keyboard shortcut `Ctrl+Shift+I` / `⌘+Shift+I` on macOS).

The report is displayed inline in the panel. Clicking any modified file opens the diff viewer.

**3. Automatic (proactive) Inspect**

Copilot sends Inspect-style updates automatically without any developer action. This keeps the team informed even when no one is actively watching the session.

##### When automatic updates fire

| Trigger | Condition | What is sent |
|---------|-----------|--------------|
| **Periodic update** | Every 15 minutes while the session is `running` | Full status report |
| **Blocker encountered** | Immediately when Copilot cannot proceed | Report with the blocker highlighted; session transitions to `paused` |
| **Milestone reached** | After completing a major phase (investigation → implementation → testing → validation) | Phase-completion summary with diff of changes made in that phase |
| **Session state change** | On every lifecycle transition | One-line notification plus full report |
| **Long idle** | If Copilot has not made progress for more than 5 minutes | Warning update asking for developer input |

##### Where automatic updates are delivered

Automatic updates are posted to all configured notification channels simultaneously:

1. **GitHub issue comment** — a new comment is added to the linked issue, mentioning the issue author and any assignees.
2. **Pull request (if open)** — a comment is added to the draft PR created by Copilot, so reviewers see progress inline.
3. **IDE notification** — a toast notification appears in VS Code / JetBrains with a link to the full report.
4. **Email** — if the developer has GitHub email notifications enabled for the repository, a digest email is sent for blocker and state-change triggers only (not periodic updates, to avoid noise).

##### Configuration

The behaviour of automatic updates is configurable per repository by creating or editing `.github/copilot-config.yml`. The full configuration block with all available options and their defaults is shown below.

```yaml
background_tasks:

  # -----------------------------------------------------------------
  # inspect — controls status report and notification behaviour
  # -----------------------------------------------------------------
  inspect:

    # How often (in minutes) Copilot posts a periodic progress update
    # while a session is in the `running` state.
    # Set to 0 to disable periodic updates entirely.
    # Minimum (if non-zero): 5. Maximum: 1440 (24 h).
    auto_update_interval_minutes: 15

    # Send a report immediately when Copilot encounters a blocker
    # that prevents it from continuing. The session transitions to
    # `paused` until a developer responds.
    notify_on_blocker: true

    # Send a phase-completion summary whenever Copilot finishes a
    # major phase (investigation, implementation, testing, validation).
    notify_on_milestone: true

    # Send a one-line notification (plus full report) on every session
    # lifecycle state change (queued → running, running → paused, etc.).
    notify_on_state_change: true

    # Send a warning update if Copilot has not made progress for longer
    # than `long_idle_threshold_minutes`.
    notify_on_long_idle: true

    # Number of minutes of no progress before an idle warning fires.
    # Only used when notify_on_long_idle is true.
    # Minimum: 1. Default: 5.
    long_idle_threshold_minutes: 5

    # -----------------------------------------------------------------
    # report_format — controls the content and verbosity of reports
    # -----------------------------------------------------------------
    report_format:
      # Include the full unified diff of all changes in every report.
      # Can produce large comments; use with caution on active PRs.
      include_diff: false

      # Maximum number of diff lines to include when include_diff is true.
      # Lines beyond this limit are truncated with a link to the full diff.
      max_diff_lines: 200

      # Include Copilot's internal reasoning / plan alongside the status.
      include_reasoning: false

    # -----------------------------------------------------------------
    # channels — where notifications and reports are delivered
    # -----------------------------------------------------------------
    channels:
      # GitHub issue comment: a new comment on the linked issue.
      # This channel is always enabled and cannot be turned off.
      github_issue: true

      # GitHub pull request comment: posted on the draft PR opened by
      # Copilot (if one exists). Useful for reviewers tracking progress.
      github_pr: true

      # IDE toast notification in VS Code / JetBrains with a deep link
      # to the full report. Requires the Copilot extension to be running.
      ide: true

      # Email digest via GitHub notification emails. To reduce noise,
      # email is only sent for `notify_on_blocker` and
      # `notify_on_state_change` triggers, never for periodic updates.
      email: false

    # -----------------------------------------------------------------
    # mention — GitHub handles to @-mention in issue/PR comments.
    # Defaults to the issue author and all current assignees.
    # Add additional handles here if other stakeholders need visibility.
    # -----------------------------------------------------------------
    mention:
      - "@issue-author"     # built-in token; resolves to the issue creator
      - "@assignees"        # built-in token; resolves to all issue assignees
      # - "@your-team"      # example: add a team handle for wider visibility
```

###### Field reference

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| `auto_update_interval_minutes` | integer | `15` | Minutes between periodic updates; `0` disables |
| `notify_on_blocker` | boolean | `true` | Fire immediately when a blocker is hit |
| `notify_on_milestone` | boolean | `true` | Fire on major phase completion |
| `notify_on_state_change` | boolean | `true` | Fire on every lifecycle state transition |
| `notify_on_long_idle` | boolean | `true` | Fire if no progress for N minutes |
| `long_idle_threshold_minutes` | integer | `5` | Idle threshold in minutes |
| `report_format.include_diff` | boolean | `false` | Append full diff to every report |
| `report_format.max_diff_lines` | integer | `200` | Truncation limit when `include_diff` is true |
| `report_format.include_reasoning` | boolean | `false` | Include Copilot's internal plan |
| `channels.github_issue` | boolean | `true` | Post to linked GitHub issue (always on) |
| `channels.github_pr` | boolean | `true` | Post to Copilot's draft PR |
| `channels.ide` | boolean | `true` | Send IDE toast notification |
| `channels.email` | boolean | `false` | Send GitHub email digest (blockers/state only) |
| `mention` | list | `["@issue-author", "@assignees"]` | Handles to @-mention in comments |

##### Opting out

To disable all automatic updates for a specific session, post the following comment on the issue:

```
/inspect --auto off
```

To re-enable:

```
/inspect --auto on
```

These per-session overrides take precedence over repository-level configuration.

#### Example Inspect output

```
Session: abc-1234  |  State: running  |  Elapsed: 4m 32s

Task: Fix null pointer exception in user authentication (#42)

Steps completed (3/7):
  ✓ Read issue description and reproduction steps
  ✓ Located relevant files: src/auth/middleware.ts, src/auth/session.ts
  ✓ Identified root cause: missing null check on line 87 of middleware.ts

Files modified (1):
  src/auth/middleware.ts  +3 / -1

Next action:
  Add guard clause for null session token and update related unit test.

Blockers:
  None

Estimated steps remaining: 4
```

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
