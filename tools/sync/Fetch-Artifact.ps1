param(
    [Parameter(Mandatory=$true)][string]$Id,
    [Parameter(Mandatory=$true)][string]$SshHost,
    [Parameter(Mandatory=$true)][string]$HpcRoot,
    [string]$Catalog = "$PSScriptRoot/../current/index.json",
    [string]$Cache = "$PSScriptRoot/cache"
)
$ErrorActionPreference = 'Stop'
if ($SshHost -notmatch '^[A-Za-z0-9][A-Za-z0-9_.-]*$' -or $HpcRoot -notmatch '^/[A-Za-z0-9_./-]+$') {
    throw 'Use an SSH config alias and an absolute HPC path without shell metacharacters.'
}
$index = Get-Content -LiteralPath $Catalog -Raw | ConvertFrom-Json
$entry = $index.records.PSObject.Properties[$Id]
if ($null -eq $entry -or $entry.Value.type -ne 'artifact') { throw "Unknown artifact: $Id" }
$record = Get-Content -LiteralPath (Join-Path (Split-Path $Catalog) $entry.Value.path) -Raw | ConvertFrom-Json
$remote = $record.observed.path
if ($remote -notmatch '^[A-Za-z0-9_./-]+$' -or $remote.Split('/') -contains '..' -or $remote.StartsWith('/')) {
    throw 'Artifact path must be a confined project-relative path.'
}
if ($record.observed.format -eq 'directory') { throw 'Select a file; recursive dataset transfer is not supported.' }
New-Item -ItemType Directory -Force -Path $Cache | Out-Null
$target = Join-Path $Cache (($Id -replace '[^A-Za-z0-9_.-]', '_') + [IO.Path]::GetExtension($remote))
$temporary = "$target.partial"
if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
try {
    & scp "${SshHost}:$($HpcRoot.TrimEnd('/'))/$remote" $temporary
    if ($LASTEXITCODE -ne 0) { throw 'SCP failed.' }
    if ($record.observed.sha256) {
        $actual = (Get-FileHash -LiteralPath $temporary -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $record.observed.sha256) { throw 'Checksum differs from expected artifact SHA-256.' }
    }
    Move-Item -LiteralPath $temporary -Destination $target -Force
} catch {
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue }
    throw
}
Write-Output $target
