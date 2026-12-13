[CmdletBinding()]
param(
    [ValidateSet('affine', 'nagell', 'weighted')]
    [string]$Manuscript = 'weighted',
    [string]$Source,
    [string]$OutputDirectory,
    [switch]$UpdatePdf,
    [string]$TexBin
)

$ErrorActionPreference = 'Stop'
$projectRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
if (-not $Source) {
    $Source = switch ($Manuscript) {
        'affine' { 'Draft/the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields.tex' }
        'nagell' { 'Draft/exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two.tex' }
        'weighted' { 'Draft/weighted-unit-equations-and-doubly-twisted-thue-equations.tex' }
    }
}
$sourcePath = [IO.Path]::GetFullPath((Join-Path $projectRoot $Source))
$jobName = [IO.Path]::GetFileNameWithoutExtension($sourcePath)
if (-not $OutputDirectory) {
    $OutputDirectory = switch ($jobName) {
        { $_ -in 'the-conjectures-of-godwin-and-ennola-on-units-in-totally-real-cubic-fields', 'affine-pairs-of-minimizing-units' } { 'build/affine-pairs-of-minimizing-units' }
        { $_ -in 'exceptional-units-in-cubic-fields-and-fields-of-unit-rank-two', 'nagell-exceptional-units' } { 'build/nagell-exceptional-units' }
        { $_ -in 'weighted-unit-equations-and-doubly-twisted-thue-equations', 'weighted_unit_manuscript' } { 'build/weighted-unit' }
        default { "build/manuscript/$jobName" }
    }
}
$outputRoot = [IO.Path]::GetFullPath((Join-Path $projectRoot $OutputDirectory))
$buildRoot = [IO.Path]::GetFullPath((Join-Path $projectRoot 'build'))
if (-not $outputRoot.StartsWith($buildRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'OutputDirectory must be a directory below this project''s build/ directory.'
}
if (-not $sourcePath.StartsWith($projectRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'Source must be inside this project.'
}
if (-not (Test-Path -LiteralPath $sourcePath -PathType Leaf)) { throw "Missing source: $sourcePath" }
$sourceDirectory = Split-Path -Parent $sourcePath
$sourceText = Get-Content -LiteralPath $sourcePath -Raw
$activeSource = [regex]::Replace($sourceText, '(?m)(?<!\\)%.*$', '')
if ($activeSource -match '\\(?:input|include)\s*\{') {
    throw 'Keep all manuscript sections in the main .tex file; external section inputs are not supported.'
}
$bibliographies = [regex]::Matches($activeSource, '\\bibliography\s*\{([^{}]+)\}')
$embedded = [regex]::Matches($activeSource, '\\begin\s*\{thebibliography\}')
if ($bibliographies.Count + $embedded.Count -ne 1) {
    throw 'Use exactly one bibliography, either a BibTeX database or an embedded thebibliography environment.'
}
$bibliographyPath = $null
$inputPaths = @($sourcePath)
if ($bibliographies.Count -eq 1) {
    $bibliographyName = $bibliographies[0].Groups[1].Value.Trim()
    if ($bibliographyName -notmatch '^[A-Za-z0-9_-]+(?:\.bib)?$') {
        throw 'The bibliography must be a single filename beside the manuscript.'
    }
    if (-not $bibliographyName.EndsWith('.bib', [StringComparison]::OrdinalIgnoreCase)) { $bibliographyName += '.bib' }
    $bibliographyPath = Join-Path $sourceDirectory $bibliographyName
    if (-not (Test-Path -LiteralPath $bibliographyPath -PathType Leaf)) { throw "Missing bibliography: $bibliographyPath" }
    $inputPaths += $bibliographyPath
    if ($activeSource -match '\\bibliographystyle\s*\{([A-Za-z0-9_-]+)\}') {
        $localStyle = Join-Path $sourceDirectory ($Matches[1] + '.bst')
        if (Test-Path -LiteralPath $localStyle -PathType Leaf) { $inputPaths += $localStyle }
    }
}

$localToolsPath = Join-Path $projectRoot 'tools.local.json'
if (-not $TexBin -and (Test-Path -LiteralPath $localToolsPath -PathType Leaf)) {
    $localTools = Get-Content -LiteralPath $localToolsPath -Raw | ConvertFrom-Json
    $TexBin = $localTools.texBin
}
if (-not $TexBin) {
    $candidates = @()
    $pathTool = Get-Command pdflatex.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($pathTool) { $candidates += Split-Path -Parent $pathTool.Source }
    if ($env:LOCALAPPDATA) { $candidates += Join-Path $env:LOCALAPPDATA 'Programs/MiKTeX/miktex/bin/x64' }
    if ($env:ProgramFiles) { $candidates += Join-Path $env:ProgramFiles 'MiKTeX/miktex/bin/x64' }
    foreach ($candidate in $candidates) {
        if (-not (Test-Path -LiteralPath (Join-Path $candidate 'pdflatex.exe') -PathType Leaf)) { continue }
        if (-not $bibliographyPath -or (Test-Path -LiteralPath (Join-Path $candidate 'bibtex.exe') -PathType Leaf)) {
            $TexBin = $candidate
            break
        }
    }
}
if (-not $TexBin) { throw 'MiKTeX was not found. Set texBin in tools.local.json or pass -TexBin with the MiKTeX binary directory.' }
if (-not [IO.Path]::IsPathRooted($TexBin)) { $TexBin = Join-Path $projectRoot $TexBin }
$TexBin = [IO.Path]::GetFullPath($TexBin)
$pdfLaTeX = Join-Path $TexBin 'pdflatex.exe'
$bibTeX = Join-Path $TexBin 'bibtex.exe'
if (-not (Test-Path -LiteralPath $pdfLaTeX -PathType Leaf)) { throw "Missing tool: $pdfLaTeX" }
if ($bibliographyPath -and -not (Test-Path -LiteralPath $bibTeX -PathType Leaf)) { throw "Missing tool: $bibTeX" }

$runName = [DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss-fff') + '-' + [Guid]::NewGuid().ToString('N').Substring(0, 6)
$runDirectory = Join-Path $outputRoot $runName
New-Item -ItemType Directory -Path $runDirectory -Force | Out-Null
$sourceName = [IO.Path]::GetFileName($sourcePath)
$inputs = @()
foreach ($path in $inputPaths) {
    $copyPath = Join-Path $runDirectory ([IO.Path]::GetFileName($path))
    Copy-Item -LiteralPath $path -Destination $copyPath
    $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
    if ($hash -ne (Get-FileHash -LiteralPath $copyPath -Algorithm SHA256).Hash) { throw "Input copy mismatch: $path" }
    $inputs += [ordered]@{ source = $path; copy = $copyPath; sha256 = $hash }
}

$record = [ordered]@{
    startedUtc = [DateTime]::UtcNow.ToString('o')
    status = 'running'
    source = $sourcePath
    jobName = $jobName
    bibliography = $bibliographyPath
    directory = $runDirectory
    inputs = $inputs
    tools = [ordered]@{}
    commands = [Collections.Generic.List[object]]::new()
}
$recordPath = Join-Path $runDirectory 'build-record.json'

function Save-Record {
    $record | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $recordPath -Encoding utf8
}

function Invoke-Recorded {
    param([string]$Executable, [string[]]$Arguments, [string]$LogName)
    $logPath = Join-Path $runDirectory $LogName
    & $Executable @Arguments *> $logPath
    $code = $LASTEXITCODE
    $record.commands.Add([ordered]@{ executable = $Executable; arguments = $Arguments; exitCode = $code; log = $logPath })
    Save-Record
    if ($code -ne 0) { throw "Command failed with exit code ${code}: $Executable. See $logPath" }
}

function Get-AuxiliarySignature {
    $hashes = foreach ($extension in @('aux', 'out', 'toc')) {
        $path = Join-Path $runDirectory "$jobName.$extension"
        if (Test-Path -LiteralPath $path) { (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }
    }
    return ($hashes -join ':')
}

Push-Location -LiteralPath $runDirectory
try {
    Invoke-Recorded $pdfLaTeX @('--version') 'pdflatex-version.txt'
    $record.tools.pdfLaTeX = (Get-Content -LiteralPath 'pdflatex-version.txt' -TotalCount 1)
    if ($bibliographyPath) {
        Invoke-Recorded $bibTeX @('--version') 'bibtex-version.txt'
        $record.tools.bibTeX = (Get-Content -LiteralPath 'bibtex-version.txt' -TotalCount 1)
    }
    $texArguments = @('--disable-installer', '--no-shell-escape', '-interaction=nonstopmode', '-halt-on-error', '-file-line-error', '-recorder', $sourceName)
    Invoke-Recorded $pdfLaTeX $texArguments 'compile-1.txt'
    if ($bibliographyPath) { Invoke-Recorded $bibTeX @('--disable-installer', $jobName) 'bibtex.txt' }
    $settled = $false
    for ($pass = 2; $pass -le 6; $pass++) {
        $before = Get-AuxiliarySignature
        Invoke-Recorded $pdfLaTeX $texArguments "compile-$pass.txt"
        $lastLog = Get-Content -LiteralPath "$jobName.log" -Raw
        $unresolved = $lastLog -match 'undefined references|Citation .+ undefined|Reference .+ undefined|Label\(s\) may have changed|Rerun to get|Please rerun'
        if ($pass -ge 3 -and $before -eq (Get-AuxiliarySignature) -and -not $unresolved) {
            $settled = $true
            break
        }
    }
    if (-not $settled) { throw 'References did not stabilize within six pdfLaTeX passes.' }
    if ($bibliographyPath) {
        $bibLog = Get-Content -LiteralPath "$jobName.blg" -Raw
        if ($bibLog -match 'Warning--|error message') { throw 'BibTeX reported warnings or errors; inspect the .blg file.' }
    }
    if ($lastLog -match 'multiply defined|Missing character:') { throw 'The LaTeX log contains duplicate labels or missing characters.' }
    $pdfPath = Join-Path $runDirectory "$jobName.pdf"
    if (-not (Test-Path -LiteralPath $pdfPath -PathType Leaf)) { throw 'The build produced no PDF.' }
    $record.pdf = $pdfPath
    $record.pdfSha256 = (Get-FileHash -LiteralPath $pdfPath -Algorithm SHA256).Hash
    $record.texPasses = $pass
    $record.overfullBoxes = ([regex]::Matches($lastLog, 'Overfull \\[hv]box')).Count
    $record.underfullBoxes = ([regex]::Matches($lastLog, 'Underfull \\[hv]box')).Count
    $record.warnings = @([regex]::Matches($lastLog, '(?m)^.*Warning:.*$') | ForEach-Object { $_.Value })
    if ($UpdatePdf) {
        foreach ($inputFile in $inputs) {
            if ((Get-FileHash -LiteralPath $inputFile.source -Algorithm SHA256).Hash -ne $inputFile.sha256) {
                throw 'An authoring input changed during compilation; the preview was not updated.'
            }
        }
        $previewPath = Join-Path $sourceDirectory "$jobName.pdf"
        Copy-Item -LiteralPath $pdfPath -Destination $previewPath
        if ((Get-FileHash -LiteralPath $previewPath -Algorithm SHA256).Hash -ne $record.pdfSha256) { throw 'Preview copy hash mismatch.' }
        $record.preview = $previewPath
    }
    $record.status = 'pass'
    $record.finishedUtc = [DateTime]::UtcNow.ToString('o')
    Save-Record
    $record | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path $outputRoot 'latest-build.json') -Encoding utf8
    Write-Output "Build passed: $pdfPath"
    Write-Output "TeX passes: $pass; overfull boxes: $($record.overfullBoxes); underfull boxes: $($record.underfullBoxes)"
    Write-Output "Record: $recordPath"
}
catch {
    $record.status = 'failed'
    $record.error = $_.Exception.Message
    $record.finishedUtc = [DateTime]::UtcNow.ToString('o')
    Save-Record
    throw
}
finally {
    Pop-Location
}
