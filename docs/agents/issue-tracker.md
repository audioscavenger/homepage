# Issue tracker: GitHub (MCP)

Issues and specs for this repo live as GitHub issues. Use the official **GitHub MCP server** (`github_*` tools) for all operations. This file mirrors `issue-tracker-github.md` but describes the MCP tool surface, which differs from the `gh` CLI in three ways:

1. **Consolidated tools**: most operations are `*_read` / `*_write` tools with a `method` parameter, not individual commands.
2. **Native sub-issues**: GitHub MCP supports sub-issues via `issue_read get_sub_issues` / `get_parent` and `issue_write create` / `update` with a `parent` parameter.
3. **Close reasons**: use the `state_reason` field on close (`completed`, `not_planned`, `reopened`) instead of a comment-then-close pattern.

## Conventions

### Tool reference

| Operation               | MCP tool      | method                                       | Key params                                                                                    |
| ----------------------- | ------------- | -------------------------------------------- | --------------------------------------------------------------------------------------------- |
| Create issue            | `issue_write` | `create`                                     | `title`, `body`, `labels`, `assignees`, `milestone`, `parent`                                 |
| Read issue              | `issue_read`  | `get`                                        | `issue_number`                                                                                |
| List issues             | `list_issues` | (dedicated tool)                             | `state`, `labels`, `page`, `perPage`                                                          |
| Read comments           | `issue_read`  | `get_comments`                               | `issue_number`                                                                                |
| Add comment             | `issue_write` | `update`? — **use `add_issue_comment` tool** | `issue_number`, `body`                                                                        |
| Update issue            | `issue_write` | `update`                                     | `issue_number`, `title`, `body`, `state`, `labels`, `assignees`, `milestone`, `parent`        |
| Add labels              | `issue_write` | `update` with `labels`                       | `issue_number`, `labels` (names)                                                              |
| Remove label            | `issue_write` | `update` with `labels` (omitted)             | `issue_number`, `labels` (names)                                                              |
| Close issue             | `issue_write` | `update`                                     | `issue_number`, `state: "closed"`, `state_reason: "completed" \| "not_planned" \| "reopened"` |
| Reopen issue            | `issue_write` | `update`                                     | `issue_number`, `state: "open"`                                                               |
| Get sub-issues          | `issue_read`  | `get_sub_issues`                             | `issue_number`                                                                                |
| Get parent issue        | `issue_read`  | `get_parent`                                 | `issue_number`                                                                                |
| Get labels on issue     | `issue_read`  | `get_labels`                                 | `issue_number`                                                                                |
| Get assignee candidates | —             | —                                            | use `list_repository_collaborators`                                                           |

**Gotcha**: `add_issue_comment` is a separate tool, not a method on `issue_write`. Use `add_issue_comment({ owner, repo, issue_number, body })`.

### Close reasons

GitHub MCP uses the `state_reason` field on the `issue_write update` call. Always include it when closing:

- `state_reason: "completed"` — work is done (all checkboxes checked, code committed, tests pass).
- `state_reason: "not_planned"` — rejected or will not be actioned (superseded, obsolete, out of scope).
- `state_reason: "reopened"` — not a close reason; used when reopening a closed issue.

Never close without `state_reason`. See `triage-labels.md` for close-reason definitions.

### Label reference

| Operation         | MCP tool    | method           | Key params                                                   |
| ----------------- | ----------- | ---------------- | ------------------------------------------------------------ |
| Get repo label    | `get_label` | (dedicated tool) | `owner`, `repo`, `name`                                      |
| List repo labels  | —           | —                | **no MCP list method**; fall back to `gh label list` CLI     |
| Create repo label | —           | —                | **no MCP create method**; fall back to `gh label create` CLI |
| Update repo label | —           | —                | **no MCP update method**; fall back to `gh label edit` CLI   |
| Delete repo label | —           | —                | **no MCP delete method**; fall back to `gh label delete` CLI |

**Gotcha**: GitHub MCP has no label list/create/update/delete methods. Use the `gh` CLI for label management. `get_label` only verifies a single label exists by name.

### Issue types (GitHub-specific)

| Operation         | MCP tool            | method      | Key params      |
| ----------------- | ------------------- | ----------- | --------------- |
| List issue types  | `list_issue_types`  | (dedicated) | `owner`, `repo` |
| List issue fields | `list_issue_fields` | (dedicated) | `owner`, `repo` |

Use these when the repo uses custom issue types (e.g., "Task", "Bug", "Feature").

### Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats external PRs as feature requests; `/triage` reads this flag.)_

When set to `yes`, PRs run through the same labels and states as issues:

| Operation          | MCP tool                    | method                                                        | Key params                                       |
| ------------------ | --------------------------- | ------------------------------------------------------------- | ------------------------------------------------ |
| List PRs           | `list_pull_requests`        | (dedicated)                                                   | `state`, `milestone`, `sort`                     |
| Read PR            | `pull_request_read`         | `get`                                                         | `pullNumber`                                     |
| Read PR diff       | `pull_request_read`         | `get_diff`                                                    | `pullNumber`                                     |
| Read PR files      | `pull_request_read`         | `get_files`                                                   | `pullNumber`                                     |
| Read PR comments   | `pull_request_read`         | `get_comments`                                                | `pullNumber`                                     |
| Read PR reviews    | `pull_request_read`         | `get_reviews`                                                 | `pullNumber`                                     |
| Create PR          | `create_pull_request`       | (dedicated)                                                   | `title`, `head`, `base`, `body`, `labels`        |
| Update PR          | `update_pull_request`       | (dedicated)                                                   | `pullNumber`, `title`, `body`, `state`, `labels` |
| Merge PR           | `merge_pull_request`        | (dedicated)                                                   | `pullNumber`, `merge_method`                     |
| Add reviewers      | —                           | —                                                             | use `gh pr edit --add-reviewer`                  |
| PR review (inline) | `pull_request_review_write` | `create` / `add_comment_to_pending_review` / `submit_pending` | `pullNumber`, `comments`                         |

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: resolve with `pull_request_read get 42` and fall back to `issue_read get 42`.

