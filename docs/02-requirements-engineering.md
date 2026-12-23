# Helping Hands — Requirements Engineering

## How we applied it
The BRD describes business goals, the PRD describes the product and the SRS records detailed requirements and acceptance scenarios. Here is how one request connects them.

```text
Business need → User need → System requirement → Use case → Test
Coordinate aid → Submit request → FR-007 / FR-009 → UC-003 → TC-003
```

## 1. Stakeholders
| Actor | Need in Helping Hands |
| --- | --- |
| Beneficiary | Submit a request and follow progress |
| Third-party requester | Submit on another person's behalf |
| Coordinator | Review needs, assign portions and review outcomes |
| Charity representative | Manage capacity and report assistance |

## 2. Functional requirements
These describe what the system does. Examples from the SRS follow.

| ID | Requirement | Where it applies |
| --- | --- | --- |
| FR-007 | Accept a beneficiary request | Web/mobile form and API |
| FR-009 | Require authority and sharing confirmations | Request form and API |
| FR-016 | Assign separately tracked portions | Coordinator matching and API |
| FR-020 | Allow recipients to report outcomes | Charity workspace and API |
| FR-034 | Complete only when all required need is fulfilled and accepted | Coordinator closure and API |

## 3. Non-functional requirements
These describe system qualities.

| ID | Example | How to check |
| --- | --- | --- |
| NFR-004 | Keyboard access, labels and readable content | Review forms with keyboard and labels |
| NFR-005 | Responsive layouts on different screen sizes | Check phone, tablet and desktop layouts |
| NFR-008 | Preserve decisions and history across restarts | Verify persistence in a controlled restart exercise |

Some requirements have proposed status and need further agreement or evidence.

## 4. Use case applied
UC-003 describes submitting and reviewing a request. The normal path is submission, coordinator review and classification. An alternative path is clarification or rejection with a reason. TC-003 includes checking missing confirmations.

## 5. Meeting connection
Sprint 1 covered the foundations for architecture, database, API, website and mobile. Sprint 2 covered feature expansion, documentation and delivery. The summaries record blockers and next steps.


## Sources
- docs/BRD.md, docs/PRD.md, docs/SRS.md
- docs/agile/scrum-meetings/sprint-1-summary.md
- docs/agile/scrum-meetings/sprint-2-summary.md
