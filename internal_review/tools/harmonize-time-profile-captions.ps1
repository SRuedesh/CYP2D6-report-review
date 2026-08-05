param(
    [string]$RepositoryRoot = (Join-Path $PSScriptRoot '..\..\..\repos')
)

$ErrorActionPreference = 'Stop'

$modelFiles = @(
    'Atomoxetine-Model/Atomoxetine-Model.json'
    'Clomiphene-Model/Clomiphene-Model.json'
    'Desipramine-Model/Desipramine-Model.json'
    'Ketoconazole-Model/Ketoconazole-Model.json'
    'Metoprolol-Model/Metoprolol-Model.json'
    'Paroxetine-Model/Paroxetine-Model.json'
    'Quinidine-Model/Quinidine-Model.json'
    'Risperidone-Model/Risperidone-Model.json'
)

$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

foreach ($relativePath in $modelFiles) {
    $path = Join-Path $RepositoryRoot $relativePath
    $text = [System.IO.File]::ReadAllText($path)
    $snapshot = $text | ConvertFrom-Json
    $replacements = [System.Collections.Generic.List[object]]::new()

    foreach ($simulation in $snapshot.Simulations) {
        foreach ($analysis in $simulation.IndividualAnalyses) {
            $caption = $simulation.Name
            if ($caption -match '^(?<study>.+?) \((?<year>\d{4}[a-z]?)\)(?: - |, )(?<scenario>.+)$') {
                $caption = '{0} {1}: {2}' -f $Matches.study, $Matches.year, $Matches.scenario
            }
            elseif ($caption -match '^(?<study>.+?) (?<year>\d{4}[a-z]?), (?<scenario>.+)$') {
                $caption = '{0} {1}: {2}' -f $Matches.study, $Matches.year, $Matches.scenario
            }
            elseif ($caption -match '^(?<study>.+?) (?<year>\d{4}[a-z]?) (?<scenario>.+)$') {
                $caption = '{0} {1}: {2}' -f $Matches.study, $Matches.year, $Matches.scenario
            }
            elseif ($caption -match '^IKP (?<scenario>.+)$') {
                $caption = 'IKP: ' + $Matches.scenario
            }

            if ($analysis.Name -eq $caption) {
                continue
            }
            if ($analysis.Name -ne 'Time Profile Analysis' -and $analysis.Name -ne $simulation.Name) {
                throw "Unexpected analysis caption '$($analysis.Name)' in $relativePath."
            }
            $replacements.Add([pscustomobject]@{
                Old = $analysis.Name
                New = $caption
            })
        }
    }

    if ($replacements.Count -eq 0) {
        Write-Output "${relativePath}: captions already harmonized."
        continue
    }

    $updated = $text
    foreach ($replacement in $replacements) {
        $oldJson = ConvertTo-Json -InputObject $replacement.Old -Compress
        $newJson = ConvertTo-Json -InputObject $replacement.New -Compress
        $pattern = '(?m)^          "Name": ' + [regex]::Escape($oldJson) + ',$'
        $namePattern = [regex]::new($pattern)
        if (-not $namePattern.IsMatch($updated)) {
            throw "Could not locate analysis caption '$($replacement.Old)' in $relativePath."
        }
        $updated = $namePattern.Replace($updated, '          "Name": ' + $newJson + ',', 1)
    }

    $updated = $updated -replace "`r`n", "`n"
    [System.IO.File]::WriteAllText($path, $updated, $utf8NoBom)
    Write-Output "${relativePath}: $($replacements.Count) captions harmonized."
}
