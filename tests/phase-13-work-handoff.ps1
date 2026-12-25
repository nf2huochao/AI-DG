# Synthetic lifecycle checks only. No role, platform or real user approval is asserted.
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $PSScriptRoot
$run=Join-Path $root ('.test-artifacts/handoff-'+[guid]::NewGuid().ToString('N'))
$p=Join-Path $run 'sample'
$skill=Join-Path $run 'host/skills/aidg'
$null=& "$root/scripts/install-local-skill.ps1" -Portable -TargetPath $skill
if ([IO.File]::ReadAllText("$skill/SKILL.md") -cnotmatch '(?m)^name: aidg\r?$') {throw 'Portable entry'}
function Reject($action,$code) {
    try { $null=& $action } catch { if ($_.Exception.Message -like "*$code*") {return}; throw }
    throw "Expected $code"
}
function Save($file,$text) { [IO.File]::WriteAllText("$p/$file",$text) }
function Record($entry) {
    Save 'input.json' ($entry|ConvertTo-Json)
    $null=& "$skill/scripts/add-project-memory.ps1" -ProjectPath $p -EntryPath "$p/input.json"
}
function SendBrief {
    Save 'brief.json' ($b|ConvertTo-Json)
    & "$root/scripts/get-work-handoff.ps1" -ProjectPath $p -BriefRef brief.json
}
function ReceiveBrief {
    & "$skill/scripts/get-work-handoff.ps1" -ProjectPath $p -BriefRef brief.json -PacketRef packet.json | ConvertFrom-Json
}
$null=New-Item -ItemType Directory -Path $p
$null=& "$root/scripts/init-governance.ps1" -ProjectPath $p -ProjectId 'local-example'
foreach ($file in 'lesson','review','approval','withdrawal') { Save "$file.md" "fixture $file" }
$b=@{project_id='foreign';goal='estimate';task='inspect';counterexample='wrong version';pending='publication';handoff='recalculate';basis=@('A')}
Reject { SendBrief } 'HANDOFF_PROJECT_MISMATCH'
$b.project_id='local-example'
$b.authority_granted=$true
Reject { SendBrief } 'HANDOFF_UNKNOWN_FIELD'
$b.Remove('authority_granted')
$b.task='token=fixture'
Reject { SendBrief } 'HANDOFF_REDACTION_REQUIRED'
$b.task='inspect'
foreach ($id in 'A','B') {
    $row=@{id="initial$id";key="rule$id";kind='EXPERIENCE';state='CANDIDATE';project_id=$b.project_id;summary='do not export this';source_ref='lesson.md'}
    Record $row
    $b.basis=@($row.id)
    Reject { SendBrief } 'HANDOFF_INVALID_BASIS'
    $row.supersedes=$row.id;$row.id=$id;$row.state='CONFIRMED';$row.reason='reviewed'
    $row.review_ref='review.md';$row.approval_ref='approval.md'
    if ($id -eq 'B') { $row.retry_when='new measurement' }
    Record $row
}
$b.basis=@('A','B')
$packet=SendBrief
if ($packet -match 'do not export|approval.md|lesson.md|thread_id') {throw 'Unrequested data in packet'}
Save 'packet.json' $packet
$match=ReceiveBrief
if ($match.stage -ne 'LOCAL_CONTEXT_MATCH' -or $match.authority_granted -or !$match.context.basis[1].check_retry_condition) {throw 'Wrong context'}
# Windows PowerShell escapes ampersands. The receiver must still recheck the same values.
$b.task='inspect & compare'
$packet=SendBrief
Save 'packet.json' ($packet.Replace('&','\u0026'))
if ((ReceiveBrief).context.task -cne $b.task) {throw 'Escaped content mismatch'}
Save 'packet.json' ($packet.Replace('inspect','publish'))
Reject { ReceiveBrief } 'HANDOFF_STALE_OR_CHANGED'
Save 'packet.json' $packet
Save 'lesson.md' 'replaced'
Reject { ReceiveBrief } 'HANDOFF_INVALID_BASIS'
Save 'lesson.md' 'fixture lesson'
Record @{id='stop';key='ruleB';kind='EXPERIENCE';state='RETIRED';project_id=$b.project_id;summary='withdrawn';supersedes='B';source_ref='withdrawal.md';reason='withdrawn'}
Reject { ReceiveBrief } 'HANDOFF_INVALID_BASIS'
$b.basis=@('A')
Save 'packet.json' (SendBrief)
if ((ReceiveBrief).context.basis[0].id -ne 'A') {throw 'Valid lesson lost'}
Save '.ai-governance/PENDING-HUMAN-APPROVALS.md' 'new approval needed'
Reject { ReceiveBrief } 'HANDOFF_STALE_OR_CHANGED'
Save 'packet.json' (SendBrief)
if ((ReceiveBrief).stage -ne 'LOCAL_CONTEXT_MATCH') {throw 'Recovery failed'}
Write-Output 'PASS: portable install, local comparison, project isolation, drift, withdrawal and recovery'
