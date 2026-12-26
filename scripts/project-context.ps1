# Budgeted, read-only projection. Never write its output back as evidence or authorization.
. (Join-Path $PSScriptRoot 'project-memory.ps1')

function Read-CurrentFields($Path,$Names) {
    $data=[ordered]@{}
    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        foreach ($line in [IO.File]::ReadAllLines($Path,[Text.Encoding]::UTF8)) {
            if ($line -match '^##\s') { break }
            if ($line -match '^\s*-\s*([^:]+):\s*(.*)$' -and $Names -contains $Matches[1]) {
                $key=$Matches[1].ToLowerInvariant().Replace(' ','_')
                $value=Remove-RoleMapCodeTicks $Matches[2]
                if (Test-ConcreteRoleIdentity $value) { $data[$key]=$value }
            }
        }
    }
    return $data
}

function Get-ProjectContext($Project,$Events,$State,$Role,$Limit,$MemoryId) {
    $memory=Read-ProjectMemory -Project $Project
    $context=[ordered]@{
        status=$(if($memory.Indexed){'LOCAL_REFERENCES_ONLY'}else{'LEGACY_UNINDEXED'})
        role=$Role; authority_granted=$false; current=@(); pending=@(); invalidated=@()
        affected_tasks=@(); omitted_count=0
    }
    # Do not pick a mission or task from conflicting sources, or during bootstrap.
    if ($State.stage -notin @('RESUME_PROJECT','RESUME_RELAY','REVIEW_MISSION','RECONCILE_ACTIVE_PROJECT','REVIEW_PROJECT_EXCEPTION')) {
        return $context
    }
    $dir=Join-Path $Project '.ai-governance'
    $phase=Read-CurrentFields (Join-Path $dir 'CURRENT_PHASE.md') @('Phase ID','Phase Goal','Current Gate','Last Gate Result','Current Mission')
    $mission=Read-CurrentFields (Join-Path $dir 'CURRENT_MISSION.md') @('Mission ID','Goal','Scope','Out of Scope','Completion Standard','Escalation Conditions','Target Gate','User Outcome','Open Assumptions','Stop Condition')
    $snapshot=Read-CurrentFields (Join-Path $dir 'RELAY_STATE.md') @('Current Mission','Current Task','Current Owner','Current Status','Next Expected Action','Review Owner','Log Coverage / Gaps')
    $missionId = if ($State.current_mission) { $State.current_mission } else { $mission.mission_id }
    if (($phase.current_mission -and $missionId -and $phase.current_mission -ne $missionId) -or
        ($mission.mission_id -and $mission.mission_id -ne $missionId) -or
        ($snapshot.current_mission -and $missionId -and $snapshot.current_mission -ne $missionId)) {
        $context.status='MISSION_CONFLICT'
        return $context
    }
    $context.phase=$phase
    $context.mission=$mission
    $context.snapshot_unverified=$snapshot
    $context.required_reads=@('PROJECT-STARTUP-SUMMARY.md','DECISIONS.md','ARCHITECTURE-NO-GO.md','PENDING-HUMAN-APPROVALS.md')
    $impact=Get-MemoryImpact $memory $Events
    $task=[string]$State.current_task
    $dispatch=$impact.Tasks[$task]
    $context.contract_ref=$dispatch.contract_ref
    if ($dispatch.outcome_id) {
        $context.outcome_id=$dispatch.outcome_id
        $context.required_delivery_level=$dispatch.required_delivery_level
    }
    $taskOnly=$Role -in @('BUILD_EXECUTOR','EXTERNAL_ADVISOR')
    $affected=@($impact.Affected.Keys | Where-Object { !$taskOnly -or $_ -eq $task } | Sort-Object @{Expression={$_ -ne $task}}, {$_})
    $context.affected_count=$affected.Count
    $context.affected_tasks=@($affected | Select-Object -First $Limit)
    $context.affected_inputs=@{}
    $context.affected_basis=@{}
    foreach ($id in $context.affected_tasks) {
        $context.affected_basis[$id]=$impact.Affected[$id]
        $context.affected_inputs[$id]=$impact.Causes[$id]
    }
    $context.mission_recheck_required=[bool]($missionId -and $impact.Pending.Values -contains $missionId)
    $context.basis_ids=@(foreach ($id in $dispatch.memory_refs) { $id })
    $context.unindexed_dispatch_count=@($Events | Where-Object { $_.event -eq 'DISPATCH' -and !$_.memory_refs }).Count
    $linked=Get-MemoryAncestors $memory $context.basis_ids
    # Show provenance on demand. Inactive text and unrelated tasks stay out of the projection.
    if ($MemoryId) {
        $item=$memory.ById[$MemoryId]
        $context.trace=@{status='NOT_IN_SCOPE_OR_UNKNOWN'}
        if ($item -and (!$item.mission_id -or $item.mission_id -eq $missionId) -and (!$taskOnly -or $linked.ContainsKey($MemoryId))) {
            $uses=@(foreach ($e in $Events) {
                if ($e.event -ne 'DISPATCH' -or !$e.memory_refs -or ($taskOnly -and $e.task_id -ne $task)) { continue }
                if ((Get-MemoryAncestors $memory $e.memory_refs).ContainsKey($MemoryId)) { $e.task_id }
            })
            $context.trace=[ordered]@{
                status=$(if ($memory.Issues[$MemoryId]) { $memory.Issues[$MemoryId] } else { 'CURRENT' })
                record=($item | Select-Object id,key,kind,mission_id,source_ref,review_ref,approval_ref,recorded_utc,depends_on,supersedes,valid_until)
                linked_tasks=@($uses | Sort-Object -Unique | Select-Object -First $Limit)
                dispatch_count=$uses.Count
            }
        }
    }
    $relevant=@(foreach ($r in $memory.Rows) {
        if ($r.mission_id -and $r.mission_id -ne $missionId) { continue }
        if ($taskOnly -and !$linked.ContainsKey($r.id)) { continue }
        if ($memory.Issues.ContainsKey($r.id)) {
            $why=$memory.Issues[$r.id]
            if ($why -eq 'CANDIDATE') {
                $context.pending+=@{id=$r.id; key=$r.key; kind=$r.kind; source_ref=$r.source_ref}
            } elseif ($why -notlike 'SUPERSEDED:*' -or $linked.ContainsKey($r.id)) {
                $context.invalidated+=@{id=$r.id; key=$r.key; reason=$why}
            }
            continue
        }
        $priority=if ($context.basis_ids -contains $r.id) {0} elseif ($linked.ContainsKey($r.id)) {1} elseif ($r.kind -in @('DECISION','REQUIREMENT')) {2} else {3}
        [pscustomobject]@{priority=$priority;id=$r.id;row=$r}
    })
    foreach ($field in @('pending','invalidated')) {
        $context[$field + '_count']=$context[$field].Count
        $context[$field]=@($context[$field] | Sort-Object @{Expression={!$linked.ContainsKey($_.id)}},{$_.id} | Select-Object -First $Limit)
    }
    $context.omitted_count=[Math]::Max(0,$relevant.Count-$Limit)
    $context.current=@($relevant | Sort-Object priority,id | Select-Object -First $Limit | ForEach-Object {
        $_.row | Select-Object id,key,kind,state,summary,source_ref,review_ref,approval_ref,valid_until,depends_on,supersedes,reason,retry_when
    })
    return $context
}

