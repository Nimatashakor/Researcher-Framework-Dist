<#
.SYNOPSIS
    PreToolUse hook - validates tool invocations against Three-Zone and blind/scoped isolation rules.

.DESCRIPTION
    Receives JSON on stdin from a PreToolUse hook event (supports both VS Code tool_name/tool_input
    and camelCase toolName/toolArgs). Returns permissionDecision: allow | ask | deny, or {} (defer)
    for terminal tools so host terminal auto-approve rules apply.
    Logs decisions to .github/hooks/audit.log.
#>

$inputJson     = [Console]::In.ReadToEnd()
$timestamp     = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$toolName      = "unparsed"
$workspaceRoot = $PWD.Path

function Normalize-ToolName {
    param([string]$Name)
    if ([string]::IsNullOrWhiteSpace($Name)) { return "" }
    return ($Name.ToLowerInvariant() -replace '[/-]', '_')
}

function Write-AuditLog {
    param([string]$Line)
    try {
        $logDir  = Join-Path (Join-Path $workspaceRoot ".github") "hooks"
        $logFile = Join-Path $logDir "audit.log"
        if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
        if ((Test-Path $logFile) -and ((Get-Item $logFile).Length -gt 262144)) {
            $allLines = Get-Content $logFile -Tail 800
            Set-Content -Path $logFile -Value $allLines -Encoding UTF8
        }
        $bytes = (New-Object System.Text.UTF8Encoding($false)).GetBytes($Line + [Environment]::NewLine)
        for ($attempt = 0; $attempt -lt 10; $attempt++) {
            try {
                $stream = [System.IO.File]::Open($logFile, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write, [System.IO.FileShare]::ReadWrite)
                try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
                return
            } catch [System.IO.IOException] {
                Start-Sleep -Milliseconds (25 + 25 * $attempt)
            }
        }
    } catch {
        # best effort
    }
}

function Write-Decision {
    param(
        [string]$Decision,
        [string]$Reason
    )
    Write-AuditLog "$timestamp | $Decision | $toolName | $Reason"
    if ($Decision -eq "defer") {
        "{}"
        return
    }
    $output = @{
        permissionDecision       = $Decision
        permissionDecisionReason = $Reason
        hookSpecificOutput       = @{
            hookEventName            = "PreToolUse"
            permissionDecision       = $Decision
            permissionDecisionReason = $Reason
        }
    }
    $output | ConvertTo-Json -Depth 5 -Compress
}

