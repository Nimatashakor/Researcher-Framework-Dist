@echo off
setlocal
set "REPO_ROOT=%~dp0"
if "%REPO_ROOT:~-1%"=="\" set "REPO_ROOT=%REPO_ROOT:~0,-1%"
set "NEED_BOOTSTRAP=1"
if exist "%REPO_ROOT%\.venv\Scripts\python.exe" (
  "%REPO_ROOT%\.venv\Scripts\python.exe" -c "import sys, research_arch; raise SystemExit(0 if (sys.version_info >= (3, 11) and [int(x) for x in research_arch.__version__.split(chr(46))[:3]] >= [2, 7, 0]) else 1)" >nul 2>nul
  if not errorlevel 1 set "NEED_BOOTSTRAP=0"
)
if "%NEED_BOOTSTRAP%"=="1" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%REPO_ROOT%\tools\setup_venv.ps1" -RepoRoot "%REPO_ROOT%" 1>&2
  if errorlevel 1 exit /b %errorlevel%
)
set "PYTHONUTF8=1"
if defined PYTHONPATH (
  set "PYTHONPATH=%REPO_ROOT%\src;%PYTHONPATH%"
) else (
  set "PYTHONPATH=%REPO_ROOT%\src"
)
"%REPO_ROOT%\.venv\Scripts\python.exe" -m research_arch.cli --root "%REPO_ROOT%" %*
exit /b %errorlevel%
