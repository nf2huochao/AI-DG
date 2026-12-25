# Read-only. Verify a curated brief against the same local workspace on both hosts.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$ProjectPath, [Parameter(Mandatory)][string]$BriefRef,
      [string]$PacketRef)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'project-memory.ps1')
$project=(Resolve-Path -LiteralPath $ProjectPath).Path
$g=Join-Path $project '.ai-governance'
$file=Get-MemoryFile $project
if (!$file) { throw 'HANDOFF_MEMORY_REQUIRED' }
$path=Resolve-ProjectEvidence $project $BriefRef 'brief'
try { $b=[IO.File]::ReadAllText($path) | ConvertFrom-Json } catch { throw 'HANDOFF_INVALID_JSON' }
$fields=@('project_id','goal','task','counterexample','pending','handoff')
foreach ($name in $b.PSObject.Properties.Name) {
    if ($name -cnotin ($fields + @('task_id','basis'))) { throw 'HANDOFF_UNKNOWN_FIELD' }
}
function Assert-BriefText($value) {
    if ($value -isnot [string] -or !$value.Trim() -or $value.Length -gt 240 -or
        $value -match '[\x00-\x1f]|[a-z]:[\\/]|\\\\|(?:^|\s)/(?:home|Users|root)/|Bearer\s|sk-[\w-]{12}|(?:password|token|secret|api[_-]?key|cookie)\s*[:=]') {
        throw 'HANDOFF_REDACTION_REQUIRED'
    }
}
foreach ($name in $fields) { Assert-BriefText $b.$name }
if ($b.project_id -cne $file.ProjectId) { throw 'HANDOFF_PROJECT_MISMATCH' }
if ($b.basis -isnot [array] -or $b.basis.Count -gt 32) { throw 'HANDOFF_BASIS_LIST_REQUIRED' }
$memory=Read-ProjectMemory $project $file
$events=Join-Path $g 'RELAY_EVENTS.jsonl'
$mission=$null
if ((Get-Item -LiteralPath $events).Length) {
    $status=& "$PSScriptRoot/get-onboarding-status.ps1" -ProjectPath $project -AsJson -DiscoveryRoots @((Split-Path -Parent (Split-Path -Parent $PSScriptRoot))) | ConvertFrom-Json
    if ($status.stage -ne 'RESUME_RELAY') { throw "HANDOFF_RECHECK_REQUIRED: $($status.stage)" }
    Assert-BriefText $b.task_id
    if ($b.task_id -cne $status.current_task) { throw 'HANDOFF_TASK_MISMATCH' }
    $mission=$status.current_mission
    foreach ($id in $status.memory.basis_ids) {
        if ($id -cnotin $b.basis) { throw 'HANDOFF_MISSING_TASK_BASIS' }
    }
} elseif ($null -ne $b.task_id) { throw 'HANDOFF_NO_ACTIVE_TASK' }

# References only. Never copy source text, review records, paths, role handles or access grants.
$basis=@(foreach ($id in $b.basis) {
    Assert-BriefText $id
    $row=$memory.ById[$id]
    if (!$row -or $row.id -cne $id -or $memory.Issues.ContainsKey($id) -or
        ($row.mission_id -and $row.mission_id -cne $mission)) { throw 'HANDOFF_INVALID_BASIS' }
    [ordered]@{id=$id;kind=$row.kind;check_retry_condition=[bool]$row.retry_when}
})
# Detect drift, not authenticity. The original brief must remain locally available.
$checks=@((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash)
foreach ($name in 'ROLE-MAP.md','PROJECT-MEMORY.jsonl','RELAY_EVENTS.jsonl','DECISIONS.md','ARCHITECTURE-NO-GO.md','PENDING-HUMAN-APPROVALS.md','CURRENT_MISSION.md','PROJECT-STARTUP-SUMMARY.md','CHARTER.md','DEVELOPMENT-RULES.md') {
    $source=Join-Path $g $name
    if (Test-Path -LiteralPath $source -PathType Leaf) { $checks+=(Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash }
    else { $checks+='-' }
}
$sha=[Security.Cryptography.SHA256]::Create()
try { $stamp=[Convert]::ToBase64String($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes(($checks -join '|')))) }
finally { $sha.Dispose() }
$packet=[ordered]@{
    schema='aidg-local/1';project_id=$file.ProjectId;goal=$b.goal;task_id=$b.task_id;task=$b.task
    basis=$basis;counterexample=$b.counterexample;pending=$b.pending;handoff=$b.handoff;checkpoint=$stamp
    authority_granted=$false;may_start_mission=$false
}
$json=$packet | ConvertTo-Json -Depth 5 -Compress
if (!$PSBoundParameters.ContainsKey('PacketRef')) { return $json }
$received=Resolve-ProjectEvidence $project $PacketRef 'packet'
# PS 5.1 escapes <, > and & in JSON. Compare values re-encoded by the same host.
try {
    $raw=[IO.File]::ReadAllText($received)
    if ($raw -notmatch '^\s*\{') { throw 'object required' }
    $normalized=$raw | ConvertFrom-Json | ConvertTo-Json -Depth 5 -Compress
} catch { throw 'HANDOFF_INVALID_JSON' }
if (!$json.Equals($normalized)) { throw 'HANDOFF_STALE_OR_CHANGED' }
[ordered]@{
    stage='LOCAL_CONTEXT_MATCH';context=$packet;authority_granted=$false;may_start_mission=$false
    required_checks=@('LOCAL_TOOLS','LOCAL_PERMISSIONS','SOURCE_AND_RETRY_CONDITIONS','INDEPENDENT_REVIEW')
} | ConvertTo-Json -Depth 6 -Compress
