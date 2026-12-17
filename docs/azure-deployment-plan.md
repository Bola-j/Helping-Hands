# Azure discussion deployment

This plan covers the initial fictional-data release tracked by #49. Implementation is tracked by #227, #51, #62 and #63. The redesigned three-host release remains in #228.

## Hosting and budget

Use Azure for Students in Belgium Central with a B2als_v2 Linux VM, a 64 GiB Standard SSD and a Standard static IPv4 address with an Azure DNS label. The estimated compute cost for 360 hours is $15.55, plus disk, IP, traffic, disk operations and taxes. The project budget is $25. Sweden Central was blocked by the subscription's allowed-region policy. Verify region availability, quota, current prices and remaining credit before provisioning. Cost alerts at $15, $20 and $25 are notifications and do not stop spending.

The student portal showed $100 credit expiring on 22 February 2027. The agreed teardown date is 1 January 2027. Confirm the final backup and restore before deleting the demo resource group. Deallocation alone can leave disk and IP charges.

## Runtime

Docker Compose runs the .NET API, existing React website, PostgreSQL 17 and private SeaweedFS S3. Caddy serves HTTPS on the Azure hostname and proxies API requests on the same origin. The DNS label depends on availability. Ports 80 and 443 are public; SSH is restricted to approved source addresses. Database and storage ports stay internal. Preserve secure cookies, antiforgery, authorization and persistent ASP.NET Data Protection keys.

Use Brevo Free authenticated SMTP on port 587 for online reminders, subject to sender approval and a real inbox delivery test. The Azure hostname cannot be used to authenticate email DNS. Mailpit remains local and private. Never use real aid data.

## Releases and recovery

GitHub Actions runs software checks on main. The release workflow verifies those checks. The deployment workflow builds commit-tagged images and transfers them over pinned SSH using a dedicated account and key after backup confirmation. GitHub-hosted runner addresses change; choose a restricted network access mechanism before enabling CD. Never open SSH to the entire internet. Store credentials in protected secrets and runtime configuration outside the repository and images.

Back up PostgreSQL and SeaweedFS together before each deployment, reset and teardown. Coordinate writes for a consistent backup, encrypt the download to the operator's computer, and verify a paired restore in an isolated environment. Stop a release if migration fails. Roll back application images only when compatible with the database; otherwise follow the verified recovery procedure.

First setup seeds an operator-selected coordinator. A demo-only reset clears all accounts, records and evidence after backup and confirmation, runs migrations and prompts for new coordinator credentials. Store fictional account credentials in `.local/demo-credentials.txt` with restricted file permissions, excluded from Git and Docker builds. Keep infrastructure secrets separate. Seed and reset commands still need implementation and tests.

## Implementation status

`infra/azure/main.bicep` defines the VM and networking. The Belgium Central deployment succeeded and the VM reported running. TCP connectivity to port 22 was verified. The resource group's metadata remains in Sweden Central, while the deployed resources are in Belgium Central. Docker Engine 29.10.2 and Compose 5.8.1 were installed and the Docker service reported active. The $25 budget has notification thresholds at 60%, 80% and 100%. Backups, CI/CD, email delivery and live verification remain in the implementation tickets. Record evidence and limitations before closing them.

## Production containers

`compose.production.yaml` runs Caddy, the web image, API, PostgreSQL and private SeaweedFS. Only Caddy publishes ports. The API trusts forwarded headers from Caddy's fixed internal address. Check that the Compose subnet does not overlap another network on the VM. The database, object store, Caddy certificates and API data protection keys use named volumes.

Build the API from `Dockerfile`, the web image from `web/Dockerfile` with target `production`, and the migration image from `infra/docker/migrations.Dockerfile`. Build commit-tagged images during deployment and transfer them to the VM over SSH. Copy the production environment example to a protected, Git-ignored file on the VM and replace every placeholder. Use an approved Brevo sender and SMTP key. Use unique alphanumeric values for the database password and S3 keys.

Before each release, back up PostgreSQL and SeaweedFS together and verify recovery. From the repository deployment directory, load the environment file explicitly with `--env-file` and select `-f compose.production.yaml`. Pull the selected images, run `run --rm migrate`, and start the stack with `up -d` only if migration succeeds. Keep the Caddyfile in its repository-relative location.

The production Compose configuration and images were tested with disposable local PostgreSQL and SeaweedFS instances. Migration, web, API readiness, private bucket initialization and trusted forwarded HTTPS passed. Caddy configuration validation passed. Public HTTPS, email delivery and the production coordinator seed still require live verification or implementation. No application containers have been deployed to the VM.

## Release setup

The release workflow verifies the API, web and Flutter checks on main. The deployment workflow builds images tagged with the commit SHA and transfers them to the VM. The deployment workflow runs manually from `main` after local backup confirmation. Use `initial` only for the first deployment to an empty installation. Later deployments require the verified encrypted backup filename.

The release identity is federated to the repository's `main` branch and has Network Contributor access scoped to the demo network security group. The deployment job temporarily permits SSH from the runner's IPv4 address and removes the rule afterward. Check for a leftover `ssh-release-*` rule if a runner is interrupted. The dedicated deployment user has Docker access, which is equivalent to root access on the VM. SSH host verification uses the key retrieved through Azure.

### Brevo configuration

In Brevo, verify a sender under **Senders, Domains & Dedicated IPs**, then open **Settings → SMTP & API → SMTP**. Copy the SMTP login and generate a standard SMTP key. Save the key securely when Brevo displays it.

From PowerShell in the repository, run `./scripts/configure-production.ps1`. Enter the SMTP login, verified sender address and SMTP key at the prompts. The key is hidden. The script generates database and storage passwords and installs the configuration on the VM with restricted permissions. It refuses to overwrite an existing configuration. Never paste the key into chat or commit it.

### Backups and deployment

The local age identity is stored at `~/.config/age/helping-hands.txt`. Keep a secure recovery copy outside the repository. After the first deployment, run `./scripts/backup-production.ps1` before each release. It briefly stops the API and object store, creates a paired encrypted snapshot, downloads it to the local Documents folder and verifies the archive can be decrypted. Keep the identity and encrypted backups safe.

Merge the reviewed changes to `main` and wait for the Release workflow to succeed. In GitHub Actions, open **Deploy verified release**, choose `main`, enter `initial` for the first empty installation or the verified backup filename for subsequent releases, and confirm the backup checkbox. The workflow pulls the matching images, runs migrations and checks API readiness.

If migration or readiness fails, inspect the deployment before restarting the API. Restore the paired backup when required. Verify public HTTPS and actual Brevo inbox delivery after deployment. Coordinator seeding remains a separate implementation task.
