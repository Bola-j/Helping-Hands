# API release verification

## Release evidence

The fictional-data deployment of commit `bcd08d38a501be552ab509a8691a0903571751d4` completed in [deployment run 50851946646](https://github.com/Bola-j/Helping-Hands/actions/runs/50851946646). [Release verification](https://github.com/Bola-j/Helping-Hands/actions/runs/50851153987) passed for that commit. The deployment created and retained an encrypted paired backup, ran migrations, checked readiness and removed temporary network access. The environment is the Azure demo VM in Belgium Central. The operator is the repository owner. The migration history contained 14 entries.

On 21 December 2026 UTC, the public HTTPS API returned 200 for health and readiness. A fictional charity and beneficiary registered (201) and signed in (204). The charity uploaded a fictional PDF (201), downloaded identical bytes (200), and an unrelated signed-in account received 404. An anonymous download received 401. The smoke accounts and fictional attachment remain in the demo database for audit. No real aid data was used.

A separate fictional registration sent a welcome message through the production Gmail relay. The controlled inbox showed the message in Inbox at 17:49 UTC. Relay acceptance and inbox receipt are separate checks. Gmail is the approved demo transport, subject to account limits and filtering. Brevo remains an alternative requiring sender approval.

## Release controls

The release workflow waits for API, web and mobile checks for the same commit. Main requires a pull request and passing API and web checks, including for administrators. The production environment requires approval by the repository operator and permits protected branches. Deployment itself accepts only successful main releases or a confirmed manual dispatch from main. Self-approval is permitted for the single-operator demo; this does not constitute independent review.

The deployment builds commit-tagged images, backs up PostgreSQL and evidence together, encrypts and retains the backup for 90 days, then opens temporary restricted access and deploys over a pinned connection. A backup or upload failure stops deployment. Migration runs before the API is restarted. Readiness failure stops the release. Temporary access cleanup runs even on failure.

## Migration and rollback

Before a release, review migration SQL and compatibility with the previous API. Confirm the paired backup can be decrypted and record its artifact reference. API CI rehearses an empty install, an upgrade from the prior commit, a failed migration against an unreachable disposable database, and the previous API against the upgraded schema. See `.github/scripts/rehearse-release.sh` and the API verification job for results.

If migration fails, keep the API stopped and inspect the migration history and deployment logs. Do not retry blindly. If the previous API is compatible with the current schema, select its commit-tagged image and verify readiness before reopening access. Otherwise obtain operator approval for paired database and storage recovery using the procedure in [the Azure runbook](azure-deployment-plan.md). A code rollback alone does not reverse database changes. Verify application access and evidence before declaring recovery complete.

## Monitoring

Use the deployment run logs for release steps and the VM's Compose service logs for API, proxy and migration diagnostics. Check public `/health` and `/ready` after each release. Restrict log access and redact personal data and secrets before sharing. Record the commit, migration count, backup reference, operator and any limitations in the release issue.