## When a skill says "publish to the issue tracker"

Create a GitHub issue via `issue_write({ method: "create", title, body, labels, assignees, milestone, parent })`. For sub-issues, include `parent: <parent_issue_number>`.

## When a skill says "fetch the relevant ticket"

Read it as `issue_read({ method: "get", issue_number })`. The issue object includes `labels`, `assignees`, `milestone`, `state`, `comments` (count). Read the conversation with `issue_read({ method: "get_comments", issue_number })`.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. Create with `issue_write({ method: "create", title, body, labels: ["wayfinder:map"] })`.
- **Child ticket**: an issue linked to the map as a GitHub **sub-issue** (native). Create with `issue_write({ method: "create", title, body, labels: ["wayfinder:task"], parent: <map_number> })`. Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: GitHub's **native issue dependencies** are separate from sub-issues. Add an edge with `issue_write({ method: "update", issue_number: <child>, blocked_by: [<blocker_numbers>] })` — _not yet in MCP; fall back to `gh issue edit --add-blocked-by` or a `Blocked by: #<n>, #<n>` line at the top of the child body_. A ticket is blocked while any listed blocker is still open, and unblocked once every blocker is closed.
- **Frontier query**: list the map's open sub-issues with no assignee and no open blocker, in map order; the first wins. `issue_read({ method: "get_sub_issues", issue_number: <map_number> })` returns the sub-issues; filter client-side for `state: "open"`, no assignee, no open blocker.
- **Claim**: `issue_write({ method: "update", issue_number, assignees: ["@me"] })`, the session's first write.
- **Resolve**: `add_issue_comment({ issue_number, body: "<answer>" })`, then `issue_write({ method: "update", issue_number, state: "closed", state_reason: "completed" })`, then append a context pointer (gist + link) to the map's Decisions-so-far.

## Tool discovery gotchas

The following read tools do **not** have a bare `list` method. An agent pattern-matching the dominant convention ("consolidated read tool → `method: 'list'`") will hit a validation error on these.

| Tool                | Has `list` method?                                                     | Use instead                              |
| ------------------- | ---------------------------------------------------------------------- | ---------------------------------------- |
| `issue_read`        | ✅ `get_sub_issues`, `get_parent`, `get_labels`, `get_comments`, `get` | dedicated `list_issues` tool for listing |
| `pull_request_read` | ✅ `get`, `get_diff`, `get_files`, `get_comments`, `get_reviews`       | dedicated `list_pull_requests` tool      |
| `get_label`         | ❌ no `list`                                                           | `gh label list` (CLI fallback)           |

### Read tools that DO have a `list` (or `list_*`) method

| Tool                            | methods                                  |
| ------------------------------- | ---------------------------------------- |
| `list_issues`                   | dedicated tool for listing issues        |
| `list_pull_requests`            | dedicated tool for listing PRs           |
| `list_issue_types`              | dedicated tool for listing issue types   |
| `list_issue_fields`             | dedicated tool for listing issue fields  |
| `list_repository_collaborators` | dedicated tool for listing collaborators |
| `list_releases`                 | dedicated tool                           |
| `list_tags`                     | dedicated tool                           |
| `list_branches`                 | dedicated tool                           |
| `list_commits`                  | dedicated tool                           |
| `search_issues`                 | dedicated tool                           |
| `search_pull_requests`          | dedicated tool                           |
| `search_repositories`           | dedicated tool                           |
| `search_code`                   | dedicated tool                           |
| `search_commits`                | dedicated tool                           |
| `search_users`                  | dedicated tool                           |

### Label operations needed by Matt Pocock skills

| Skill             | Needs `label_read`?                                              | Needs `label_write`?                   | Why                                                                   |
| ----------------- | ---------------------------------------------------------------- | -------------------------------------- | --------------------------------------------------------------------- |
| `/wayfinder`      | ✅ verify `wayfinder:*` labels exist before creating map/tickets | ✅ create missing `wayfinder:*` labels | Five canonical labels must exist before map creation                  |
| `/implement`      | —                                                                | —                                      | Fetches tickets by reference; no label operations                     |
| `/implement-spec` | —                                                                | —                                      | Consumes published tickets; closes via `update` + `add_issue_comment` |
| `/to-spec`        | ✅ verify `ready-for-agent` exists                               | ✅ create `ready-for-agent` if missing | Applies `ready-for-agent` triage label to published spec              |
| `/to-tickets`     | ✅ verify `ready-for-agent` exists                               | ✅ create `ready-for-agent` if missing | Applies `ready-for-agent` triage label to each published ticket       |

**Note**: Since GitHub MCP has no label create/update/delete, these skills must fall back to the `gh` CLI for label management. The `get_label` tool can verify a label exists by name.
