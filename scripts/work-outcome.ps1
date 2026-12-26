# A single actual deliverable. This projection does not create a project, accept work or issue permissions.
function Get-WorkOutcome($Project,$ContractRef,$PreviousRef,[switch]$Brief) {
    $hashes=@{}
    $raw=Read-QualityFile $Project $null $hashes contract $ContractRef
    $contract=$raw | ConvertFrom-Json
    if ($raw -notmatch '^\s*\{' -or $contract.criteria -isnot [array] -or !$contract.criteria.Count) {
        throw 'WORK_OUTCOME_REQUIRED'
    }
    foreach ($field in 'goal','stop_condition','delivery_ref') {
        if ($contract.$field -isnot [string] -or !$contract.$field.Trim()) { throw "WORK_FIELD_REQUIRED: $field" }
    }
    $sha=[Security.Cryptography.SHA256]::Create()
    try { $scope=[Convert]::ToBase64String($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($Project.TrimEnd('/','\')))) }
    finally { $sha.Dispose() }
    $prior=$null
    if ($PreviousRef) {
        $prior=Read-QualityFile $Project $null @{} previous $PreviousRef | ConvertFrom-Json
        if ($prior.schema -cne 'aidg-outcome/1' -or $prior.sha256 -isnot [pscustomobject]) { throw 'WORK_RECEIPT_INVALID' }
        if ($prior.workspace -cne $scope) { throw 'WORK_RECEIPT_SCOPE' }
    }
    $delivery=$null
    try {
        $delivery=Read-QualityFile $Project $null $hashes delivery $contract.delivery_ref
        $target=Resolve-ProjectEvidence $Project $contract.delivery_ref delivery
        if ($target -eq (Resolve-ProjectEvidence $Project $ContractRef contract)) { throw 'WORK_SELF_SOURCE' }
    } catch {
        if ($_.Exception.Message -notmatch '^(RELAY_EVIDENCE_(NOT_FOUND|EMPTY)|QUALITY_EMPTY):') { throw }
    }
    $seen=@{}
    $items=@(foreach ($rule in $contract.criteria) {
        $id=$rule.id
        if ($id -isnot [string] -or $id -notmatch '^[a-z0-9][a-z0-9_-]{0,47}$' -or $seen.ContainsKey($id) -or
            $rule.expected -isnot [string] -or !$rule.expected.Trim() -or $rule.method -isnot [string] -or
            $rule.method -notin (@('EXACT_TEXT','REVIEW','USER')+$workMethods) -or $rule.PSObject.Properties['evidence_ref']) {
            throw 'WORK_RULE_INVALID'
        }
        $seen[$id]=$true
        $status='MATCH'; $why=$null
        try {
            if ($rule.method -in $workMethods) {
                # Strong defaults here only. Never reinterpret old relay contracts.
                if ($rule.method -eq 'COPY_RULES' -and !$rule.PSObject.Properties['required_match']) { $rule | Add-Member required_match WHOLE }
                if ($rule.method -eq 'SOURCE_EXCERPT' -and !$rule.PSObject.Properties['citation_scope']) { $rule | Add-Member citation_scope LINE }
                if ($delivery -and (Resolve-ProjectEvidence $Project $rule.source_ref source) -eq $target) { throw "WORK_SELF_SOURCE: $id" }
                Read-WorkBasis $Project $rule $null $hashes
            } elseif ($rule.source_ref -or $rule.section) { throw "WORK_RULE_INVALID: $id" }
            if (!$delivery) { $status='NEEDS_EVIDENCE'; $why='DELIVERY_MISSING' }
            elseif ($rule.method -eq 'USER') { $status='NEEDS_USER' }
            elseif ($rule.method -eq 'REVIEW') { $status='NEEDS_REVIEW' }
            elseif ($rule.method -eq 'EXACT_TEXT') {
                if (!$delivery.Equals($rule.expected)) { $status='REWORK'; $why='QUALITY_EXPECTED_MISMATCH' }
            } else { Test-WorkOutput $rule $delivery }
        } catch {
            $why=($_.Exception.Message -split ':')[0]
            switch -Regex ($why) {
                '^(RELAY_EVIDENCE_(NOT_FOUND|EMPTY)|QUALITY_EMPTY)$' { $status='NEEDS_EVIDENCE' }
                '^WORK_(ATTRIBUTE_UNSUPPORTED|SOURCE_MISMATCH|CALCULATION_MISMATCH|SOURCE_DATE_OR_URL)$' { $status='CHECK_INPUT' }
                '^WORK_(ATTRIBUTE_MISSING|PROHIBITED_CLAIM|CITATION_MISSING|CITATION_UNPAIRED|OUTPUT_OR_UNIT_MISMATCH|TABLE_HEADER|TABLE_ROW|SECTION_MISSING|SECTION_DUPLICATE)$' { $status='REWORK' }
                default { throw }
            }
        }
        [pscustomobject]@{id=$id;method=$rule.method;status=$status;reason=$why}
    })
    $changed=@()
    if ($PreviousRef) {
        $keys=@($hashes.Keys)+@($prior.sha256.PSObject.Properties.Name)
        $changed=@($keys | Sort-Object -Unique | Where-Object { $hashes[$_] -cne $prior.sha256.$_ })
    }
    $stage='LOCAL_MATCH'
    foreach ($candidate in 'NEEDS_EVIDENCE','CHECK_INPUT','REWORK','RECHECK','NEEDS_REVIEW','NEEDS_USER') {
        if ($candidate -in $items.status -or ($candidate -eq 'RECHECK' -and $changed.Count)) { $stage=$candidate; break }
    }
    if ($Brief) {
        # Local advice only. The caller must still check the requested scope before taking action.
        $actions=@{
            NEEDS_EVIDENCE='LOCATE_EVIDENCE'; CHECK_INPUT='VERIFY_INPUTS'
            REWORK='CORRECT_DELIVERY'; RECHECK='RECHECK_CHANGES'
            NEEDS_REVIEW='REQUEST_INDEPENDENT_REVIEW'; NEEDS_USER='ASK_USER'
            LOCAL_MATCH='REPORT_LOCAL_RESULT'
        }
        $questions=@(); $later=@()
        foreach ($rule in $contract.criteria) {
            if ($rule.method -ne 'USER') { continue }
            if ($stage -eq 'NEEDS_USER') {
                $questions+=[ordered]@{id=$rule.id;question=$rule.expected}
            } else { $later+=$rule.id }
        }
        return [ordered]@{
            scope='LOCAL_CHECKS_ONLY';goal=$contract.goal;stop_condition=$contract.stop_condition
            delivery_ref=$contract.delivery_ref;stage=$stage;next_action=$actions[$stage]
            matched=@($items | Where-Object status -eq 'MATCH' | ForEach-Object id)
            inputs=@($items | Where-Object status -in @('CHECK_INPUT','NEEDS_EVIDENCE') | ForEach-Object id)
            corrections=@($items | Where-Object status -eq 'REWORK' | ForEach-Object id)
            review=@($items | Where-Object status -eq 'NEEDS_REVIEW' | ForEach-Object id)
            changed=$changed;user_decisions=$questions;deferred_decisions=$later
            independent_review=$false;user_accepted=$false;authority_granted=$false;may_publish=$false
        }
    }
    [ordered]@{
        schema='aidg-outcome/1';stage=$stage;workspace=$scope;items=$items;changed=$changed;sha256=$hashes
        independent_review=$false;user_accepted=$false;authority_granted=$false;may_publish=$false
    }
}
