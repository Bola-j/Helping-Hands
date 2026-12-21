# Phase 2 delivery and course readiness plan

Baseline: 17 December 2026. Recheck GitHub issue states and release evidence at each review. The current public demo is https://hh-live.belgiumcentral.cloudapp.azure.com . HTTPS, API readiness and antiforgery returned 200 during the readiness review. The deployment run is [here](https://github.com/Bola-j/Helping-Hands/actions/runs/49961293829). This establishes reachability only.

## Scope

Helping Hands coordinates fictional assistance delivered outside the platform. The API owns authorization and persistence. React serves role workspaces and Flutter serves beneficiaries and third-party requesters. Charity workflows remain on the web. Separate admin, charity and requester HTTPS entry points remain a Phase 2 acceptance target. The current Azure hostname alone does not demonstrate those hosts. Real payments, aid custody, PWA and public app stores are outside the agreed scope.

## Delivery sequence

| Step | Work | Exit evidence |
| --- | --- | --- |
| 1 | Reconcile feature contributions and backlog | Each student has two finished features with dedicated branches, individual commits, merged PRs and tests. Record actual links and gaps. Update [Project 5](https://github.com/users/Bola-j/projects/5) against acceptance. |
| 2 | Finish web acceptance for #210 and #218 | Review approved design against merged role workspaces, requester intake and progress. Run real API browser checks for registration, charity capacity and outcomes, coordinator review and requester access at phone, tablet and desktop sizes. |
| 3 | Verify mobile increment | Exercise beneficiary multi-need intake, progress and requester flows on available Android and iOS targets. Record device, build, accessibility and RTL results and any untested platforms. |
| 4 | Complete hosting acceptance for #49, #51, #62, #63 and #227 | Verify public HTTPS, private database and storage, protected configuration, migration, email delivery and paired backup restore in isolation. Record costs and teardown. Confirm Student Developer Pack eligibility separately. |
| 5 | Verify release #228 | Configure approved DNS and TLS for three role hosts. Test direct links, wrong-host guidance, unrelated-record denial, CSRF, session expiry and private evidence. Record actual results with release SHA and workflow links. Review failures before closing tickets. |
| 6 | Hold review and retrospective | Demonstrate the live release with fictional data. Commit dated notes with attendees, decisions, blockers and owners. Link tests, diagrams, backlog and feature evidence from README. |

## Working agreement

Create one branch per feature, commit actual work under each contributor's identity, open a PR after implementation and checks, and merge after review. Keep estimates and dates agreed by the team. Maintain milestone and sprint status in GitHub and record meeting summaries under docs. Use the [contribution workflow](phase1-contribution-workflow.md) for evidence. Each change needs relevant success and failure tests. API, web and Flutter CI results are linked from the release record. Never mark an unexecuted check passed.

## Open decisions

Confirm domain ownership and DNS, cross-host session behavior, deployment budget and student credits, available test devices and the course definition of mobile distribution. Record decisions with owners. Deployment and live data changes require the established backup procedure.
