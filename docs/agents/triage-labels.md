# Triage Labels

The skills speak in terms of two category roles (`bug`, `enhancement`) and five state roles. This file maps those roles to the actual label strings used in this repo's issue tracker. Category and state are orthogonal: an issue carries one category and one state at any time.

| Label in mattpocock/skills | Label in our tracker | Color     | Meaning                                  |
| -------------------------- | -------------------- | --------- | ---------------------------------------- |
| `bug`                      | `bug`                | `#d73a4a` | Something is broken                      |
| `enhancement`              | `enhancement`        | `#a2eeef` | New feature or improvement               |
| `needs-triage`             | `needs-triage`       | `#e11d21` | Maintainer needs to evaluate this issue  |
| `needs-info`               | `needs-info`         | `#fbca04` | Waiting on reporter for more information |
| `ready-for-agent`          | `ready-for-agent`    | `#0e8a16` | Fully specified, ready for an AFK agent  |
| `ready-for-human`          | `ready-for-human`    | `#0e8a16` | Requires human implementation            |
| `wontfix`                  | `wontfix`            | `#ffffff` | Will not be actioned                     |
| `spec`                     | `spec`               | `#6f42c1` | A decision record (spec)                 |
| `implement`                | `implement`          | `#fd7e14` | Implementation work                      |
| `done`                     | `done`               | `#20c997` | Successfully completed work              |

When a skill mentions a role (e.g. "apply the AFK-ready triage label"), use the corresponding label string from this table.

Edit the "Label in our tracker" column only when your tracker already uses those names, so each role maps onto a label that exists. Renaming a role here does not rename anything in your tracker, and any tool matching on the canonical string stops seeing the issues you label.

## Close reasons

Closed issues carry a close reason via a comment prefixed `Reason:`, posted before closing. Each close reason pairs with a terminal label:

| Close reason          | Meaning                                                                | Terminal label |
| --------------------- | ---------------------------------------------------------------------- | -------------- |
| `Reason: completed`   | Work is done (all checkboxes checked, code committed, tests pass).     | `done`         |
| `Reason: not planned` | Rejected or will not be actioned (superseded, obsolete, out of scope). | `wontfix`      |
| `Reason: duplicate`   | Duplicate of another issue (link the canonical issue in the comment).  | None           |

Never close without the reason comment.

## Label lifecycle

Category labels (`bug`, `enhancement`) are orthogonal to state labels (`ready-for-agent`, `done`, `wontfix`) and must be applied and preserved across the entire issue life cycle:

| Stage / Skill      | Label to apply                        | When                                                                                                                                                                                        |
| ------------------ | ------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Wayfinder map**  | Map inherits from decision type       | `/wayfinder` creates a `wayfinder:map` issue. Category set from first decision: `bug` if "something broken", `enhancement` if "new feature or improvement". Child tickets inherit category. |
| **Grilling**       | Category recorded in domain model     | `/grill-with-docs` records the distinction in decisions, GLOSSARY.md, ADRs.                                                                                                                 |
| **To-spec**        | Category label on spec issue          | `/to-spec` applies `bug` or `enhancement` alongside `ready-for-agent`.                                                                                                                      |
| **To-tickets**     | Category label on each ticket         | `/to-tickets` applies spec's category to every ticket alongside `ready-for-agent`.                                                                                                          |
| **Implement**      | Category preserved on ticket          | `/implement` preserves category.                                                                                                                                                            |
| **Implement-spec** | Category preserved across all tickets | `/implement-spec` reads category; no label operations.                                                                                                                                      |
| **Code-review**    | Category verified before approval     | `/code-review` checks ticket carries matching category.                                                                                                                                     |
| **Close**          | Terminal label matches category       | `Reason: completed` → `done` + category preserved. `Reason: not planned` → `wontfix` + category preserved.                                                                                  |

**Rule**: Every issue carries exactly one category (`bug` or `enhancement`) and exactly one state at all times. Category is set at issue/spec creation and remains immutable. State transitions are: `needs-triage` → `ready-for-agent` → `done` / `wontfix`. The category label must not change across state transitions.
