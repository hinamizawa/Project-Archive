[CmdletBinding()]
param(
    [string]$Magma,
    [string]$OutputDirectory = 'build/weighted-verification'
)

$ErrorActionPreference = 'Stop'
$projectRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$buildRoot = Join-Path $projectRoot 'build'
$outputRoot = [IO.Path]::GetFullPath((Join-Path $projectRoot $OutputDirectory))
if (-not $outputRoot.StartsWith($buildRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'OutputDirectory must be below this project''s build/ directory.'
}

$localToolsPath = Join-Path $projectRoot 'tools.local.json'
if (-not $Magma -and (Test-Path -LiteralPath $localToolsPath -PathType Leaf)) {
    $localTools = Get-Content -LiteralPath $localToolsPath -Raw | ConvertFrom-Json
    $Magma = $localTools.magma
}
if (-not $Magma) {
    $command = Get-Command magma.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($command) { $Magma = $command.Source }
}
if (-not $Magma -or -not (Test-Path -LiteralPath $Magma -PathType Leaf)) {
    throw 'Magma is required. Set -Magma to its executable path, configure tools.local.json, or add magma.exe to PATH.'
}
$Magma = (Resolve-Path -LiteralPath $Magma).Path

$checks = @(
    @{ file = 'verify-weighted-identities.m'; marker = 'FRESH_IDENTITIES_ALL_ASSERTIONS_PASS' },
    @{ file = 'verify-weighted-structural.m'; marker = 'WEIGHTED_STRUCTURAL_ALL_ASSERTIONS_PASS' }
)
$runName = (Get-Date -Format 'yyyyMMdd-HHmmss-fff') + '-' + [Guid]::NewGuid().ToString('N').Substring(0, 6)
$runRoot = Join-Path $outputRoot $runName
$inputRoot = Join-Path $runRoot 'inputs'
New-Item -ItemType Directory -Path $inputRoot -Force | Out-Null
$draftSource = 'Draft/weighted-unit-equations-and-doubly-twisted-thue-equations.tex'
$files = @($draftSource, 'Draft/references.bib', 'scripts/verify-weighted.ps1', 'scripts/weighted-verification.md')
$files += @($checks | ForEach-Object { 'scripts/' + $_.file })
$inputs = @()
foreach ($relativePath in $files) {
    $source = Join-Path $projectRoot $relativePath
    $copy = Join-Path $inputRoot $relativePath
    New-Item -ItemType Directory -Path (Split-Path -Parent $copy) -Force | Out-Null
    Copy-Item -LiteralPath $source -Destination $copy
    $hash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
    if ($hash -ne (Get-FileHash -LiteralPath $copy -Algorithm SHA256).Hash) {
        throw "Snapshot hash mismatch: $relativePath"
    }
    $inputs += [ordered]@{ path = $relativePath; sha256 = $hash }
}
$record = [ordered]@{
    startedUtc = [DateTime]::UtcNow.ToString('o')
    status = 'running'
    magma = $Magma
    magmaExecutableSha256 = (Get-FileHash -LiteralPath $Magma -Algorithm SHA256).Hash
    powershellVersion = $PSVersionTable.PSVersion.ToString()
    seed = 1
    inputs = $inputs
    steps = @()
    tableChecks = @()
}
$recordPath = Join-Path $runRoot 'verification-record.json'

function Save-Record {
    $record | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $recordPath -Encoding utf8
}

function Read-IntegerRows([string]$Text, [string]$Pattern) {
    foreach ($match in [regex]::Matches($Text, $Pattern)) {
        (($match.Groups[1].Value -split '[,\s]+' | Where-Object { $_ -ne '' }) -join ',')
    }
}

Save-Record
try {
    foreach ($check in $checks) {
        $script = Join-Path $inputRoot ('scripts/' + $check.file)
        $log = Join-Path $runRoot ([IO.Path]::GetFileNameWithoutExtension($check.file) + '.log')
        $arguments = @('-n', '-S', '1', '-b', $script)
        $timer = [Diagnostics.Stopwatch]::StartNew()
        & $Magma @arguments *> $log
        $exitCode = $LASTEXITCODE
        $timer.Stop()
        $logText = Get-Content -LiteralPath $log -Raw
        $passed = $exitCode -eq 0 -and $logText.Contains($check.marker) -and $logText -notmatch '(?i)(Runtime error|User error|Assertion failed|Internal error)'
        $record.steps += [ordered]@{
            script = $check.file
            arguments = $arguments
            seconds = $timer.Elapsed.TotalSeconds
            exitCode = $exitCode
            passed = $passed
            expectedMarker = $check.marker
            log = [IO.Path]::GetFileName($log)
            logSha256 = (Get-FileHash -LiteralPath $log -Algorithm SHA256).Hash
        }
        Save-Record
        if (-not $passed) { throw "Verification failed: $($check.file). Inspect $log" }
        Write-Host "PASS $($check.file) ($([Math]::Round($timer.Elapsed.TotalSeconds, 2)) seconds)"
    }

    # Compare all seven consecutive rows and their witnesses with the current text.
    $sourceText = Get-Content -LiteralPath (Join-Path $inputRoot $draftSource) -Raw
    $structuralLog = Get-Content -LiteralPath (Join-Path $runRoot 'verify-weighted-structural.log') -Raw
    $tables = [regex]::Matches($sourceText, '(?s)\\begin\{table\}.*?\\end\{table\}')
    $label = '\label{tab:consecutive}'
    $table = @($tables | Where-Object { $_.Value.Contains($label) })
    if ($table.Count -ne 1 -or [regex]::Matches($sourceText, [regex]::Escape($label)).Count -ne 1) {
        throw 'Expected one table labelled tab:consecutive.'
    }
    $grids = [regex]::Matches($table[0].Value, '(?s)\\begin\{tabular\}(.*?)\\end\{tabular\}')
    if ($grids.Count -ne 1) { throw 'Expected one grid for the seven consecutive classes.' }
    $rows = @(($grids[0].Groups[1].Value -replace '[ \t$]', '') -split '\r?\n' | Where-Object { $_ -match '^-?\d' })
    if ($rows.Count -ne 7) { throw "Expected seven consecutive classes, found $($rows.Count)." }
    $expected = @{ CONSECUTIVE_ROW = @(); CONSECUTIVE_WITNESS = @() }
    foreach ($row in $rows) {
        $match = [regex]::Match($row, '^(?<data>-?\d+(?:&-?\d+){6})&\((?<witness>-?\d+,-?\d+,-?\d+)\)\\\\$')
        if (-not $match.Success) { throw "Malformed consecutive row: $row" }
        $data = $match.Groups['data'].Value -split '&'
        $expected.CONSECUTIVE_ROW += $data -join ','
        $expected.CONSECUTIVE_WITNESS += ($data[0,1,2,5] -join ',') + ',' + $match.Groups['witness'].Value
    }
    foreach ($marker in 'CONSECUTIVE_ROW', 'CONSECUTIVE_WITNESS') {
        $actual = @(Read-IntegerRows $structuralLog ($marker + '\s*\[([\d,\s-]+)\]') | Sort-Object)
        if ($actual.Count -ne 7 -or (Compare-Object ($expected[$marker] | Sort-Object) $actual)) {
            throw "Reconstructed rows differ from the manuscript for $marker."
        }
        $record.tableChecks += "All 7 $marker rows match the consecutive table."
    }

    foreach ($input in $inputs) {
        if ((Get-FileHash -LiteralPath (Join-Path $projectRoot $input.path) -Algorithm SHA256).Hash -ne $input.sha256) {
            throw "Input changed during verification: $($input.path)"
        }
    }
    $record.status = 'passed'
    Write-Host 'PASS consecutive classes, witnesses and input preservation'
}
catch {
    $record.status = 'failed'
    $record.error = $_.Exception.Message
    throw
}
finally {
    $record.finishedUtc = [DateTime]::UtcNow.ToString('o')
    Save-Record
    Write-Host "Record: $recordPath"
}
