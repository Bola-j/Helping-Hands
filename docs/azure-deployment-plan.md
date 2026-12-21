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

`infra/azure/main.bicep` defines the VM and networking. The Belgium Central deployment succeeded and the VM (`hh-demo-vm`, `Standard_B2als_v2`, `ubuntu-24_04-lts` `server`, 64 GiB `StandardSSD_LRS` OS disk, static `Standard` IPv4 `hh-live.belgiumcentral.cloudapp.azure.com`) reported running on 21 December 2026. The resource group's metadata remains in Sweden Central, while the deployed resources are in Belgium Central. Docker Compose runs `proxy`, `api`, `web`, `storage`, and `postgres` with named persistent volumes.

At the 21 December 2026 verification:
- `infra/azure/main.bicep` validated with Bicep CLI `v0.50.24` (`5c5b830cbb`): `az bicep build` exited `0` and `az bicep lint` exited `0` with no errors or warnings.
- Monthly budget `hh` is `$25.00 USD` (`2026-12-01` to `2027-01-01`, resets monthly). Evaluated spend is **$5.56 USD** (budget blade); Azure for Students subscription overview shows **$5.72 USD** current cost (`hh-demo-vm`: `$4.55`, OS disk: `$0.75`, `hh-demo-ip`: `$0.54`, Networking Data Transfer Out: `0.01 / 15 GB`). Notification alerts at 60% ($15), 80% ($20), and 100% ($25) are enabled. Remaining credit balance/expiry from the Credits blade is not shown in the overview screenshot.
- Effective NSG rules on `hh-demo-nsg` are `ssh-admin` (priority 100, TCP 22, approved admin CIDR) and `web` (priority 110, TCP 80/443, `Internet`). No leftover temporary `ssh-release-*` rule remained after deployment run `#50851946646`.
- Live HTTPS returned `200 OK` on `/` (serving commit `bcd08d38a501be552ab509a8691a0903571751d4`), `/health` (`{"status":"ok"}`), and `/ready` (`{"status":"ready"}`).
- External TCP checks from a Windows client returned `443: True`, `5432: False`, `8333: False`, and `9000: False`.
- Live persistence verification restarted `postgres`, `storage`, and `api` cleanly; `/ready` returned `200`, row counts matched before and after (`UserAccount=8`, `Beneficiary=4`, `Charity=2`, `EvidenceAttachment=0`, `Migrations=14`), and the ASP.NET Data Protection key file remained present.
- Paired encrypted backup/restore verification passed in isolated Docker containers (see [azure-recovery-and-verification-report.md](azure-recovery-and-verification-report.md)).
- Production `/opt/helping-hands/shared/production.env` (mode `600`, `hhdeploy:hhdeploy`) is configured for **Gmail SMTP** (`smtp.gmail.com:587`, STARTTLS, App Password stored outside Git). Recreating `api` on commit `bcd08d38a501be552ab509a8691a0903571751d4` succeeded with `/ready` returning `200`. Prior Brevo settings were backed up on the VM as `production.env.bak` (mode `600`).
- Three-host role subdomain DNS/TLS remains in #228.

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

## Operator runbook: access, secrets, rotation, and teardown

### Secret inventory and custody (names only)

| Secret / variable | Where stored | Purpose | Owner |
| --- | --- | --- | --- |
| `POSTGRES_PASSWORD` | VM `/opt/helping-hands/shared/production.env` (mode `600`, `hhdeploy:hhdeploy`) | PostgreSQL database credential | Repository / Azure operator |
| `S3_ACCESS_KEY`, `S3_SECRET_KEY` | VM `/opt/helping-hands/shared/production.env` (mode `600`) | SeaweedFS private S3 API credentials | Repository / Azure operator |
| `SMTP_USER`, `SMTP_PASSWORD` | VM `/opt/helping-hands/shared/production.env` (mode `600`) | Authenticated SMTP relay key (Brevo Free, port 587 STARTTLS) | Repository / Azure operator |
| `DEPLOY_SSH_PRIVATE_KEY` | GitHub Actions repository secret | Automated deployment SSH key for `hhdeploy` | Repository / Azure operator |
| `DEPLOY_SSH_KNOWN_HOSTS` | GitHub Actions repository secret | Pinned VM SSH host public key retrieved via Azure | Repository / Azure operator |
| `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` | GitHub Actions repository variables | Federated OIDC login for `hh-release-identity` (Network Contributor on `hh-demo-nsg`) | Repository / Azure operator |
| `AGE_BACKUP_RECIPIENT` | GitHub Actions repository variable | Public `age` recipient for encrypting pre-deployment backups | Repository / Azure operator |
| Private `age` identity | Operator machine (`~/.config/age/helping-hands.txt`) and offline recovery copy | Required to decrypt backup artifacts; never stored in Git or GitHub | Repository / Azure operator |
| Operator SSH key | Operator machine (`.local/hh-operator-ed25519`, Git-ignored) | Admin SSH access for `hhadmin` from `ssh-admin` CIDR | Repository / Azure operator |