function Resolve-NormalizedPath {
    param([string]$FilePath)
    if ([string]::IsNullOrWhiteSpace($FilePath)) { return $null }
    $candidatePath = [Environment]::ExpandEnvironmentVariables($FilePath)
    if (-not [System.IO.Path]::IsPathRooted($candidatePath)) {
        $candidatePath = Join-Path $workspaceRoot $candidatePath
    }
    return [System.IO.Path]::GetFullPath($candidatePath).TrimEnd('\', '/')
}

function Get-RepoRelativeUnixPath {
    param([string]$FilePath)
    $resolved = Resolve-NormalizedPath $FilePath
    if (-not $resolved) { return "" }
    if ($resolved.StartsWith($workspaceRoot + '\', [System.StringComparison]::OrdinalIgnoreCase) -or
        $resolved.StartsWith($workspaceRoot + '/', [System.StringComparison]::OrdinalIgnoreCase)) {
        return $resolved.Substring($workspaceRoot.Length + 1).Replace('\', '/')
    }
    return $resolved.Replace('\', '/')
}

function Test-PathInsideWorkspace {
    param([string]$FilePath)
    if (-not $FilePath) { return $true }
    try {
        $resolved = Resolve-NormalizedPath $FilePath
        if (-not $resolved) { return $false }
        return (
            $resolved.Equals($workspaceRoot, [System.StringComparison]::OrdinalIgnoreCase) -or
            $resolved.StartsWith($workspaceRoot + '\', [System.StringComparison]::OrdinalIgnoreCase) -or
            $resolved.StartsWith($workspaceRoot + '/', [System.StringComparison]::OrdinalIgnoreCase)
        )
    } catch {
        return $false
    }
}

function Test-PathInsideSessionPlan {
    param([string]$FilePath)
    if (-not $FilePath -or [string]::IsNullOrWhiteSpace($env:USERPROFILE)) { return $false }
    try {
        $resolved = Resolve-NormalizedPath $FilePath
        if (-not $resolved) { return $false }
        $root = [System.IO.Path]::GetFullPath((Join-Path (Join-Path $env:USERPROFILE '.copilot') 'session-state')).TrimEnd('\', '/')
        $pattern = '^' + [regex]::Escape($root) + '\\[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}\\(plan\.md|files\\.+)$'
        return ($resolved -match $pattern)
    } catch {
        return $false
    }
}

function Test-PathAllowedForEdit {
    param([string]$FilePath)
    return ((Test-PathInsideWorkspace $FilePath) -or (Test-PathInsideSessionPlan $FilePath))
}

function Test-IsZone1Path {
    param([string]$FilePath)
    $rel = Get-RepoRelativeUnixPath $FilePath
    if (-not $rel) { return $false }
    if (
        $rel -ieq 'src/research_arch/governance_gate.py' -or
        $rel -ieq 'src/research_arch/_eval_worker.py' -or
        $rel -ieq 'src/research_arch/_eval_worker_core.py' -or
        $rel -ieq 'src/research_arch/adapters/adapter_base.py' -or
        $rel -ieq 'src/research_arch/scheduler/compute_gate.py' -or
        $rel -ieq 'research/pipeline_lock.json' -or
        $rel -ieq 'research/dataset_manifest.json' -or
        $rel -ieq 'research/project.json' -or
        $rel -ieq 'research/evaluation_budget_ledger.json' -or
        $rel -ieq 'docs/scientific_contract.md'
    ) {
        return $true
    }
    return (($rel -match '^(?i)src/[^/]+/adapters/') -or ($rel -match '^(?i)src/[^/]+/methods/baseline_[^/]+/'))
}

function Get-InputFilePath {
    param($Obj)
    if ($null -eq $Obj) { return $null }
    foreach ($k in @('filePath', 'file_path', 'path', 'target_file', 'uri')) {
        $prop = $Obj.PSObject.Properties[$k]
        if ($prop -and $prop.Value) { return [string]$prop.Value }
    }
    return $null
}

trap {
    Write-Decision -Decision "ask" -Reason ("Hook error - requesting user approval: " + $_.Exception.Message)
    exit 0
}

$hookInput = $inputJson | ConvertFrom-Json
$toolName  = if ($hookInput.tool_name) { [string]$hookInput.tool_name } else { [string]$hookInput.toolName }
$toolInput = if ($null -ne $hookInput.tool_input) { $hookInput.tool_input } else { $hookInput.toolArgs }
if ($toolInput -is [string]) {
    try { $toolInput = $toolInput | ConvertFrom-Json } catch { $toolInput = $null }
}

if ($hookInput.cwd) {
    if (Test-Path -LiteralPath $hookInput.cwd) {
        $workspaceRoot = [System.IO.Path]::GetFullPath((Resolve-Path -LiteralPath $hookInput.cwd).Path).TrimEnd('\', '/')
    } else {
        $workspaceRoot = [System.IO.Path]::GetFullPath($hookInput.cwd).TrimEnd('\', '/')
    }
} else {
    $workspaceRoot = [System.IO.Path]::GetFullPath($workspaceRoot).TrimEnd('\', '/')
}

$callerAgent = ""
foreach ($ak in @('agent', 'agentName', 'agent_name', 'subagent_type', 'subagentType')) {
    $ap = $hookInput.PSObject.Properties[$ak]
    if ($ap -and $ap.Value) { $callerAgent = [string]$ap.Value; break }
}

$toolNameNormalized = Normalize-ToolName $toolName

# -- Read-only tools: enforce blind/scoped isolation, otherwise allow -------
$readOnlyTools = @(
    'read_file', 'grep_search', 'file_search', 'list_dir', 'semantic_search', 'get_errors',
    'vscode_listcodeusages', 'manage_todo_list', 'memory', 'tool_search', 'view_image',
    'session_store_sql', 'terminal_last_command', 'terminal_selection', 'get_task_output',
    'testfailure', 'copilot_getnotebooksummary', 'read_notebook_cell_output',
    'view', 'read', 'grep', 'glob', 'update_todo', 'todowrite', 'ask_user', 'askuserquestion',
    'tool_search_tool', 'sql', 'report_intent', 'skill', 'read_agent', 'list_agents',
    'read_powershell', 'list_powershell',
    'search_codebase', 'search_filesearch', 'search_textsearch', 'search_listdirectory', 'search_usages', 'search_searchsubagent',
    'codebase', 'filesearch', 'textsearch', 'listdirectory', 'searchsubagent', 'usages',
    'read_readfile', 'read_problems', 'read_terminalselection', 'read_terminallastcommand',
    'readfile', 'problems', 'terminalselection', 'terminallastcommand',
    'vscode_getprojectsetupinfo', 'getprojectsetupinfo', 'vscode_askquestions', 'askquestions', 'todo'
)

if ($readOnlyTools -contains $toolNameNormalized) {
    $rawReadPath = Get-InputFilePath $toolInput
    if ($rawReadPath) {
        $relRead = Get-RepoRelativeUnixPath $rawReadPath
        $normFull = (Resolve-NormalizedPath $rawReadPath)
        $vaultEnvRoot = if ($env:RESEARCH_ARCH_VAULT_ROOT) { Resolve-NormalizedPath $env:RESEARCH_ARCH_VAULT_ROOT } else { $null }
        $isVaultRead = ($normFull -and ($normFull.Replace('\', '/').ToLowerInvariant() -match '\.research_arch/vaults')) -or (
            $vaultEnvRoot -and $normFull -and (
                $normFull.Equals($vaultEnvRoot, [System.StringComparison]::OrdinalIgnoreCase) -or
                $normFull.StartsWith($vaultEnvRoot + '\', [System.StringComparison]::OrdinalIgnoreCase) -or
                $normFull.StartsWith($vaultEnvRoot + '/', [System.StringComparison]::OrdinalIgnoreCase)
            )
        )
        if ($isVaultRead) {
            Write-Decision -Decision "deny" -Reason "Vault guard: sealed Tier 2/3 vaults cannot be read directly."
            exit 0
        }
        if ($relRead -match '^(?i)(\.venv/|vendor/|research/current/index\.json$|research/browser/)') {
            Write-Decision -Decision "deny" -Reason "Token/binary guard: do not read .venv/, vendor/, research/browser/, or raw index.json directly; use catalog intake/status/leaderboard --json."
            exit 0
        }
        if ($callerAgent.Trim() -match '^(?i)@?outside[-_]?the[-_]?box[-_]?thinker$') {
            if ($relRead -match '^(?i)(src/[^/]+/methods/|research/current/|research/assumptions\.json$|research/dialectics_and_governance\.json$|research/evaluation_budget_ledger\.json$|research/dataset_manifest\.json$|Ideas\.md$|Plan\.md$)') {
                Write-Decision -Decision "deny" -Reason "Blind isolation contract: outside-the-box-thinker may read ONLY 'vision-brief', never methods, scores, assumptions, or Ideas.md."
                exit 0
            }
        }
        if ($callerAgent.Trim() -match '^(?i)@?concept[-_]?explainer$') {
            if ($relRead -match '^(?i)(research/evaluation_budget_ledger\.json$|research/current/index\.json$|research/current/brief\.md$|Ideas\.md$|src/[^/]+/methods/)') {
                Write-Decision -Decision "deny" -Reason "Scoped isolation contract: concept-explainer may read ONLY 'explain-brief <METHOD_ID>', never ledger, index, or other methods."
                exit 0
            }
        }
    }
    Write-Decision -Decision "allow" -Reason "Read-only tool"
    exit 0
}

# -- Edit tools: workspace-bounded, Zone 1 prompts 'ask' ------------------
$editTools = @(
    'edit_createfile', 'edit_editfiles', 'edit_createdirectory',
    'createfile', 'editfiles', 'createdirectory',
    'create_file', 'replace_string_in_file', 'multi_replace_string_in_file', 'edit_notebook_file',
    'create', 'edit', 'write', 'str_replace_editor'
)

if ($editTools -contains $toolNameNormalized) {
    $filePath = Get-InputFilePath $toolInput
    $batch = @()
    if ($toolInput.files)        { $batch += @($toolInput.files) }
    if ($toolInput.replacements) { $batch += @($toolInput.replacements | ForEach-Object { $_.filePath }) }
    if ($batch.Count -gt 0) {
        foreach ($f in $batch) {
            if (-not $f -or -not (Test-PathAllowedForEdit $f)) {
                Write-Decision -Decision "deny" -Reason "Path outside workspace or missing: $f"
                exit 0
            }
            if (Test-IsZone1Path $f) {
                Write-Decision -Decision "ask" -Reason "Zone 1 frozen yardstick file edit requires explicit user approval: $f"
                exit 0
            }
        }
        Write-Decision -Decision "allow" -Reason "Edit tool within workspace (Zone 2/3)"
        exit 0
    }

    if (-not $filePath) {
        Write-Decision -Decision "ask" -Reason "Edit tool with no determinable file path"
        exit 0
    }
    if (-not (Test-PathAllowedForEdit $filePath)) {
        Write-Decision -Decision "deny" -Reason "Path outside workspace: $filePath"
        exit 0
    }
    if (Test-IsZone1Path $filePath) {
        Write-Decision -Decision "ask" -Reason "Zone 1 frozen yardstick file edit requires explicit user approval: $filePath"
        exit 0
    }

    $reason = if (Test-PathInsideWorkspace $filePath) { "Edit tool within workspace" } else { "Edit tool within Copilot session-state plan folder" }
    Write-Decision -Decision "allow" -Reason $reason
    exit 0
}

# -- Terminal tools: defer to host terminal rules -------------------------
$terminalTools = @(
    'execute_runinterminal', 'execute_getterminaloutput',
    'execute_awaitterminal', 'execute_killterminal',
    'runinterminal', 'getterminaloutput', 'awaitterminal', 'killterminal',
    'run_in_terminal', 'get_terminal_output', 'send_to_terminal', 'kill_terminal',
    'powershell', 'bash'
)

if ($terminalTools -contains $toolNameNormalized) {
    Write-Decision -Decision "defer" -Reason "Terminal tool - deferred to host terminal rules"
    exit 0
}

# -- Web/fetch tools: ask -------------------------------------------------
$webTools = @('web_fetch', 'fetch', 'web/fetch', 'fetch_webpage', 'webfetch', 'web_search', 'websearch')
if (($webTools | ForEach-Object { Normalize-ToolName $_ }) -contains $toolNameNormalized) {
    Write-Decision -Decision "ask" -Reason "Web fetch requires user review"
    exit 0
}

# -- Sub-agent invocation: allow ------------------------------------------
if ($toolNameNormalized -in @('agent', 'task', 'runsubagent', 'execution_subagent', 'write_agent')) {
    Write-Decision -Decision "allow" -Reason "Sub-agent invocation"
    exit 0
}

# -- Default: ask for unknown tools ---------------------------------------
Write-Decision -Decision "ask" -Reason "Unknown tool - requesting user approval"
exit 0
