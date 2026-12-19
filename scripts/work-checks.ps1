# Deterministic checks only. No fetching, execution of expressions or external actions.
function Read-WorkBasis($Project,$Rule,$Event,$Receipt) {
    if ($Rule.PSObject.Properties['section']) {
        if ($Rule.section -isnot [string] -or $Rule.section -notmatch '^#{1,6} [^\r\n]+$' -or
            ($Rule.method -eq 'SCALE_INTEGER' -and ($Rule.factor_header -isnot [string] -or !$Rule.factor_header.Trim()))) {
            throw "WORK_SECTION_RULE: $($Rule.id)"
        }
    }
    $src=Read-QualityFile $Project $Event $Receipt "source_$($Rule.id)" $Rule.source_ref
    if ($Rule.method -eq 'SOURCE_EXCERPT') {
        $day=[datetime]::MinValue
        if ($Rule.source_url -notmatch '^https://\S+$' -or
            ![datetime]::TryParseExact([string]$Rule.as_of,'yyyy-MM-dd',[cultureinfo]::InvariantCulture,[Globalization.DateTimeStyles]::None,[ref]$day) -or
            $day -gt [datetime]::Today) { throw 'WORK_SOURCE_DATE_OR_URL' }
        if (!$src.Contains($Rule.expected)) { throw 'WORK_SOURCE_MISMATCH' }
    } elseif ($Rule.method -eq 'COPY_RULES') {
        foreach ($field in 'required','forbidden') {
            if ($Rule.$field -isnot [array] -or !$Rule.$field.Count) { throw 'WORK_COPY_RULES_REQUIRED' }
            foreach ($phrase in $Rule.$field) {
                if ($phrase -isnot [string] -or !$phrase.Trim()) { throw 'WORK_COPY_RULES_REQUIRED' }
                if ($field -eq 'required' -and !$src.Contains($phrase)) { throw 'WORK_ATTRIBUTE_UNSUPPORTED' }
            }
        }
    } else {
        $data=$src | ConvertFrom-Json
        if ($data -isnot [pscustomobject] -or $Rule.field -isnot [string] -or !$Rule.field.Trim() -or
            $Rule.unit -isnot [string] -or !$Rule.unit.Trim() -or $Rule.assumption -isnot [string] -or !$Rule.assumption.Trim()) { throw 'WORK_INPUT_INVALID' }
        $value=$data.($Rule.field)
        foreach ($n in $value,$Rule.factor) {
            if (($n -isnot [int] -and $n -isnot [long]) -or $n -lt 0) { throw 'WORK_UNSIGNED_INTEGER_REQUIRED' }
        }
        $total=([decimal]$value * [decimal]$Rule.factor).ToString([cultureinfo]::InvariantCulture)
        if (!$Rule.expected.Equals("$total $($Rule.unit)")) { throw 'WORK_CALCULATION_MISMATCH' }
    }
}

# Plain Markdown reports only. Match a unique heading and stop at its next peer or parent.
function Get-WorkSection($Rule,[string]$Text) {
    $lines=$Text -split '\r?\n'
    $level=$Rule.section.IndexOf(' ')
    $start=-1
    $end=$lines.Count
    for ($i=0; $i -lt $lines.Count; $i++) {
        if ($lines[$i].TrimEnd().Equals($Rule.section)) {
            if ($start -ge 0) { throw "WORK_SECTION_DUPLICATE: $($Rule.id)" }
            $start=$i+1
        } elseif ($start -ge 0 -and $end -eq $lines.Count -and $lines[$i] -match "^#{1,$level} ") {
            $end=$i
        }
    }
    if ($start -lt 0 -or $start -ge $end) { throw "WORK_SECTION_MISSING: $($Rule.id)" }
    return $lines[$start..($end-1)] -join [Environment]::NewLine
}

function Test-WorkTable($Rule,[string]$Text) {
    # One pipe table. Columns 1 and 2 are the multiplier and total, respectively.
    $tables=[regex]::Matches($Text,'(?m)(?:^[ \t]*\|[^\n]*(?:\n|$))+')
    if ($tables.Count -ne 1) { throw "WORK_TABLE_HEADER: $($Rule.id)" }
    $rows=$tables[0].Value.TrimEnd() -split '\r?\n'
    if ($rows.Count -lt 3 -or $rows[1] -notmatch '^\s*\|(\s*:?-+:?\s*\|){2,}\s*$') { throw "WORK_TABLE_HEADER: $($Rule.id)" }
    $header=$rows[0].Trim().Split('|')
    $unit=[regex]::Escape($Rule.unit)
    if ($header.Count -lt 4 -or !$rows[0].Trim().EndsWith('|') -or $rows[1].Split('|').Count -ne $header.Count -or !$header[1].Trim().Equals($Rule.factor_header) -or
        $header[2].Trim() -cnotmatch "^(?:$unit|.*\($unit\)|.*\uFF08$unit\uFF09)$") { throw "WORK_TABLE_HEADER: $($Rule.id)" }
    $culture=[cultureinfo]::InvariantCulture
    $factor=$Rule.factor.ToString($culture)
    $groupedFactor=$Rule.factor.ToString('N0',$culture)
    $count=0
    foreach ($line in $rows[2..($rows.Count-1)]) {
        $cells=$line.Trim().Split('|')
        if ($cells.Count -ne $header.Count -or !$line.Trim().EndsWith('|')) { throw "WORK_TABLE_ROW: $($Rule.id)" }
        if ($cells[1].Trim() -in @($factor,$groupedFactor)) {
            $count++
            $observed=$cells[2].Trim()
        }
    }
    if ($count -ne 1) { throw "WORK_TABLE_ROW: $($Rule.id)" }
    $total=$Rule.expected.Split(' ')[0]
    if ($observed -notin @($total,([decimal]$total).ToString('N0',$culture))) { throw "WORK_OUTPUT_OR_UNIT_MISMATCH: $($Rule.id)" }
}

function Test-WorkOutput($Rule,[string]$Text) {
    if ($Rule.section) {
        $Text=Get-WorkSection $Rule $Text
        if ($Rule.method -eq 'SCALE_INTEGER') { Test-WorkTable $Rule $Text; return }
    }
    if ($Rule.method -eq 'COPY_RULES') {
        foreach ($phrase in $Rule.required) {
            if (!$Text.Contains($phrase)) { throw "WORK_ATTRIBUTE_MISSING: $($Rule.id)" }
        }
        foreach ($phrase in $Rule.forbidden) {
            if ($Text.IndexOf($phrase,[StringComparison]::OrdinalIgnoreCase) -ge 0) { throw "WORK_PROHIBITED_CLAIM: $($Rule.id)" }
        }
    } elseif ($Rule.method -eq 'SOURCE_EXCERPT') {
        if (!$Text.Contains($Rule.source_url) -or !$Text.Contains($Rule.as_of) -or !$Text.Contains($Rule.expected)) { throw "WORK_CITATION_MISSING: $($Rule.id)" }
    } elseif (!$Text.Equals($Rule.expected)) { throw "WORK_OUTPUT_OR_UNIT_MISMATCH: $($Rule.id)" }
}
