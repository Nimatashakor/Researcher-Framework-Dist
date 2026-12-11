#requires -Version 5.1
param(
  [string]$RepoRoot = "",
  [string]$PythonVersion = "",
  [switch]$Recreate,
  [switch]$SystemSitePackages,
  [string]$Wheelhouse = "",
  [switch]$IncludeScientific,
  [switch]$IncludeDev,
  [switch]$Verify
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
  $RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
}
Set-Location -LiteralPath $RepoRoot
if ([string]::IsNullOrWhiteSpace($Wheelhouse)) {
  $Wheelhouse = Join-Path $RepoRoot "vendor\wheels"
}

function Invoke-NativeProbe {
  param([string]$Executable, [string[]]$Arguments)
  $prevEap = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try {
    $out = (& $Executable @Arguments 2>$null)
    return [pscustomobject]@{ Ok = ($LASTEXITCODE -eq 0); Output = (($out | Out-String).Trim()) }
  } catch {
    return [pscustomobject]@{ Ok = $false; Output = "" }
  } finally {
    $ErrorActionPreference = $prevEap
  }
}

$VenvDir = Join-Path $RepoRoot ".venv"
$PythonExe = Join-Path $VenvDir "Scripts\python.exe"
if ($Recreate -and (Test-Path -LiteralPath $VenvDir)) {
  Remove-Item -LiteralPath $VenvDir -Recurse -Force
}

if ((Test-Path -LiteralPath $PythonExe) -and -not (Invoke-NativeProbe -Executable $PythonExe -Arguments @("-c", "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)")).Ok) {
  Remove-Item -LiteralPath $VenvDir -Recurse -Force
}

if (-not (Test-Path -LiteralPath $PythonExe)) {
  $PyCmd = $null
  $PyArgPrefix = @()
  if (-not [string]::IsNullOrWhiteSpace($PythonVersion)) {
    $verSnippet = "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}'); raise SystemExit(0 if sys.version_info >= (3, 11) else 1)"
    $p = Invoke-NativeProbe -Executable "py" -Arguments @("-$PythonVersion", "-c", $verSnippet)
    if ($p.Ok) {
      $PyCmd = "py"
      $PyArgPrefix = @("-$PythonVersion")
    } else {
      foreach ($cand in @("python", "python3")) {
        $pPath = Invoke-NativeProbe -Executable $cand -Arguments @("-c", $verSnippet)
        if ($pPath.Ok -and $pPath.Output -eq $PythonVersion) {
          $PyCmd = $cand
          break
        }
      }
    }
  }
  if (-not $PyCmd) {
    foreach ($ver in @("3.12", "3.13", "3.11", "3")) {
      $p = Invoke-NativeProbe -Executable "py" -Arguments @("-$ver", "-c", "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)")
      if ($p.Ok) { $PyCmd = "py"; $PyArgPrefix = @("-$ver"); break }
    }
  }
  if (-not $PyCmd) {
    foreach ($cand in @("python", "python3")) {
      $p = Invoke-NativeProbe -Executable $cand -Arguments @("-c", "import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)")
      if ($p.Ok) { $PyCmd = $cand; break }
    }
  }
  if (-not $PyCmd) {
    throw "No Python >= 3.11 interpreter found."
  }
  $VenvArgs = $PyArgPrefix + @("-m", "venv", ".venv")
  if ($SystemSitePackages) { $VenvArgs += "--system-site-packages" }
  & $PyCmd @VenvArgs
  if ($LASTEXITCODE -ne 0) { throw "Failed to create .venv." }
}

$Wheels = @()
if (Test-Path -LiteralPath $Wheelhouse) {
  $Wheels = @(Get-ChildItem -LiteralPath $Wheelhouse -Filter "research_arch-*.whl" -ErrorAction SilentlyContinue)
}
if ($Wheels.Count -gt 0) {
  & $PythonExe -m pip install --no-index --find-links $Wheelhouse --force-reinstall research-arch
  if ($LASTEXITCODE -ne 0) {
    $availNames = ($Wheels | ForEach-Object { $_.Name }) -join ", "
    $hasWinWheel = @($Wheels | Where-Object { $_.Name -like "*win_amd64*" -or $_.Name -like "*win32*" -or $_.Name -like "*win_arm64*" }).Count -gt 0
    Write-Host ("Offline wheel install failed on Windows ($env:PROCESSOR_ARCHITECTURE). Available wheel(s) in '{0}': {1}" -f $Wheelhouse, $availNames) -ForegroundColor Red
    if (-not $hasWinWheel) {
      Write-Host "No Windows wheel (win_amd64) is bundled in vendor\wheels\ yet. Build a matching win_amd64 wheel via Researcher-Framework-Dev tools\build_cython_wheels.py and place it in vendor\wheels\." -ForegroundColor Yellow
    }
    throw "Failed to install research-arch into .venv from $Wheelhouse."
  }
} else {
  & $PythonExe -m pip install research-arch
  if ($LASTEXITCODE -ne 0) { throw "Failed to install research-arch into .venv." }
}

if ($IncludeScientific) {
  & $PythonExe -m pip install "numpy>=1.26,<3" "scipy>=1.14,<2" "pandas>=2.2,<3"
  if ($LASTEXITCODE -ne 0) { throw "Failed to install scientific extras." }
}
if ($IncludeDev) {
  & $PythonExe -m pip install "pytest>=8.0"
  if ($LASTEXITCODE -ne 0) { throw "Failed to install dev extras." }
}

$SiteProbe = Invoke-NativeProbe -Executable $PythonExe -Arguments @("-c", "import site; print(next((p for p in site.getsitepackages() if 'site-packages' in p), ''))")
if (-not [string]::IsNullOrWhiteSpace($SiteProbe.Output)) {
  $PthFile = Join-Path $SiteProbe.Output "workspace_domain.pth"
  [IO.File]::WriteAllText($PthFile, (Join-Path $RepoRoot "src") + "`n", [Text.UTF8Encoding]::new($false))
}

if ($Verify) {
  & $PythonExe -c "import research_arch; from research_arch import cli, governance_gate, metrics_ref; print('BINARY IMPORTS OK')"
  if ($LASTEXITCODE -ne 0) { throw "Binary import verification failed." }
  & $PythonExe -m research_arch.cli --root $RepoRoot intake --json
  if ($LASTEXITCODE -ne 0) { throw "CLI intake check failed." }
}
