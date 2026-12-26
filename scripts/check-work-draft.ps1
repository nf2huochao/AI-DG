[CmdletBinding()]
param([Parameter(Mandatory=$true,Position=0)][string]$ProjectPath,
    [Parameter(Mandatory=$true,ParameterSetName='Rules',Position=1)][string]$RulesRef,
    [Parameter(Mandatory=$true,ParameterSetName='Outcome')][string]$OutcomeRef,
    [Parameter(Position=2)][string]$PreviousReceiptRef,
    [Parameter(ParameterSetName='Outcome')][switch]$Brief)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'project-evidence.ps1')
. (Join-Path $PSScriptRoot 'review-evidence.ps1')
$project=(Resolve-Path -LiteralPath $ProjectPath).Path
if ($PSCmdlet.ParameterSetName -eq 'Outcome') {
    . (Join-Path $PSScriptRoot 'work-outcome.ps1')
    Get-WorkOutcome $project $OutcomeRef $PreviousReceiptRef -Brief:$Brief | ConvertTo-Json -Depth 6
    return
}
$hashes=@{}
$raw=Read-QualityFile $project $null $hashes rules $RulesRef
if ($raw -notmatch '^\s*\[') { throw 'WORK_LIST_REQUIRED' }
$ids=@{}
foreach ($rule in ($raw | ConvertFrom-Json)) {
    if ($rule.id -isnot [string] -or $rule.id -notmatch '^[a-z0-9][a-z0-9_-]{0,47}$' -or $ids.ContainsKey($rule.id) -or
        $rule.method -isnot [string] -or $rule.method -notin $workMethods -or
        $rule.expected -isnot [string] -or !$rule.expected.Trim()) { throw 'WORK_RULE_INVALID' }
    $ids[$rule.id]=$true
    Read-WorkBasis $project $rule $null $hashes
    $output=Read-QualityFile $project $null $hashes "item_$($rule.id)" $rule.evidence_ref
    Test-WorkOutput $rule $output
}
if (!$ids.Count) { throw 'WORK_LIST_REQUIRED' }
if ($PSBoundParameters.ContainsKey('PreviousReceiptRef')) {
    $previous=(Read-QualityFile $project $null @{} previous $PreviousReceiptRef) | ConvertFrom-Json
    if ($previous.stage -ne 'DRAFT_CHECKED' -or $previous.sha256 -isnot [pscustomobject]) { throw 'WORK_RECEIPT_INVALID' }
    if ($previous.sha256.rules -ne $hashes.rules) { throw 'WORK_DRAFT_CHANGED: rules' }
    foreach ($key in $hashes.Keys) {
        if ($previous.sha256.$key -ne $hashes[$key]) { throw "WORK_DRAFT_CHANGED: $key" }
    }
}
[ordered]@{stage='DRAFT_CHECKED';checked=$ids.Count;independent_review=$false;user_accepted=$false;may_publish=$false;sha256=$hashes} | ConvertTo-Json
