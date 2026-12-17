param(
    [string]$Administrator = 'hhadmin',
    [string]$IdentityFile = (Join-Path $PSScriptRoot '../.local/hh-operator-ed25519')
)
$ErrorActionPreference = 'Stop'
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$hostName = 'hh-live.belgiumcentral.cloudapp.azure.com'
$keyFile = Join-Path $HOME '.config/age/helping-hands.txt'
$recipient = (& age-keygen -y $keyFile).Trim()
if ($LASTEXITCODE -ne 0 -or $recipient -notmatch '^age1[a-z0-9]+$') { throw 'Invalid local backup key.' }
$raw = & az vm run-command invoke -g hh-demo-rg -n hh-demo-vm --command-id RunShellScript `
    --scripts 'cat /etc/ssh/ssh_host_ed25519_key.pub' --only-show-errors -o json
if ($LASTEXITCODE -ne 0) { throw 'Unable to verify the VM host key through Azure.' }
$message = (($raw | ConvertFrom-Json).value.message -join "`n")
$match = [regex]::Match($message, 'ssh-ed25519 [A-Za-z0-9+/=]+')
if (-not $match.Success) { throw 'Azure did not return the VM host key.' }
$knownHosts = [IO.Path]::GetTempFileName()
$remote = "/tmp/hh-backup-$([guid]::NewGuid().ToString('N')).age"
$directory = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'HelpingHandsBackups'
New-Item -ItemType Directory -Path $directory -Force | Out-Null
$destination = Join-Path $directory ([IO.Path]::GetFileName($remote))
try {
    [IO.File]::WriteAllText($knownHosts, "$hostName $($match.Value)`n")
    $options = @('-i', $IdentityFile, '-o', 'IdentitiesOnly=yes', '-o', 'BatchMode=yes', '-o', 'StrictHostKeyChecking=yes', '-o', "UserKnownHostsFile=$knownHosts")
    $command = "sudo -n sh -c 'umask 077; bash /opt/helping-hands/current/infra/docker/backup.sh $recipient $remote && chown $Administrator $remote'"
    & ssh @options "$Administrator@$hostName" $command
    if ($LASTEXITCODE -ne 0) { throw 'Remote backup failed.' }
    & scp @options "${Administrator}@${hostName}:$remote" $destination
    if ($LASTEXITCODE -ne 0) { throw 'Encrypted backup download failed.' }
    $age = (Get-Command age).Source
    $decrypt = [Diagnostics.ProcessStartInfo]::new($age)
    $decrypt.Arguments = "-d -i `"$keyFile`" `"$destination`""
    $decrypt.UseShellExecute = $false
    $decrypt.RedirectStandardOutput = $true
    $tar = [Diagnostics.ProcessStartInfo]::new((Get-Command tar.exe).Source)
    $tar.Arguments = '-tf -'
    $tar.UseShellExecute = $false
    $tar.RedirectStandardInput = $true
    $tar.RedirectStandardOutput = $true
    $reader = [Diagnostics.Process]::Start($decrypt)
    $listing = [Diagnostics.Process]::Start($tar)
    $reader.StandardOutput.BaseStream.CopyTo($listing.StandardInput.BaseStream)
    $listing.StandardInput.Close()
    $contents = $listing.StandardOutput.ReadToEnd()
    $reader.WaitForExit()
    $listing.WaitForExit()
    if ($reader.ExitCode -ne 0 -or $listing.ExitCode -ne 0 -or
        $contents -notmatch 'postgres.dump' -or $contents -notmatch 'seaweed.tar') {
        throw 'Encrypted archive verification failed.'
    }
    Write-Output "Verified encrypted backup: $destination"
} finally {
    & ssh @options "$Administrator@$hostName" "sudo -n rm -f -- $remote" *> $null
    Remove-Item -LiteralPath $knownHosts -ErrorAction SilentlyContinue
}
