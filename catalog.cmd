@echo off
setlocal
set "REPO_ROOT=%~dp0"
if "%REPO_ROOT:~-1%"=="\" set "REPO_ROOT=%REPO_ROOT:~0,-1%"
if not exist "%REPO_ROOT%\.venv\Scripts\python.exe" (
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
