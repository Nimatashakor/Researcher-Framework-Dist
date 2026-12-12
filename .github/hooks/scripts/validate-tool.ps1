<#
.SYNOPSIS
    PreToolUse hook - delegates to research_arch.catalog.hook_guard with pre-.venv fallback.
#>

$inputJson     = [Console]::In.ReadToEnd()
$workspaceRoot = $PWD.Path
$parsedCwd     = $null

try {
    $parsedObj = $inputJson | ConvertFrom-Json
    if ($parsedObj.cwd -and (Test-Path -LiteralPath $parsedObj.cwd)) {
        $workspaceRoot = (Resolve-Path -LiteralPath $parsedObj.cwd).Path
    }
} catch {
    $parsedObj = $null
}

$venvPy = Join-Path $workspaceRoot ".venv\Scripts\python.exe"
if (Test-Path -LiteralPath $venvPy) {
    try {
        $prevPP = $env:PYTHONPATH
        $srcDir = Join-Path $workspaceRoot "src"
        if (Test-Path -LiteralPath $srcDir) {
            $env:PYTHONPATH = if ($prevPP) { "$srcDir;$prevPP" } else { $srcDir }
        }
        $out = $inputJson | & $venvPy -c "from research_arch.catalog.hook_guard import main; raise SystemExit(main())" 2>$null
        $rc = $LASTEXITCODE
        $env:PYTHONPATH = $prevPP
        if ($rc -eq 0 -and $out -and $out.Trim().StartsWith("{")) {
            [Console]::Out.Write($out.Trim())
            exit 0
        }
    } catch {
        # fall through to lightweight pre-bootstrap guard
    }
}

$toolName = if ($parsedObj -and $parsedObj.tool_name) { [string]$parsedObj.tool_name } elseif ($parsedObj) { [string]$parsedObj.toolName } else { "" }
$norm = ($toolName.ToLowerInvariant() -replace '[/-]', '_')
$termSet = @('execute_runinterminal','execute_getterminaloutput','execute_awaitterminal','execute_killterminal','runinterminal','getterminaloutput','awaitterminal','killterminal','run_in_terminal','get_terminal_output','send_to_terminal','kill_terminal','powershell','bash','run_command')

if ($termSet -contains $norm) {
    if ($inputJson -match '(?i)(\.research_arch[\\/]+vaults|RESEARCH_ARCH_VAULT_ROOT)') {
        '{"permissionDecision":"deny","permissionDecisionReason":"Vault guard: terminal access to vaults is blocked.","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Vault guard: terminal access to vaults is blocked."}}'
    } else {
        "{}"
    }
    exit 0
}
if ($norm -in @('agent','task','runsubagent','execution_subagent','write_agent','invoke_subagent')) {
    '{"permissionDecision":"allow","permissionDecisionReason":"Sub-agent invocation","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow","permissionDecisionReason":"Sub-agent invocation"}}'
    exit 0
}
if ($norm -in @('read_file','grep_search','file_search','list_dir','read','view','grep','glob')) {
    if ($inputJson -match '(?i)(\.venv[\\/]|vendor[\\/]|(\.?research)[\\/]browser[\\/]|(\.?research)[\\/]current[\\/]index\.json|\.research_arch[\\/]vaults)') {
        '{"permissionDecision":"deny","permissionDecisionReason":"Vault/binary/token guard","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Vault/binary/token guard"}}'
    } else {
        '{"permissionDecision":"allow","permissionDecisionReason":"Read-only tool","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow","permissionDecisionReason":"Read-only tool"}}'
    }
    exit 0
}
'{"permissionDecision":"ask","permissionDecisionReason":"Pre-bootstrap hook fallback requires user confirmation","hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"ask","permissionDecisionReason":"Pre-bootstrap hook fallback requires user confirmation"}}'
exit 0