No secrets are committed to Git (`.gitignore` excludes `.env`, `*.env`, `.env.*`, `.local/`, `/demo-credentials.txt`, with only `infra/docker/production.env.example` tracked) or baked into application images.

### Credential rotation

Rotate any compromised or expired credential immediately; perform routine rotation before reuse outside the demo window:

1. **PostgreSQL password (`POSTGRES_PASSWORD`)**: Take a paired encrypted backup first. Update the role password in PostgreSQL (`ALTER USER helping_hands WITH PASSWORD '...'`), update `POSTGRES_PASSWORD` in `/opt/helping-hands/shared/production.env`, recreate `api` (and verify `migrate` config) with `docker compose up -d api`, and confirm `/ready` returns `200`.
2. **SeaweedFS credentials (`S3_ACCESS_KEY`, `S3_SECRET_KEY`)**: Take a paired encrypted backup first. Update both keys (alphanumeric only) in `/opt/helping-hands/shared/production.env`, recreate `storage`, `storage-init`, and `api`, and confirm bucket access and `/ready`.
3. **SMTP credentials (`SMTP_USER`, `SMTP_PASSWORD`)**: Generate a new SMTP key in Brevo (or revoke/recreate the Gmail App Password if switching to `smtp.gmail.com`), update `/opt/helping-hands/shared/production.env`, recreate `api`, send an authorized test email to a real inbox, then revoke the old key.
4. **Deployment SSH key (`DEPLOY_SSH_PRIVATE_KEY`)**: Generate a new Ed25519 key pair, install the public key in `~hhdeploy/.ssh/authorized_keys`, update the GitHub secret, verify the next deployment succeeds, and remove the old public key.
5. **VM SSH host key (`DEPLOY_SSH_KNOWN_HOSTS`)**: If the VM is rebuilt or host keys rotate, fetch the new key via `az vm run-command invoke` (not blind trust-on-first-use) and update the GitHub secret.
6. **`age` recovery key**: Generate a new key pair, update `AGE_BACKUP_RECIPIENT`, retain the old private identity offline until all 90-day artifacts encrypted to it expire, and confirm a fresh backup decrypts with the new identity.

### Recovery procedure

1. Identify the target GitHub Actions `Deploy verified release` run and download `production-backup-<sha>.age`.
2. Verify the archive checksum and decrypt on a trusted operator machine with `age -d -i ~/.config/age/helping-hands.txt -o restore.tar <file>.age`.
3. Extract `postgres.dump` and `seaweed.tar`.
4. Restore into **isolated** disposable PostgreSQL 17 and SeaweedFS 3.90 containers on an internal Docker network (never overwrite production directly during verification).
5. Run `pg_restore -U helping_hands -d helping_hands --no-owner postgres.dump`, verify table row counts and `__EFMigrationsHistory`, restore `seaweed.tar` to a fresh volume, start SeaweedFS with matching credentials, and verify referenced evidence objects exist and match checksums.
6. Only for an approved production recovery: stop `api` and `storage`, back up the current state, restore both `postgres.dump` and `seaweed.tar` into the production volumes together, start `storage`, `postgres`, and `api`, and verify `/ready`.

### Email constraints (demo environment)

- Production is configured for **Gmail SMTP** (`smtp.gmail.com:587`, STARTTLS, App Password).
- Gmail sending limits, account security controls, and spam filtering apply. SMTP acceptance alone does not prove inbox delivery.
- Only fictional data may be used in the demo environment.

### Teardown and cost control (planned date: 1 January 2027)

Billable Azure resources in `hh-demo-rg`: Linux VM (`hh-demo-vm`), 64 GiB Standard SSD OS disk, Standard static public IPv4 (`hh-demo-ip`), and outbound network traffic/disk operations. Deallocating the VM stops compute charges but **does not stop disk or static IP charges**.

1. Take a final paired encrypted backup via `./scripts/backup-production.ps1` (or trigger a final backup workflow run), download it offline, and verify decryption and isolated restore.
2. Confirm with the project owner that no demo data or logs remain needed.
3. Delete the demo resource group: `az group delete --name hh-demo-rg --yes --no-wait` (removes VM, OS disk, NIC, VNet, NSG, public IP, and managed identity together).
4. Verify deletion completed (`az group show --name hh-demo-rg` returns not found) and review **Cost Management → Cost analysis** and **Subscription → Credits** to confirm no residual billable resources remain.
5. Revoke any unused deployment credentials (GitHub secrets/OIDC federated credentials, Brevo SMTP key) if the deployment is retired permanently.