# Read the current snapshot, not task IDs mentioned in its historical sections.
# Legacy prose is only a candidate for reconciliation, never authenticated state.
function Read-TaskSnapshot([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return }
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    $text=($text -split '(?m)^##\s',2)[0]
    $fields = [regex]::Matches($text, '(?im)^\s*(?:-\s*)?(?:Current Task|TASK_ID)\s*:\s*`?([^`\r\n]+)')
    $ids = @($fields | ForEach-Object { $_.Groups[1].Value.Trim() } | Where-Object { Test-ConcreteRoleIdentity $_ } | Select-Object -Unique)
    $format = 'explicit_field'
    if (-not $fields.Count) {
        $first = @($text -split '\r?\n' | Where-Object { $_.Trim() -and $_ -notmatch '^\s*#' } | Select-Object -First 1)
        $ids = @([regex]::Matches(($first -join ''), '\b(?:TASK-\d+|[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*-T\d+)\b') | ForEach-Object Value | Select-Object -Unique)
        $format = 'legacy_first_line'
    }
    [pscustomobject]@{file=(Split-Path -Leaf $Path);task_ids=@($ids);format=$format;authenticated=$false}
}

# Guidance for a real resume event. Never instruct the caller to resend, poll or assume authority.
function Get-RelayStep($Status,$Progress) {
    switch ($Status) {
        DISPATCH { 'BUILD_EXECUTOR'; '已记录派发，尚无接收回执。等真实消息或巡检事件，不重发。' }
        ACK      { 'BUILD_EXECUTOR'; '已接收，尚无交付。执造者按原任务继续。' }
        WORKING  { 'BUILD_EXECUTOR'; '正在处理。先核对已完成的改动和在途工作，避免重复执行。' }
        HANDOFF  { 'MISSION_PLANNER'; '已交付，待司策令对照原要求检查实际成果和反例。' }
        REVIEW   { 'MISSION_PLANNER'; '已记录评审，尚无最终处置。核对评审原件，不提前宣布完成。' }
        REWORK   { 'BUILD_EXECUTOR'; '已退修。只修复未满足的要求，复测后重新交付。' }
        BLOCKED  { 'MISSION_PLANNER'; '已阻断。核实缺口和依赖，按原授权处理或升级。' }
        ESCALATE { 'CORE_ARCHITECT'; '等待决定。核对已有授权，挂起受影响工作，只推进独立且已获准的事项。' }
        PASS     {
            'MISSION_PLANNER'
            if ($Progress.parked_task_ids.Count) { '本项已记录通过，仍有挂起任务。先核对待批清单，不能直接结项。' }
            else { '本项已记录通过。对照原目标检查剩余工作，不能据此推断用户验收或项目完成。' }
        }
    }
}

