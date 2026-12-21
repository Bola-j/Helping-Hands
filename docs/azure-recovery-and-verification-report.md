# Azure Recovery and Verification Report (Issue #227)

Date: 2026-12-21 (UTC)
Environment: `hh-demo-rg` / `belgiumcentral` (`hh-live.belgiumcentral.cloudapp.azure.com`)
Deployment reference: GitHub Actions run `#50851946646` (commit `bcd08d38a501be552ab509a8691a0903571751d4`)

No secrets, passwords, keys, subscription IDs, or real personal data are recorded in this report.

## 1. Isolated paired database and evidence restore

- **Backup artifact**: `production-backup-bcd08d38a501be552ab509a8691a0903571751d4` (artifact ID `17457869888`, `298,683` bytes, SHA-256 `D158F6A13BA15839EAF197866E70B168DAB90941EDB5B54CC6BBD651959AD5D3`).
- **Decryption**: Decrypted locally using the operator `age` recovery identity (`~/.config/age/helping-hands.txt`) → exit code `0`. Extracted `postgres.dump` (`114,187` bytes) and `seaweed.tar` (`177,152` bytes, `119` entries).
- **PostgreSQL 17 restore**: Restored into disposable container `hh-restore-pg` (`postgres:17`) on internal Docker network `hh-restore-net` using `pg_restore -U helping_hands -d helping_hands --no-owner /tmp/postgres.dump` → exit code `0`.
  - Verified row counts: `UserAccount=8`, `UserRole=8`, `Role=6`, `Beneficiary=4`, `Charity=2`, `RecipientMember=2`, `ReferralRecipient=2`, `__EFMigrationsHistory=14`, `EvidenceAttachment=0`, `ApplicationAttachment=0`, `PriorHelpAttachment=0`.
- **SeaweedFS 3.90 restore**: Extracted `seaweed.tar` into disposable volume `hh-restore-seaweed`, started `hh-restore-s3` (`chrislusf/seaweedfs:3.90`) on internal network `hh-restore-net`, and listed `s3://helping-hands-evidence` via `amazon/aws-cli:2.27.49`.
  - Result: `Total Objects: 0`, `Total Size: 0`, matching the `0` attachment rows in PostgreSQL.
- **Synthetic evidence round-trip integrity test**: Because the live demo currently holds `0` uploaded evidence objects, a 1 MiB synthetic binary probe (`SHA-256: 68363F11DBA58B158E9EA2EF283E59CCC6E1F6788D347BE36EA814E7E315F3E4`) was uploaded to `s3://helping-hands-evidence/__restore_probe/probe.bin` inside the isolated SeaweedFS instance, stopped, archived with `postgres.dump`, encrypted with `age`, decrypted with `age`, restored into a **new** volume `hh-restore-seaweed2`, started on a fresh SeaweedFS container, and downloaded back.
  - Downloaded SHA-256: `68363F11DBA58B158E9EA2EF283E59CCC6E1F6788D347BE36EA814E7E315F3E4` (`MATCH: True`).
- **Cleanup**: All disposable restore containers (`hh-restore-pg`, `hh-restore-s3`), volumes (`hh-restore-seaweed`, `hh-restore-seaweed2`), and network (`hh-restore-net`) were removed.

## 2. Live persistence verification

- Checked `/opt/helping-hands/shared/production.env` permissions: `600 hhdeploy:hhdeploy`.
- Recorded state before restart: `UserAccount=8`, `Beneficiary=4`, `Charity=2`, `EvidenceAttachment=0`, `Migrations=14`, `api_keys_count=1`.
- Restarted `postgres`, `storage`, and `api` via production Compose (`helping-hands-production`).
- Waited for internal API readiness: `ready=true`.
- Recorded state after restart: `UserAccount=8`, `Beneficiary=4`, `Charity=2`, `EvidenceAttachment=0`, `Migrations=14`, `api_keys_count=1` (exact match).
- All 5 services running: `api`, `postgres (healthy)`, `proxy`, `storage`, `web`.

## 3. Infrastructure, budget, HTTPS, and network security

- **VM & storage**: `hh-demo-vm`, `Standard_B2als_v2`, `ubuntu-24_04-lts` (`server`), `64` GiB `StandardSSD_LRS`, disk usage `10%` (`5.9G / 61G`).
- **Public IP & DNS**: `Standard` static IPv4 (`hh-live.belgiumcentral.cloudapp.azure.com`).
- **Budget & spend**: Monthly budget `hh` = `$25.00 USD` (`2026-12-01` to `2027-01-01`, resets monthly). Budget blade evaluated spend = **`$5.56 USD`**. Subscription overview current cost = **`$5.72 USD`** (`hh-demo-vm`: `$4.55`, OS disk: `$0.75`, `hh-demo-ip`: `$0.54`, Networking Data Transfer Out: `0.01 / 15 GB`). Alerts enabled at 60% ($15), 80% ($20), and 100% ($25).
- **NSG (`hh-demo-nsg`) post-deployment**:
  - `ssh-admin` (priority `100`, Inbound Allow TCP `22`, approved admin source CIDR)
  - `web` (priority `110`, Inbound Allow TCP `80`, `443`, `Internet`)
  - Temporary `ssh-release-50851946646` rule confirmed removed after workflow completion.
- **Public HTTPS**:
  - `GET /` → `200 OK` (Last-Modified `Mon, 21 Dec 2026 16:57:58 GMT`)
  - `GET /health` → `200 OK` (`{"status":"ok"}`)
  - `GET /ready` → `200 OK` (`{"status":"ready"}`)
- **Host listening sockets**: Only `22`, `80`, `443` (plus loopback DNS `53`). No database or storage ports bound on the host.
- **External TCP port checks**: `443: True`, `5432: False`, `8333: False`, `9000: False`.
- **Secret hygiene**: Zero `.env`, key, certificate, `.age`, or credential files tracked in Git. Local API image env inspected with zero runtime secrets embedded.

## 4. Production email & final notes

- **Production email cutover**: Switched `/opt/helping-hands/shared/production.env` (mode `600`, `hhdeploy:hhdeploy`) from Brevo to **Gmail SMTP** (`smtp.gmail.com:587`, `UseSsl=true`, App Password set; previous file preserved as `production.env.bak` mode `600`). Recreated `api` using `hh-release-api:bcd08d38a501be552ab509a8691a0903571751d4`; internal and public `/ready` returned `200`, and running container env confirmed `Smtp__Host=smtp.gmail.com`, `Smtp__Port=587`, `Smtp__UseSsl=true`, and `Smtp__Password=SET`. (Send one post-cutover message to confirm inbox delivery after this switch; operator previously confirmed real Gmail delivery.)
- **Student credit & cost**: Portal screenshots confirm subscription `Azure for Students` is `Active` with `$5.72 USD` current cost (`$5.56 USD` evaluated spend on budget `hh`, `$25.00 USD` limit, alerts enabled at 60%/80%/100%). Check the Credits/Education view periodically until teardown on `2027-01-01`.
- **Bicep CLI validation**: Passed with Bicep CLI `v0.50.24` (`5c5b830cbb`) after replacing the corrupted 0-byte `bicep.exe`: `az bicep build --file infra/azure/main.bicep --stdout > $null` exited `0`; `az bicep lint --file infra/azure/main.bicep` exited `0` (no warnings or errors).
