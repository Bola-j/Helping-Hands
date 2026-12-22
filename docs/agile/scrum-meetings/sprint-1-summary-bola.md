# Sprint 1 summary — Bola Ghaly

## Goal and scope

The Phase 1 goal was to establish the shared backend and coordinate a working fictional-data demo. Bola's responsibilities included requirements, API implementation, verification and Scrum coordination.

This summary follows the team's Phase 1 grouping. The shared [sprint summary](sprint-1-summary.md) identifies the participants and goal. Confirm exact meeting dates and individual review decisions with the team.

## Work completed

### Requirements and Scrum planning

Defined the business problem and documented the product and software requirements. The plans describe roles, request lifecycles, API dependencies and observable acceptance criteria. The contribution workflow connects work to individual branches, commits and reviews.

**Evidence** — [BRD](https://github.com/Bola-j/Helping-Hands/commit/9792709), [product requirements and design](https://github.com/Bola-j/Helping-Hands/commit/03c74db), [sprint planning](../../api-demo-scrum-roadmap.md), [contribution workflow](../../phase1-contribution-workflow.md).

### API foundation and local services

Established the .NET API foundation, authentication and antiforgery handling. Configured the local stack for PostgreSQL, private object storage and mail capture. The API owns persistence and checks the actor's permissions.

**Evidence** — [API foundation](https://github.com/Bola-j/Helping-Hands/commit/a9328bf), [local services](https://github.com/Bola-j/Helping-Hands/commit/50fa561), [session tests](https://github.com/Bola-j/Helping-Hands/commit/3db8dd6).

### Accounts and role access

Implemented beneficiary and charity registration, separate sign-in and logout, and role and record access checks. Charity applications require an authorized coordinator decision. Tests cover invalid registration, duplicate accounts and access restrictions.

**Evidence** — [Registration](https://github.com/Bola-j/Helping-Hands/commit/4c25df0), [authorization](https://github.com/Bola-j/Helping-Hands/commit/e180f4e), [registration tests](https://github.com/Bola-j/Helping-Hands/commit/f022db5), [charity review](https://github.com/Bola-j/Helping-Hands/commit/fc16db3).

### Catalog and request workflows

Connected versioned service standards to multi-need requests and review. Added role-scoped progress and explicit closure. Capacity updates and allocations use a shared locking protocol to protect against conflicting changes.

**Evidence** — [Catalog and requests](https://github.com/Bola-j/Helping-Hands/commit/53e5db2), [progress](https://github.com/Bola-j/Helping-Hands/commit/c761eed), [closure](https://github.com/Bola-j/Helping-Hands/commit/4b1ac71), [locking guide](../../postgres-allocation-locking.md).

### Verification and coordination

Added API CI and focused tests, reviewed integration dependencies and recorded the isolated backend rehearsal. The rehearsal covered registration, approvals, split allocation, evidence, review and closure using fictional data.

**Evidence** — [API CI](https://github.com/Bola-j/Helping-Hands/commit/6b15241), [P1-58 rehearsal](../../p1-58-backend-rehearsal.md), [Phase 1 closure plan](../../phase1-closure-and-phase2-plan.md).

## Challenges and resolutions

- **Role boundaries** — Separate beneficiary, charity and coordinator access. Verify ownership at the API and conceal unrelated protected records.
- **Concurrent changes** — Use version checks, transactions and PostgreSQL locking for capacity and allocation. Verify rollback and competing operations on isolated data.
- **Local service setup** — Use isolated Compose projects and HTTPS configuration for repeatable checks. Record which dependencies were actually exercised.

## Review and retrospective

Suggested demonstration

1. Register and sign in a fictional beneficiary.
2. Publish a standard, approve a fictional charity and submit a request.
3. Show authorized allocation, reported outcome review and explicit closure.
4. Open the rehearsal record and explain its API-client coverage.

The [rehearsal](../../p1-58-backend-rehearsal.md) records API and service results. Browser and mobile evidence have separate records. Record actual participant feedback, decisions and owners after the review.

## Next work

Refine Phase 2 requester permissions, client features, deployment and release evidence with the team. Keep live acceptance and distribution decisions visible in the delivery plan.

## Additional acceptance coverage

The Phase 1 work also covers versioned service standards, charity approval, individual request needs, role-scoped progress, private outcome evidence and explicit closure. The API regression record includes invalid input, access denial, stale versions, capacity conflicts and evidence recovery. The team coordinates schema and client changes with their respective contributors.

**Evidence** — [API regression #44](https://github.com/Bola-j/Helping-Hands/issues/44), [migration and recovery #46](https://github.com/Bola-j/Helping-Hands/issues/46), [full rehearsal #47](https://github.com/Bola-j/Helping-Hands/issues/47), [evaluation evidence #48](https://github.com/Bola-j/Helping-Hands/issues/48), [API CI #50](https://github.com/Bola-j/Helping-Hands/issues/50), [backend rehearsal #132](https://github.com/Bola-j/Helping-Hands/issues/132), [Playwright CI fix #201](https://github.com/Bola-j/Helping-Hands/issues/201) ([PR #202](https://github.com/Bola-j/Helping-Hands/pull/202)).