# The pending table describes questions. Only replay establishes which tasks remain parked.
function Get-PendingQuestions($Project,$ProjectId,$TaskIds) {
    $path=Join-Path $Project '.ai-governance/PENDING-HUMAN-APPROVALS.md'
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { return }
    if ((Read-CurrentFields $path @('Project ID')).project_id -cne $ProjectId) { return }
    $waiting=$false
    foreach ($line in [IO.File]::ReadLines($path,[Text.Encoding]::UTF8)) {
        if ($line -match '^##\s+') {
            $waiting=$line -match '^##\s+待审批事项\s*/\s*Waiting for Human\s*$'
            continue
        }
        if (!$waiting -or $line.Trim() -notmatch '^\|.*\|$') { continue }
        $cell=@($line.Trim().Split('|') | ForEach-Object { $_.Trim() })
        if ($cell.Count -ne 9 -or $cell[2] -cnotin $TaskIds -or
            $cell[7] -notin 'WAITING','WAIT-HUMAN','PENDING','待审批' -or !$cell[1] -or !$cell[3] -or $cell[3] -eq '-') { continue }
        [pscustomobject]@{
            id=$cell[1];task=$cell[2];question=$cell[3];recommendation=$cell[4];impact=$cell[5]
        }
    }
}

function Get-WorkBrief($State,$Progress,$Project,$ProjectId) {
    $out=[ordered]@{
        stage=$State.stage; next_owner=$State.next_owner; next_action=$State.next_action
        scope='LOCAL_RECORDS_ONLY'; authority_granted=$false; may_start_mission=$false; may_publish=$false
        platform_attestation=$false; user_acceptance='NOT_AUTHENTICATED'
    }
    # Conflict, missing evidence and in-progress startup take precedence over the last logged task.
    if ($State.structure -ne 'VALID' -or $State.stage -notin @('RESUME_RELAY','RECHECK_PROJECT_MEMORY','REVIEW_MISSION','RESUME_PROJECT')) {
        return $out
    }
    $m=$State.memory
    $out.goal=if ($m.mission.user_outcome) { $m.mission.user_outcome } else { $m.mission.goal }
    $out.stop_condition=$m.mission.stop_condition
    $out.affected_tasks=$m.affected_tasks
    $out.affected_count=$m.affected_count
    if (!$Progress) { return $out }
    $out.task=$State.current_task
    $out.status=$State.relay_status
    $out.required_level=$Progress.required_level
    $out.references=[ordered]@{contract=$m.contract_ref;handoff=$Progress.handoff_ref;review=$Progress.review_ref}
    $out.recorded_decision=$Progress.decision
    $out.parked_tasks=$Progress.parked_task_ids
    $out.user_decisions=@()
    $out.reconcile_approvals=@()
    if ($State.stage -eq 'RESUME_RELAY' -and $State.planning.action -ne 'REVIEW_CHANGE' -and
        $m.role -in 'CORE_ARCHITECT','MISSION_PLANNER') {
        $tasks=@($out.parked_tasks)
        if ($out.status -eq 'ESCALATE') { $tasks+=$out.task }
        if ($tasks.Count) {
            $rows=@(Get-PendingQuestions $Project $ProjectId $tasks)
            foreach ($id in $tasks) {
                $row=@($rows | Where-Object task -eq $id)
                if ($row.Count -eq 1) { $out.user_decisions+=$row[0] }
                else { $out.reconcile_approvals+=$id }
            }
        }
    }
    $out.missing_review_links=$Progress.missing_review_links
    $out.legacy_feedback_gaps=$Progress.legacy_feedback_gaps
    if ($Progress.rolling) {
        $out.pending_reviews=$Progress.rolling.pending_review
        $out.unconfirmed_sends=$Progress.rolling.reconcile_send
    }
    return $out
}
