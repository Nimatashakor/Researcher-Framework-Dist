#requires -Version 5.1
$ErrorActionPreference = 'Stop'

$RepoRoot = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
  $RepoRoot = (Get-Location).Path
}

function Test-ReadyPython {
  param([string]$Executable)
  $prevEap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    $null = (& $Executable '-c' 'import sys, research_arch; raise SystemExit(0 if (sys.version_info >= (3, 11) and [int(x) for x in research_arch.__version__.split(chr(46))[:3]] >= [2, 7, 0]) else 1)' 2>$null)
    return ($LASTEXITCODE -eq 0)
  } catch {
    return $false
  } finally {
    $ErrorActionPreference = $prevEap
  }
}

$VenvPy = Join-Path $RepoRoot '.venv\Scripts\python.exe'
$PosixVenvPy = Join-Path $RepoRoot '.venv/bin/python'
$PyExec = $null

if ((Test-Path -LiteralPath $VenvPy) -and (Test-ReadyPython $VenvPy)) {
  $PyExec = $VenvPy
} elseif ((Test-Path -LiteralPath $PosixVenvPy) -and (Test-ReadyPython $PosixVenvPy)) {
  $PyExec = $PosixVenvPy
} else {
  [Console]::Error.WriteLine('[research-arch] Bootstrapping local .venv from bundled wheels...')
  $SetupScript = Join-Path $RepoRoot 'tools\setup_venv.ps1'
  $prevEap = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  try {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $SetupScript -RepoRoot $RepoRoot *>&1 | ForEach-Object { [Console]::Error.WriteLine($_) }
    $setupRc = $LASTEXITCODE
  } finally {
    $ErrorActionPreference = $prevEap
  }
  if ($setupRc -ne 0) {
    exit $setupRc
  }
  if (Test-Path -LiteralPath $VenvPy) {
    $PyExec = $VenvPy
  }
}

if (-not $PyExec -or -not (Test-ReadyPython $PyExec)) {
  [Console]::Error.WriteLine('Failed to bootstrap .venv with research_arch. Run .\tools\setup_venv.ps1 -Verify.')
  exit 1
}

$SrcPath = Join-Path $RepoRoot 'src'
$OldPythonPath = $env:PYTHONPATH
$OldPythonUtf8 = $env:PYTHONUTF8
$prevCliEap = $ErrorActionPreference
try {
  $env:PYTHONUTF8 = '1'
  if ([string]::IsNullOrWhiteSpace($OldPythonPath)) {
    $env:PYTHONPATH = $SrcPath
  } else {
    $env:PYTHONPATH = "$SrcPath$([IO.Path]::PathSeparator)$OldPythonPath"
  }
  $CliArgs = @('-m', 'research_arch.cli', '--root', $RepoRoot) + $args
  $ErrorActionPreference = 'Continue'
  & $PyExec @CliArgs
  exit $LASTEXITCODE
} finally {
  $ErrorActionPreference = $prevCliEap
  if ($null -eq $OldPythonPath) {
    Remove-Item Env:\PYTHONPATH -ErrorAction SilentlyContinue
  } else {
    $env:PYTHONPATH = $OldPythonPath
  }
  if ($null -eq $OldPythonUtf8) {
    Remove-Item Env:\PYTHONUTF8 -ErrorAction SilentlyContinue
  } else {
    $env:PYTHONUTF8 = $OldPythonUtf8
  }
}
