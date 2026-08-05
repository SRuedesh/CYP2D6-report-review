param(
    [string]$RepositoryRoot = (Join-Path $PSScriptRoot '..\..\..\repos')
)

$ErrorActionPreference = 'Stop'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
$relativePaths = @(
    'Paroxetine-Model/Paroxetine-Model.json'
    'Paroxetine-Model/Evaluation/Input/evaluation_plan.json'
)

foreach ($relativePath in $relativePaths) {
    $path = Join-Path $RepositoryRoot $relativePath
    $lines = [System.IO.File]::ReadAllLines($path)
    $changeCount = 0

    for ($index = 0; $index -lt $lines.Count; $index++) {
        if ($lines[$index] -notmatch 'n=12 \(AS=1\.25\)') {
            continue
        }

        $updated = $lines[$index]
        $updated = $updated -replace 'Yasui-Furukori \(2007\)', 'Yasui-Furukori (2006)'
        $updated = $updated -replace 'Yasui-Furukori 2007:', 'Yasui-Furukori 2006:'
        if ($updated -ne $lines[$index]) {
            $lines[$index] = $updated
            $changeCount++
        }
    }

    if ($changeCount -eq 0) {
        if ($lines -match 'Yasui-Furukori.*2006.*n=12 \(AS=1\.25\)') {
            Write-Output "${relativePath}: study identifiers already reconciled."
            continue
        }
        throw "No reconciled n=12 study identifier was found in $relativePath."
    }

    [System.IO.File]::WriteAllText($path, (($lines -join "`n") + "`n"), $utf8NoBom)
    Write-Output "${relativePath}: $changeCount study identifiers corrected."
}
