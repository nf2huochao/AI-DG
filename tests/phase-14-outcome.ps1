# One real local deliverable, no team, synthetic specification and judgement requests.
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$p=(New-Item -ItemType Directory -Path "$root/.test-artifacts/outcome-$([guid]::NewGuid())").FullName
function Save($name,$value) { [IO.File]::WriteAllText("$p/$name",$value) }
function Assess([switch]$Resume) {
    $argsForRun=@{ProjectPath=$p;OutcomeRef='goal.json'}
    if ($Resume) { $argsForRun.PreviousReceiptRef='first.json' }
    & "$root/scripts/check-work-draft.ps1" @argsForRun | ConvertFrom-Json
}
function Assert($ok,$why) { if (!$ok) { throw $why } }
$copy=@{id='sku';method='COPY_RULES';expected='Correct model';source_ref='spec.txt';required=@('AD-20');forbidden=@('waterproof')}
$tone=@{id='tone';method='USER';expected='Does it fit our voice?'}
$expert=@{id='accuracy';method='REVIEW';expected='No unsupported claims'}
$goal=@{goal='Decide whether to use the copy';stop_condition='Draft only';delivery_ref='actual.txt';criteria=@($copy,$tone,$expert)}
function Contract { Save 'goal.json' ($goal|ConvertTo-Json -Depth 5) }
Save 'spec.txt' 'AD-20'
Save 'internal.txt' 'AD-20'
Save 'actual.txt' 'AD-200'
Contract
$a=Assess
Assert ($a.stage -eq 'REWORK' -and $a.items.Count -eq 3 -and $a.items[0].reason -eq 'WORK_ATTRIBUTE_MISSING') 'A similar model or correct internal draft passed'
Save 'actual.txt' 'AD-20'
$a=Assess
Assert ($a.stage -eq 'NEEDS_REVIEW' -and $a.items[0].status -eq 'MATCH' -and $a.items[1].status -eq 'NEEDS_USER' -and $a.items[2].status -eq 'NEEDS_REVIEW') 'Subjective or professional work auto-accepted'
Assert (!$a.user_accepted -and !$a.independent_review -and !$a.may_publish -and !$a.authority_granted) 'Draft granted rights'
Save 'first.json' ($a | ConvertTo-Json -Depth 8)
Assert ((Assess -Resume).changed.Count -eq 0) 'Unchanged handoff failed'
Save 'spec.txt' 'AD-20 revised'
$b=Assess -Resume
Assert ($b.stage -eq 'RECHECK' -and $b.changed.Count -eq 1 -and $b.changed[0] -eq 'source_sku') 'Missed source drift'
Save 'actual.txt' 'AD-20 waterproof'
Assert ((Assess -Resume).stage -eq 'REWORK') 'Drift hid failing rule'
Save 'actual.txt' 'AD-20'
$goal.criteria=@($copy)
Contract
Assert ((Assess -Resume).changed -contains 'contract') 'Dropped question hidden'
$copy.source_ref='actual.txt'
Contract
try { $null=Assess; throw 'Draft was its own source' } catch { if ($_.Exception.Message -notmatch 'WORK_SELF_SOURCE') {throw} }
$copy.source_ref='missing.txt'
Contract
Assert ((Assess).stage -eq 'NEEDS_EVIDENCE') 'Missing source hidden'
$goal.criteria=@($tone)
Contract
Assert ((Assess).stage -eq 'NEEDS_USER') 'User question inferred'
$goal.criteria=@(@{id='reopen';method='EXACT_TEXT';expected='AD-20'})
Contract
Assert ((Assess).stage -eq 'LOCAL_MATCH') 'Local check failed'
$goal.criteria=@(@{id='citation';method='SOURCE_EXCERPT';expected='Term';source_ref='spec.txt';source_url='https://example.org/terms';as_of='2020-01-01'})
Save spec.txt 'Term'
Save actual.txt "Term`n2020-01-01 https://example.org/terms"
Contract
Assert ((Assess).items[0].reason -eq 'WORK_CITATION_UNPAIRED') 'Source URL incorrectly paired'
Save actual.txt "Term https://example.org/terms`n2020-01-01"
Assert ((Assess).stage -eq 'LOCAL_MATCH') 'Paired citation rejected'
$goal.criteria=@(@{id='total';method='SCALE_INTEGER';source_ref='data.json';field='size';unit='bytes';factor=10000;assumption='full';expected='1623170000 bytes'})
Save data.json '{"size":162317}'
Save actual.txt '1623170000 bytes'
Contract
Assert ((Assess).stage -eq 'LOCAL_MATCH') 'Wrong numeric projection'
Save data.json '{"size":144265}'
Assert ((Assess).stage -eq 'CHECK_INPUT') 'Old version hidden'
$other="$p/another"
$null=New-Item -ItemType Directory -Path $other
Copy-Item "$p/first.json","$p/actual.txt","$p/goal.json" $other
try { $null=& "$root/scripts/check-work-draft.ps1" -ProjectPath $other -OutcomeRef goal.json -PreviousReceiptRef first.json; throw 'Reused other project' }
catch { if ($_.Exception.Message -notmatch 'WORK_RECEIPT_SCOPE') {throw} }
Assert (!(Test-Path "$p/.ai-governance")) 'Unexpected team creation'
# The high-level validator must reject the same broken relay as check-relay.
$broken=(New-Item -ItemType Directory -Path "$p/broken").FullName
$null=& "$root/scripts/init-governance.ps1" -ProjectPath $broken -ProjectId check
$null=& "$root/scripts/validate-governance.ps1" -ProjectPath $broken
Save 'broken/.ai-governance/RELAY_EVENTS.jsonl' '{"event":"PASS","project_id":"check"}'
try { $null=& "$root/scripts/validate-governance.ps1" -ProjectPath $broken; throw 'A bare PASS was accepted' }
catch { if ($_.Exception.Message -notmatch 'missing or empty mission_id') {throw} }
Write-Output 'PASS: real delivery, mixed assessment, drift, missing evidence, recovery and boundaries'
