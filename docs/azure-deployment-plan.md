# Azure discussion deployment

This plan covers the initial fictional-data release tracked by #49. Implementation is tracked by #227, #51, #62 and #63. The redesigned three-host release remains in #228.

## Hosting and budget

Use Azure for Students in Belgium Central with a B2als_v2 Linux VM, a 64 GiB Standard SSD and a Standard static IPv4 address with an Azure DNS label. The estimated compute cost for 360 hours is $15.55, plus disk, IP, traffic, disk operations and taxes. The project budget is $25. Sweden Central was blocked by the subscription's allowed-region policy. Verify region availability, quota, current prices and remaining credit before provisioning. Cost alerts at $15, $20 and $25 are notifications and do not stop spending.

The student portal showed $100 credit expiring on 22 February 2027. The agreed teardown date is 1 January 2027. Confirm the final backup and restore before deleting the demo resource group. Deallocation alone can leave disk and IP charges.

## Runtime

Docker Compose runs the .NET API, existing React website, PostgreSQL 17 and private SeaweedFS S3. Caddy serves HTTPS on the Azure hostname and proxies API requests on the same origin. The DNS label depends on availability. Ports 80 and 443 are public; SSH is restricted to approved source addresses. Database and storage ports stay internal. Preserve secure cookies, antiforgery, authorization and persistent ASP.NET Data Protection keys.

Use Brevo Free authenticated SMTP on port 587 for online reminders, subject to sender approval and a real inbox delivery test. The Azure hostname cannot be used to authenticate email DNS. Mailpit remains local and private. Never use real aid data.

## Releases and recovery

GitHub Actions runs software checks on main. The release workflow verifies those checks. After that workflow succeeds for a `main` commit, the deployment workflow builds images for the same commit, creates an encrypted paired database/evidence backup, retains it as a 90-day workflow artifact, and deploys over pinned SSH. A failed backup or artifact upload blocks deployment. GitHub-hosted runner addresses change, so the deployment temporarily allows SSH from the current runner address and removes the rule afterward. Never open SSH to the entire internet. Store credentials in protected secrets and runtime configuration outside the repository and images.

Back up PostgreSQL and SeaweedFS together before each deployment, reset and teardown. Coordinate writes for a consistent backup, encrypt the download to the operator's computer, and verify a paired restore in an isolated environment. Stop a release if migration fails. Roll back application images only when compatible with the database; otherwise follow the verified recovery procedure.

First setup seeds an operator-selected coordinator. A demo-only reset clears all accounts, records and evidence after backup and confirmation, runs migrations and prompts for new coordinator credentials. Store fictional account credentials in `.local/demo-credentials.txt` with restricted file permissions, excluded from Git and Docker builds. Keep infrastructure secrets separate. Seed and reset commands still need implementation and tests.

## Implementation status

`infra/azure/main.bicep` defines the VM and networking. The Belgium Central deployment succeeded and the VM reported running. TCP connectivity to port 22 was verified. The resource group's metadata remains in Sweden Central, while the deployed resources are in Belgium Central. Docker Engine 29.10.2 and Compose 5.8.1 were installed and the Docker service reported active. The $25 budget has notification thresholds at 60%, 80% and 100%. An initial application deployment exists, but the live site has not yet been updated to the latest merged web commit. Automated release deployment is configured in GitHub Actions and must be verified after this workflow change is merged. Email delivery, paired restore, live security checks, and three-host DNS/TLS remain open acceptance work.

## Production containers

`compose.production.yaml` runs Caddy, the web image, API, PostgreSQL and private SeaweedFS. Only Caddy publishes ports. The API trusts forwarded headers from Caddy's fixed internal address. Check that the Compose subnet does not overlap another network on the VM. The database, object store, Caddy certificates and API data protection keys use named volumes.

Build the API from `Dockerfile`, the web image from `web/Dockerfile` with target `production`, and the migration image from `infra/docker/migrations.Dockerfile`. Build commit-tagged images during deployment and transfer them to the VM over SSH. Copy the production environment example to a protected, Git-ignored file on the VM and replace every placeholder. Use an approved Brevo sender and SMTP key. Use unique alphanumeric values for the database password and S3 keys.

Before each release, back up PostgreSQL and SeaweedFS together and verify recovery. From the repository deployment directory, load the environment file explicitly with `--env-file` and select `-f compose.production.yaml`. Pull the selected images, run `run --rm migrate`, and start the stack with `up -d` only if migration succeeds. Keep the Caddyfile in its repository-relative location.

The production Compose configuration and images were tested with disposable local PostgreSQL and SeaweedFS instances. Migration, web, API readiness, private bucket initialization and trusted forwarded HTTPS passed. Caddy configuration validation passed. The initial production deployment is recorded in GitHub Actions run #49961293829. At the 20 December 2026 check, the live page still served the 17 December web bundle, which predates PR #237. Public HTTPS is reachable, while the proposed role subdomains do not resolve. Email delivery, production coordinator seed status, paired restore, live security checks and three-host DNS/TLS still need verification.

## Release setup

For ordinary releases, the successful `Release` workflow on `main` triggers deployment automatically for the same commit. The workflow creates a paired encrypted backup before migration, uploads the encrypted archive as a 90-day workflow artifact, and proceeds only if backup creation and upload succeed. The repository variable `AGE_BACKUP_RECIPIENT` contains the public age recipient. The private age identity remains outside GitHub and is required to restore downloaded artifacts. A manual dispatch remains available for a separately confirmed deployment and first-install setup. Use `initial` only for an empty installation.

The release identity is federated to the repository's `main` branch and has Network Contributor access scoped to the demo network security group. The deployment job temporarily permits SSH from the runner's IPv4 address and removes the rule afterward. Check for a leftover `ssh-release-*` rule if a runner is interrupted. The dedicated deployment user has Docker access, which is equivalent to root access on the VM. SSH host verification uses the key retrieved through Azure.

### Brevo configuration

In Brevo, verify a sender under **Senders, Domains & Dedicated IPs**, then open **Settings → SMTP & API → SMTP**. Copy the SMTP login and generate a standard SMTP key. Save the key securely when Brevo displays it.

From PowerShell in the repository, run `./scripts/configure-production.ps1`. Enter the SMTP login, verified sender address and SMTP key at the prompts. The key is hidden. The script generates database and storage passwords and installs the configuration on the VM with restricted permissions. It refuses to overwrite an existing configuration. Never paste the key into chat or commit it.

### Backups and deployment

The local age identity is stored at `~/.config/age/helping-hands.txt`. Keep a secure recovery copy outside the repository. Automatic deployments create paired encrypted snapshots and retain them as workflow artifacts for 90 days. The existing `./scripts/backup-production.ps1` remains available for a manually downloaded and locally verified copy. It briefly stops the API and object store, creates a paired encrypted snapshot, downloads it to the local Documents folder and verifies the archive can be decrypted. Keep the identity and encrypted backups safe.

Merge reviewed changes to `main` and wait for the Release workflow to succeed. The automatic deployment should then build the matching images, create and retain the encrypted pre-deployment backup, run migrations, start the stack and check API readiness. If deployment fails after backup creation, download the encrypted artifact from that workflow run and retain it with the private age identity. The manually dispatched path still asks for an explicit backup reference and confirmation.

If migration or readiness fails, inspect the deployment before restarting the API. Restore the paired backup when required. Verify public HTTPS and actual Brevo inbox delivery after deployment. Coordinator seeding remains a separate implementation task.
