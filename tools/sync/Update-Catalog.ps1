#requires -Version 5.1
[CmdletBinding()]
param(
    [string]$SshHost = '',
    [string]$HpcRoot = '',
    [string]$Destination = '',
    [string]$ConfigPath = '',
    [switch]$NoOpen,
    [switch]$NonInteractive,
    [switch]$OpenOnly,
    [switch]$EnableHourly,
    [switch]$DisableHourly
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem

# Resolve automatic script metadata in the body, after parameter binding.
# A launcher's working directory and its caller's PSScriptRoot are unrelated.
$script:CatalogUpdaterPath = $PSCommandPath
if ([string]::IsNullOrWhiteSpace($script:CatalogUpdaterPath)) {
    $script:CatalogUpdaterPath = $MyInvocation.MyCommand.Path
}
if ([string]::IsNullOrWhiteSpace($script:CatalogUpdaterPath)) {
    throw 'Cannot locate Update-Catalog.ps1. Run the saved script file through its BAT launcher.'
}
$script:CatalogUpdaterPath = [IO.Path]::GetFullPath($script:CatalogUpdaterPath)
if ([string]::IsNullOrWhiteSpace($ConfigPath)) {
    $ConfigPath = [IO.Path]::Combine([IO.Path]::GetDirectoryName($script:CatalogUpdaterPath), 'catalog-update.local.json')
} else {
    $ConfigPath = [IO.Path]::GetFullPath($ConfigPath)
}

function Write-JsonFile($Path, $Value) {
    $json = $Value | ConvertTo-Json -Depth 20
    [IO.File]::WriteAllText($Path, $json, (New-Object Text.UTF8Encoding($false)))
}

function Get-Settings {
    $saved = @{}
    if (Test-Path -LiteralPath $ConfigPath) {
        $object = Get-Content -Raw -Encoding UTF8 -LiteralPath $ConfigPath | ConvertFrom-Json
        foreach ($property in $object.PSObject.Properties) { $saved[$property.Name] = $property.Value }
    }
    foreach ($name in @('SshHost', 'HpcRoot', 'Destination')) {
        $value = Get-Variable -Name $name -ValueOnly -Scope Script
        if ($value) { $saved[$name] = $value }
        if (-not $saved[$name]) {
            if ($NonInteractive) { throw "Missing $name in $ConfigPath. Run the manual updater first." }
            $saved[$name] = Read-Host $name
        }
    }
    if ($saved.SshHost -notmatch '^[A-Za-z0-9][A-Za-z0-9_.-]*$') { throw 'Use an SSH config host/alias, without shell characters.' }
    if ($saved.HpcRoot -notmatch '^/[A-Za-z0-9_./-]+$' -or $saved.HpcRoot -match '(^|/)\.\.(/|$)') { throw 'Invalid absolute HPC root.' }
    $saved.HpcRoot = $saved.HpcRoot.TrimEnd('/')
    if ($saved.Destination -notmatch '^[A-Za-z]:[\\/]') { throw 'Destination must be an absolute Windows drive path.' }
    $saved.Destination = [IO.Path]::GetFullPath($saved.Destination)
    if (-not (Test-Path -LiteralPath ([IO.Path]::GetPathRoot($saved.Destination)))) { throw 'Destination drive is unavailable.' }
    if (-not $NonInteractive) { Write-JsonFile $ConfigPath $saved }
    return $saved
}

function Get-SafePath($Root, [string]$Relative) {
    # ZIP paths are portable repository paths, never Windows device/absolute paths.
    if (-not $Relative -or $Relative.Contains('\') -or $Relative.StartsWith('/')) { throw "Unsafe export path: $Relative" }
    foreach ($part in $Relative.Split('/')) {
        if (-not $part -or $part -eq '.' -or $part -eq '..' -or $part -match '[<>:"|?*\x00-\x1f]' -or
            $part -match '[. ]$' -or $part -match '^(?i:CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])(?:\.|$)') {
            throw "Unsafe Windows export path: $Relative"
        }
    }
    return [IO.Path]::Combine($Root, $Relative.Replace('/', '\'))
}

function Assert-Sha256($Path, $Expected) {
    if ($Expected -notmatch '^[0-9a-fA-F]{64}$' -or (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Expected) {
        throw "SHA256 verification failed: $Path"
    }
}

function Get-RemoteFile($Settings, $Relative, $LocalPath, [switch]$Batch) {
    if ($Relative -notmatch '^outputs/catalog_exports/[A-Za-z0-9_.-]+\.(json|zip)$') { throw 'Unexpected remote export location.' }
    $arguments = @('-o', 'ConnectTimeout=20', '-o', 'ServerAliveInterval=15', '-o', 'ServerAliveCountMax=2')
    if ($Batch) { $arguments += '-o'; $arguments += 'BatchMode=yes' }
    $arguments += ($Settings.SshHost + ':' + $Settings.HpcRoot + '/' + $Relative)
    $arguments += $LocalPath
    & scp.exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "SCP failed ($LASTEXITCODE). Existing export is preserved. Check SSH access to $($Settings.SshHost)." }
}

function Read-Descriptor($Path) {
    $descriptor = Get-Content -Raw -Encoding UTF8 -LiteralPath $Path | ConvertFrom-Json
    if ($descriptor.schema -ne 'research-export-download-v1' -or
        $descriptor.relative_path -notmatch '^outputs/catalog_exports/[A-Za-z0-9_.-]+\.zip$' -or
        $descriptor.zip_sha256 -notmatch '^[0-9a-f]{64}$' -or $descriptor.manifest_sha256 -notmatch '^[0-9a-f]{64}$' -or
        $descriptor.zip_bytes -le 0 -or $descriptor.zip_bytes -gt 2147483648) { throw 'Unsupported or invalid export descriptor.' }
    return $descriptor
}

function Expand-SafeArchive($Archive, $Target) {
    $zip = [IO.Compression.ZipFile]::OpenRead($Archive)
    try {
        $names = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
        [long]$expanded = 0
        if ($zip.Entries.Count -gt 100000) { throw 'Too many ZIP entries.' }
        foreach ($entry in $zip.Entries) {
            $name = $entry.FullName.TrimEnd('/')
            $null = Get-SafePath $Target $name
            if (-not $names.Add($name)) { throw "Duplicate ZIP path: $name" }
            if (($entry.ExternalAttributes -band 0x400) -ne 0 -or (($entry.ExternalAttributes -shr 16) -band 0xF000) -eq 0xA000) {
                throw "Link in ZIP: $name"
            }
            $expanded += $entry.Length
            if ($expanded -gt 2147483648) { throw 'Export expands beyond 2 GiB.' }
        }
        foreach ($entry in $zip.Entries) {
            $path = Get-SafePath $Target $entry.FullName.TrimEnd('/')
            if ($entry.FullName.EndsWith('/')) { $null = [IO.Directory]::CreateDirectory($path); continue }
            $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
            [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $path, $false)
        }
    } finally { $zip.Dispose() }
}

function Assert-Export($Directory, $ManifestHash) {
    $manifestPath = Join-Path $Directory 'PORTABLE_MANIFEST.json'
    Assert-Sha256 $manifestPath $ManifestHash
    $manifest = Get-Content -Raw -Encoding UTF8 -LiteralPath $manifestPath | ConvertFrom-Json
    if ($manifest.schema -ne 'research-portable-snapshot-v1') { throw 'Unsupported portable manifest.' }
    $files = @($manifest.files.PSObject.Properties)
    if ($files.Count -eq 0) { throw 'Empty portable manifest.' }
    $expected = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $null = $expected.Add('PORTABLE_MANIFEST.json')
    foreach ($file in $files) {
        if (-not $expected.Add($file.Name)) { throw "Duplicate manifest path: $($file.Name)" }
        Assert-Sha256 (Get-SafePath $Directory $file.Name) $file.Value.sha256
    }
    foreach ($file in Get-ChildItem -LiteralPath $Directory -Recurse -File -Force) {
        $relative = $file.FullName.Substring($Directory.Length + 1).Replace('\', '/')
        if (-not $expected.Contains($relative)) { throw "Unmanifested export file: $relative" }
    }
    if (-not $expected.Contains($manifest.validation) -or -not $expected.Contains('research/browser/index.html')) { throw 'Missing validation or browser.' }
    $validation = Get-Content -Raw -Encoding UTF8 -LiteralPath (Get-SafePath $Directory $manifest.validation) | ConvertFrom-Json
    if ($validation.passed -ne $true) { throw 'Export publication validation did not pass.' }
}

function Read-Current($Managed) {
    $path = Join-Path $Managed 'current.json'
    if (-not (Test-Path -LiteralPath $path)) { return $null }
    $current = Get-Content -Raw -Encoding UTF8 -LiteralPath $path | ConvertFrom-Json
    if ($current.release -notmatch '^releases/[a-zA-Z0-9-]+$') { throw 'Invalid local release pointer.' }
    $null = Get-SafePath $Managed $current.release
    return $current
}

function Open-Current($Managed) {
    $current = Read-Current $Managed
    if (-not $current) { throw 'No installed export. Run Update-Catalog.ps1 first.' }
    $index = Get-SafePath $Managed ($current.release + '/research/browser/index.html')
    if (-not (Test-Path -LiteralPath $index)) { throw 'Installed browser is missing. Run the updater to repair it.' }
    Start-Process -FilePath $index
}

function Set-HourlyTask($Settings, [switch]$Remove) {
    Import-Module ScheduledTasks -ErrorAction Stop
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $suffix = ([BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes([IO.Path]::GetFullPath($ConfigPath))))).Replace('-', '').Substring(0, 12) }
    finally { $sha.Dispose() }
    $name = "ResearcherArchitecture-Catalog-$suffix"
    $scriptPath = $script:CatalogUpdaterPath
    if (-not $scriptPath) { throw 'Run the installed updater script, not a dot-sourced function.' }
    $existing = Get-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue
    if ($existing -and ($existing.Description -ne ('Offline catalog updater: ' + [IO.Path]::GetFullPath($ConfigPath)))) { throw 'An unrelated scheduled task uses this name.' }
    if ($Remove) {
        if ($existing) { Unregister-ScheduledTask -TaskName $name -Confirm:$false }
        Write-Host "Hourly updates disabled: $name"
        return
    }
    # Confirm unattended authentication before creating a task that cannot prompt.
    $probe = Join-Path $env:TEMP ('catalog-ssh-' + [Guid]::NewGuid().ToString('N') + '.json')
    try { Get-RemoteFile $Settings 'outputs/catalog_exports/latest.json' $probe -Batch; $null = Read-Descriptor $probe }
    finally { if (Test-Path -LiteralPath $probe) { Remove-Item -LiteralPath $probe } }
    $powershell = Join-Path $PSHOME 'powershell.exe'
    $arguments = '-NoLogo -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy RemoteSigned -File "' + $scriptPath + '" -ConfigPath "' + [IO.Path]::GetFullPath($ConfigPath) + '" -NonInteractive -NoOpen'
    $action = New-ScheduledTaskAction -Execute $powershell -Argument $arguments
    $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Hours 1)
    $principal = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
    $options = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 20) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    $null = Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Principal $principal -Settings $options -Description ('Offline catalog updater: ' + [IO.Path]::GetFullPath($ConfigPath)) -Force
    Write-Host "Hourly updates enabled: $name. Runs while you are logged in; no password is stored."
}

function Update-Export($Settings, $Managed) {
    $null = [IO.Directory]::CreateDirectory((Join-Path $Managed 'releases'))
    $stage = Join-Path $Managed ('.downloads/' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    $null = [IO.Directory]::CreateDirectory($stage)
    try {
        $descriptorPath = Join-Path $stage 'latest.json'
        Get-RemoteFile $Settings 'outputs/catalog_exports/latest.json' $descriptorPath -Batch:$NonInteractive
        $descriptor = Read-Descriptor $descriptorPath
        $current = Read-Current $Managed
        if ($current -and $current.zip_sha256 -eq $descriptor.zip_sha256) {
            $installed = Get-SafePath $Managed $current.release
            try {
                Assert-Export $installed $descriptor.manifest_sha256
                Write-Host 'Already current; ZIP download skipped.'
                return
            }
            catch { Write-Warning "Local export needs repair: $($_.Exception.Message)" }
        }
        $archive = Join-Path $stage 'download.zip'
        Get-RemoteFile $Settings $descriptor.relative_path $archive -Batch:$NonInteractive
        if ((Get-Item -LiteralPath $archive).Length -ne $descriptor.zip_bytes) { throw 'Downloaded ZIP size differs from descriptor.' }
        Assert-Sha256 $archive $descriptor.zip_sha256
        $payload = Join-Path $stage 'files'
        $null = [IO.Directory]::CreateDirectory($payload)
        Expand-SafeArchive $archive $payload
        Assert-Export $payload $descriptor.manifest_sha256
        $release = 'releases/' + $descriptor.zip_sha256.Substring(0, 8) + '-' + [Guid]::NewGuid().ToString('N').Substring(0, 6)
        Move-Item -LiteralPath $payload -Destination (Get-SafePath $Managed $release)
        $next = Join-Path $Managed ('current-' + [Guid]::NewGuid().ToString('N') + '.json')
        Write-JsonFile $next @{ release = $release; zip_sha256 = $descriptor.zip_sha256; version = $descriptor.version; installed_at = (Get-Date).ToUniversalTime().ToString('o') }
        $pointer = Join-Path $Managed 'current.json'
        if (Test-Path -LiteralPath $pointer) {
            # Same-volume replacement preserves the old pointer if activation fails.
            $backup = Join-Path $Managed ('previous-' + [Guid]::NewGuid().ToString('N') + '.json')
            try { [IO.File]::Replace($next, $pointer, $backup) }
            catch [IO.IOException] {
                # Some removable-drive filesystems lack ReplaceFile support.
                if (-not (Test-Path -LiteralPath $next) -or (Test-Path -LiteralPath $backup)) { throw }
                [IO.File]::Move($pointer, $backup)
                try { [IO.File]::Move($next, $pointer) }
                catch { [IO.File]::Move($backup, $pointer); throw }
            }
        } else { [IO.File]::Move($next, $pointer) }
        Write-Host "Installed verified export: $($descriptor.version)"
    } finally {
        if (Test-Path -LiteralPath $stage) {
            Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    $lock = $null
    $log = $null
    try {
        if (@($OpenOnly, $EnableHourly, $DisableHourly | Where-Object { $_ }).Count -gt 1) { throw 'Choose only one action.' }
        $settings = Get-Settings
        $managed = Join-Path $settings.Destination 'ResearcherArchitecture-Catalog'
        if ($EnableHourly -or $DisableHourly) { Set-HourlyTask $settings -Remove:$DisableHourly; exit 0 }
        if ($OpenOnly) { Open-Current $managed; exit 0 }
        $null = [IO.Directory]::CreateDirectory($managed)
        $log = Join-Path $managed 'update.log'
        try { $lock = [IO.File]::Open((Join-Path $managed '.update.lock'), 'OpenOrCreate', 'ReadWrite', 'None') }
        catch [IO.IOException] { throw 'Another updater is running; this attempt will not overlap it.' }
        Add-Content -LiteralPath $log -Value ((Get-Date).ToString('o') + ' checking latest validated export')
        Update-Export $settings $managed
        Add-Content -LiteralPath $log -Value ((Get-Date).ToString('o') + ' success')
        if (-not $NoOpen) { Open-Current $managed }
    } catch {
        $message = $_.Exception.Message
        if ($log) { Add-Content -LiteralPath $log -Value ((Get-Date).ToString('o') + ' FAILED: ' + $message) }
        [Console]::Error.WriteLine($message)
        exit 1
    } finally { if ($lock) { $lock.Dispose() } }
}
