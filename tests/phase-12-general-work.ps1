# Local fixtures exercise the real writer and read-only checker, never real approvals.
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot
$s="$root/scripts"
$p=(New-Item -ItemType Directory -Path "$root/.test-artifacts/general-$([guid]::NewGuid())").FullName
function Save($name,$value) { [IO.File]::WriteAllText("$p/$name",$value,[Text.UTF8Encoding]::new($false)) }
function Reject([scriptblock]$case,$errorCode) {
    $before=(Get-FileHash $log).Hash
    try { & $case } catch {
        if ($_.Exception.Message -notmatch $errorCode -or (Get-FileHash $log).Hash -ne $before) { throw }
        return
    }
    throw "Missing rejection: $errorCode"
}
$null=& "$s/init-governance.ps1" -ProjectPath $p -ProjectId work
$log="$p/.ai-governance/RELAY_EVENTS.jsonl"
$map=[IO.File]::ReadAllText("$p/.ai-governance/ROLE-MAP.md")
foreach ($role in 'CORE_ARCHITECT','MISSION_PLANNER','BUILD_EXECUTOR') {
    $mode=if ($role -eq 'CORE_ARCHITECT') {'CURRENT_CONTEXT | REUSE_CURRENT'} else {'CREATED_THREAD | ENSURE'}
    $map=$map -replace "(?m)^\| $role \|.*$", "| $role | $role | $mode | t-$role | t-$role | BOUND |"
}
Save '.ai-governance/ROLE-MAP.md' $map
$rules=@(
    @{id='source';method='SOURCE_EXCERPT';source_ref='source';expected='annual review';source_url='https://example.org/report';as_of='2020-01-01';evidence_ref='memo'}
    @{id='copy';method='COPY_RULES';source_ref='spec';expected='describe only supported features';required=@('USB-C');forbidden=@('waterproof');evidence_ref='copy'}
    @{id='size';method='SCALE_INTEGER';source_ref='input';field='size';factor=10;unit='bytes';assumption='ten downloads';expected='120 bytes';evidence_ref='size'}
)
Save source 'annual review'
Save spec 'USB-C'
Save input '{"size":12}'
Save memo 'annual review https://example.org/report 2020-01-01'
Save copy 'USB-C'
Save size '120 bytes'
function Draft {
    Save rules ($rules|ConvertTo-Json -Compress)
    & "$s/check-work-draft.ps1" -ProjectPath $p -RulesRef rules | ConvertFrom-Json
}
$rules[2].factor=20
Reject { Draft } 'WORK_CALCULATION_MISMATCH'
$rules[2].factor=10
Save memo 'annual review'
Reject { Draft } 'WORK_CITATION_MISSING'
foreach ($badCitation in 'https://example.org/report.bak 2020-01-01',
    'https://example.org/report?rev=2 2020-01-01',
    '[https://example.org/report](https://example.org/wrong) 2020-01-01',
    'https://example.org/report 2020-01-010') {
    Save memo "annual review $badCitation"
    Reject { Draft } 'WORK_CITATION_MISSING'
}
Save memo 'annual review [original](https://example.org/report) 2020-01-01'
$null=Draft
Save memo 'annual review https://example.org/report 2020-01-01'
Save source 'other'
Reject { Draft } 'WORK_SOURCE_MISMATCH'
Save source 'annual review'
foreach ($eol in "`r`n","`n") {
    Save size "120 bytes$eol"
    $null=Draft
    Save size "120 bytes${eol}extra"
    Reject { Draft } 'WORK_OUTPUT_OR_UNIT_MISMATCH'
}
Save size '120 KB'
Reject { Draft } 'WORK_OUTPUT_OR_UNIT_MISMATCH'
Save size '120 bytes'
Save copy 'USB-C Waterproof'
Reject { Draft } 'WORK_PROHIBITED_CLAIM'
Save copy 'USB-C'
$ok=Draft
if ($ok.checked -ne 3 -or $ok.may_publish -or $ok.user_accepted -or $ok.independent_review -or (Get-Item $log).Length) {throw 'Draft crossed authority boundary'}
# Check the user-facing report even if the separate draft files are still correct.
Save receipt ($ok | ConvertTo-Json -Depth 5)
function ResumeDraft { & "$s/check-work-draft.ps1" -ProjectPath $p -RulesRef rules -PreviousReceiptRef receipt | ConvertFrom-Json }
$report=@"
## Listing
USB-C
## Downloads
| Downloads | Total (bytes) | Notes |
| --- | ---: | --- |
| 10 | 120 | fixture |
| 100 | 1,200 | waterproof |
"@
$sections=@(
    ($rules[1]+@{section='## Listing'})
    ($rules[2]+@{section='## Downloads';factor_header='Downloads'})
)
foreach ($item in $sections) { $item.evidence_ref='report.md' }
function CheckReport($text) {
    Save report.md $text
    Save sheet ($sections|ConvertTo-Json -Compress)
    & "$s/check-work-draft.ps1" -ProjectPath $p -RulesRef sheet | ConvertFrom-Json
}
if ((CheckReport $report).checked -ne 2) { throw 'Incorrect section coverage' }
Reject { CheckReport ($report.Replace('120','121')) } 'WORK_OUTPUT_OR_UNIT_MISMATCH'
Reject { CheckReport ($report.Replace('USB-C','USB-C waterproof')) } 'WORK_PROHIBITED_CLAIM'
Reject { CheckReport ($report.Replace('bytes','KB')) } 'WORK_TABLE_HEADER'
Reject { CheckReport ($report.Replace('100 |','10 |')) } 'WORK_TABLE_ROW'
Reject { CheckReport ($report+"`n## Listing`nUSB-C") } 'WORK_SECTION'
Reject { CheckReport ($report.Replace('USB-C','').Replace('fixture','USB-C')) } 'WORK_ATTRIBUTE_MISSING'
if ((ResumeDraft).checked -ne 3) { throw 'Draft recovery failed' }
Save rules (([IO.File]::ReadAllText("$p/rules"))+' ')
Reject { ResumeDraft } 'WORK_DRAFT_CHANGED: rules'
Save rules ($rules|ConvertTo-Json -Compress)
Save copy 'new USB-C'
Reject { ResumeDraft } 'WORK_DRAFT_CHANGED: item_copy'
Save copy 'USB-C'
Save spec 'USB-C revised'
Reject { ResumeDraft } 'WORK_DRAFT_CHANGED: source_copy'
Save spec 'USB-C'
Reject { CheckReport ($report.Replace('| 10 |','| 11 |')) } 'WORK_TABLE_ROW'
# A partial model or quantity in either file must not prove the approved attribute.
Save copy 'USB-C2'
$null=Draft
$rules[1].required_match='WHOLE'
Reject { Draft } 'WORK_ATTRIBUTE_MISSING'
Save copy 'USB-C'
Save spec 'USB-C2'
Reject { Draft } 'WORK_ATTRIBUTE_UNSUPPORTED'
$rules[1].required=@('5 W','v1.1.0')
Save spec '5 W / v1.1.0'
foreach ($badCopy in '15 W v1.1.0','0.5 W v1.1.0','5 W v1.1.01','5 W v1.1.0-beta','5 W v1.1.0.1') {
    Save copy $badCopy
    Reject { Draft } 'WORK_ATTRIBUTE_MISSING'
}
Save copy 'Power: 5 W (v1.1.0).'
$null=Draft
$rules[1].required_match='typo'
Reject { Draft } 'WORK_REQUIRED_MATCH'
$rules[1].required_match='WHOLE'
$rules[1].required=@('USB-C')
Save spec 'USB-C'
Save copy 'USB-C'
# A section can contain every required quote and URL with the two links swapped.
$swapped="2020-01-01`n- [one](https://example.org/other) annual review`n- [two](https://example.org/report) survey"
Save memo $swapped
$null=Draft # Existing contracts retain section-wide matching.
$rules[0].citation_scope='LINE'
Reject { Draft } 'WORK_CITATION_UNPAIRED'
Save memo "2020-01-01`n- annual review https://example.org/report https://example.org/other"
Reject { Draft } 'WORK_CITATION_UNPAIRED'
Save memo "2020-01-01`r`n- [one](https://example.org/report) annual review`r`n- [two](https://example.org/other) survey"
$null=Draft
$rules[0].citation_scope='typo'
Reject { Draft } 'WORK_CITATION_SCOPE'
$rules[0].citation_scope='LINE'
Save report.md $report
$rules+=@($sections[1].Clone())
$rules[-1].id='report'
$head="PROJECT_ID: work`nTASK_ID: T1`nOutcome ID: PRODUCT`n"
$l='ISOLATED_TESTED'
Save contract ($head+"Required Delivery Level: $l`nAcceptance Criteria: memo, copy, size`nStop Condition: draft only`nReview Mode: PER_CRITERION`nRequirement Ref: requirement`nCriteria JSON: "+($rules|ConvertTo-Json -Compress))
Save requirement 'Fixture: prepare a draft, never distribute'
Save hand ($head+"Observed Result: local files`nAchieved Delivery Level: $l`nBuild Ref: draft-1`nDelivery Ref: report.md")
Save review ($head+"Required Delivery Level: $l`nAchieved Delivery Level: $l`nDecision: PASS`nCore End-to-End Evidence: manifest")
$checks=@(foreach ($r in $rules) {
    @{id=$r.id;evidence_ref=$r.evidence_ref;observation=$r.expected;reason='fixture';verdict='PASS';counter_check='compare pinned input';counter_result='CLEAR'}
})
Save manifest (@{project_id='work';task_id='T1';execution_id='E1';outcome_id='PRODUCT';handoff_event_id='HANDOFF';reviewer_thread_id='t-MISSION_PLANNER';build_ref='draft-1';checks=$checks}|ConvertTo-Json -Depth 5)
function Emit($state) {
    $e=@{event=$state;status=$state;event_id=$state;schema_version=2;actor='mission-planner';thread_id='t-MISSION_PLANNER';project_id='work';task_id='T1';mission_id='M1';execution_id='E1';evidence_ref='contract'}
    if ($state -in 'ACK','WORKING','HANDOFF') { $e.actor='build-executor';$e.thread_id='t-BUILD_EXECUTOR' }
    if ($state -eq 'DISPATCH') { $e.contract_ref='contract';$e.outcome_id='PRODUCT';$e.required_delivery_level=$l;$e.target_thread_id=$e.target_handle='t-BUILD_EXECUTOR' }
    if ($state -eq 'HANDOFF') { $e.handoff_ref='hand';$e.target_thread_id=$e.target_handle='t-MISSION_PLANNER' }
    if ($state -in 'REVIEW','PASS') { $e.review_ref='review' }
    Save event ($e|ConvertTo-Json)
    $null=& "$s/add-relay-event.ps1" -ProjectPath $p -EventPath "$p/event" -ExpectedLogHash (Get-FileHash $log).Hash
}
foreach ($state in 'DISPATCH','ACK','WORKING','HANDOFF') { Emit $state }
Save report.md ($report.Replace('fixture','changed'))
Reject { Emit REVIEW } 'QUALITY_EVIDENCE_CHANGED: delivery'
Save report.md $report
$original=[IO.File]::ReadAllText("$p/manifest")
Save other.md $report
Save manifest ($original.Replace('report.md','other.md'))
Reject { Emit REVIEW } 'WORK_DELIVERY_MISMATCH'
Save manifest $original
Save input '{"size":11}'
Reject { Emit REVIEW } 'QUALITY_EVIDENCE_CHANGED'
Save input '{"size":12}'
Save memo $swapped
Reject { Emit REVIEW } 'WORK_CITATION_UNPAIRED'
Save memo 'annual review https://example.org/report.bak 2020-01-01'
Reject { Emit REVIEW } 'WORK_CITATION_MISSING'
Save memo 'annual review https://example.org/report 2020-01-01'
Save copy 'USB-C2'
Reject { Emit REVIEW } 'WORK_ATTRIBUTE_MISSING'
Save copy 'waterproof USB-C'
Reject { Emit REVIEW } 'WORK_PROHIBITED_CLAIM'
Save copy 'USB-C'
Emit REVIEW
Save memo 'changed'
Reject { Emit PASS } 'QUALITY_EVIDENCE_CHANGED'
Save memo 'annual review https://example.org/report 2020-01-01'
Emit PASS
$replay=& "$s/check-relay.ps1" -ProjectPath $p
if ($replay -notmatch 'criterion_reviewed_tasks=1') { throw 'Missing replay' }
Write-Output 'General work: three methods, report checks, recovery and relay replay passed. Local fixtures only.'
