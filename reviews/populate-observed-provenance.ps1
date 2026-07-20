[CmdletBinding()]
param(
  [string]$RepositoryRoot = (Join-Path $PSScriptRoot '..\..\repos'),
  [switch]$Apply
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$reviewRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$literatureRoot = Join-Path $reviewRoot 'literature'
$sourceTextRoot = Join-Path $reviewRoot 'review-source-text'
$repositoryRoot = Resolve-Path $RepositoryRoot

$tableConfigurations = @(
  [pscustomobject]@{ Repository = 'Atomoxetine-Model'; LiteratureFile = 'pharmaceutics-1836000-supplementary.pdf'; TextFile = 'pharmaceutics-1836000-supplementary.txt'; StartLine = 1000; EndLine = 1025; SourceLocation = 'Table S3.1.2 (PDF p. 17)'; Format = 'Pharmaceutics' },
  [pscustomobject]@{ Repository = 'Paroxetine-Model'; LiteratureFile = 'pharmaceutics-1836000-supplementary.pdf'; TextFile = 'pharmaceutics-1836000-supplementary.txt'; StartLine = 170; EndLine = 215; SourceLocation = 'Table S2.1.2 (PDF p. 6)'; Format = 'Pharmaceutics' },
  [pscustomobject]@{ Repository = 'Risperidone-Model'; LiteratureFile = 'pharmaceutics-1836000-supplementary.pdf'; TextFile = 'pharmaceutics-1836000-supplementary.txt'; StartLine = 1505; EndLine = 1525; SourceLocation = 'Table S4.1.2 (PDF p. 27)'; Format = 'Pharmaceutics' },
  [pscustomobject]@{ Repository = 'Metoprolol-Model'; LiteratureFile = 'pharmaceutics-12-01200-s001.pdf'; TextFile = 'pharmaceutics-12-01200-s001.txt'; StartLine = 330; EndLine = 395; SourceLocation = 'Table S2.2.1 (PDF pp. 11-12)'; Format = 'Pharmaceutics' },
  [pscustomobject]@{ Repository = 'Desipramine-Model'; LiteratureFile = 'cpt3604-sup-0001-supinfo.pdf'; TextFile = 'cpt3604-sup-0001-supinfo.txt'; StartLine = 160; EndLine = 195; SourceLocation = 'Table S1 (PDF p. 5)'; Format = 'Desipramine' },
  [pscustomobject]@{ Repository = 'Ketoconazole-Model'; LiteratureFile = 'pharmaceutics-2148764-supplementary.pdf'; TextFile = 'pharmaceutics-2148764-supplementary.txt'; StartLine = 155; EndLine = 205; SourceLocation = 'Table S1.2 (PDF pp. 6-7)'; Format = 'Ketoconazole' },
  [pscustomobject]@{ Repository = 'Quinidine-Model'; LiteratureFile = 'psp412981-sup-0001-supinfo01.pdf'; TextFile = 'psp412981-sup-0001-supinfo01.txt'; StartLine = 227; EndLine = 275; SourceLocation = 'Table S4 (PDF pp. 7-8)'; Format = 'Quinidine' },
  [pscustomobject]@{ Repository = 'Clomiphene-Model'; LiteratureFile = 'pharmaceutics-2020207-supplementary.pdf'; TextFile = 'pharmaceutics-2020207-supplementary.txt'; StartLine = 104; EndLine = 125; SourceLocation = 'Table S2 (PDF p. 4)'; Format = 'Clomiphene' }
)

$aliases = @{
  'fremstadt' = 'fremstad'
  'mannistoe' = 'mannistö'
  'murdter' = 'mürdter'
  'ratiopharm' = 'ratioph'
}

function Normalize-Text {
  param([string]$Value)

  if ([string]::IsNullOrWhiteSpace($Value)) {
    return ''
  }

  $normalized = $Value.Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}', ''
  return ($normalized.ToLowerInvariant() -replace '[^a-z0-9]+', ' ').Trim()
}

function Get-StudySignature {
  param([string]$StudyLabel)

  $match = [regex]::Match($StudyLabel, '^(?<author>[^,(]+?)\s*\(?\s*(?<year>\d{4})')
  if (-not $match.Success) {
    return $null
  }

  $author = (Normalize-Text ($match.Groups['author'].Value)) -replace '\s+.*$', ''
  if ($aliases.ContainsKey($author)) {
    $author = Normalize-Text ($aliases[$author])
  }

  return [pscustomobject]@{
    Author = $author
    Year = $match.Groups['year'].Value
  }
}

function Get-ObservedDose {
  param([string]$ObservedDataId)

  if ($ObservedDataId -match '\d+(?:[_/]\d+)+\s*mg') {
    return $null
  }

  $match = [regex]::Match($ObservedDataId, '(?<dose>\d+(?:\.\d+)?)\s*mg(?:\s*/\s*kg)?', 'IgnoreCase')
  if ($match.Success) {
    return [double]::Parse($match.Groups['dose'].Value, [Globalization.CultureInfo]::InvariantCulture)
  }
  return $null
}

function Get-ObservedN {
  param([string]$ObservedDataId)

  $match = [regex]::Match($ObservedDataId, '\bn\s*=\s*(?<n>\d+)', 'IgnoreCase')
  if ($match.Success) {
    return [int]$match.Groups['n'].Value
  }
  return $null
}

function Get-ObservedCypGroup {
  param([string]$ObservedDataId, [string]$ExistingGroup)

  $match = [regex]::Match($ObservedDataId, '\bAS\s*=\s*(?<score>\d+(?:\.\d+)?)', 'IgnoreCase')
  if ($match.Success) {
    return "AS=$($match.Groups['score'].Value)"
  }
  $match = [regex]::Match($ObservedDataId, '\b(?<group>PM|NM|EM|IM|UM)\b', 'IgnoreCase')
  if ($match.Success) {
    return $match.Groups['group'].Value.ToUpperInvariant()
  }
  return $ExistingGroup
}

function Get-Analyte {
  param([string]$Repository, [string]$ObservedDataId)

  $value = $ObservedDataId.ToLowerInvariant()
  $patterns = @(
    @{ Pattern = '9-hydroxyrisperidone'; Value = '9-hydroxyrisperidone' },
    @{ Pattern = '3-hydroxyquinidine'; Value = '3-hydroxyquinidine' },
    @{ Pattern = 'alpha-hydroxymetoprolol'; Value = 'alpha-hydroxymetoprolol' },
    @{ Pattern = '\(r\)-metoprolol'; Value = '(R)-metoprolol' },
    @{ Pattern = '\(s\)-metoprolol'; Value = '(S)-metoprolol' },
    @{ Pattern = '\(e\)-clomiphene'; Value = '(E)-clomiphene' },
    @{ Pattern = '\(z\)-clomiphene'; Value = '(Z)-clomiphene' },
    @{ Pattern = '2-hydroxydesipramine'; Value = '2-hydroxydesipramine' },
    @{ Pattern = 'quinidine unbound'; Value = 'quinidine unbound' }
  )
  foreach ($pattern in $patterns) {
    if ($value -match $pattern.Pattern) {
      return $pattern.Value
    }
  }

  $parents = @{
    'Atomoxetine-Model' = 'atomoxetine'
    'Clomiphene-Model' = 'clomiphene'
    'Desipramine-Model' = 'desipramine'
    'Ketoconazole-Model' = 'ketoconazole'
    'Metoprolol-Model' = 'metoprolol'
    'Paroxetine-Model' = 'paroxetine'
    'Quinidine-Model' = 'quinidine'
    'Risperidone-Model' = 'risperidone'
  }
  return $parents[$Repository]
}

function Get-FedState {
  param([string]$ObservedDataId)

  if ($ObservedDataId -match '\bfasted\b') {
    return 'Fasted'
  }
  if ($ObservedDataId -match '\bfed\b') {
    return 'Fed'
  }
  return 'Not reported in source clinical table'
}

function Get-ObservedFrequency {
  param([string]$ObservedDataId)

  if ($ObservedDataId -match '(?<![A-Za-z])(?:b\.i\.d\.|bid)(?![A-Za-z])') {
    return 'Twice daily'
  }
  if ($ObservedDataId -match '(?<![A-Za-z])(?:t\.i\.d\.|tid)(?![A-Za-z])') {
    return 'Three times daily'
  }
  if ($ObservedDataId -match '(?<![A-Za-z])(?:q\.i\.d\.|qid)(?![A-Za-z])') {
    return 'Four times daily'
  }
  if ($ObservedDataId -match '(?<![A-Za-z])(?:q\.d\.|qd)(?![A-Za-z])') {
    return 'Once daily'
  }
  return ''
}

function Convert-Formulation {
  param([string]$Value)

  switch ($Value.Trim().ToLowerInvariant()) {
    'tab' { return 'Tablet' }
    'tablet' { return 'Tablet' }
    'cap' { return 'Capsule' }
    'caps' { return 'Capsule' }
    'capsule' { return 'Capsule' }
    'sol' { return 'Solution' }
    'solution' { return 'Solution' }
    'cr' { return 'Controlled-release tablet' }
    default { return 'Not reported in source clinical table' }
  }
}

function Convert-Regimen {
  param([string]$Value)

  switch ($Value.Trim().ToLowerInvariant()) {
    'sd' { return 'Single dose' }
    's.d.' { return 'Single dose' }
    'qd' { return 'Once daily' }
    'q.d.' { return 'Once daily' }
    'daily' { return 'Once daily' }
    'md' { return 'Multiple dose' }
    'm.d.' { return 'Multiple dose' }
    'bid' { return 'Twice daily' }
    'b.i.d.' { return 'Twice daily' }
    'tid' { return 'Three times daily' }
    't.i.d.' { return 'Three times daily' }
    'qid' { return 'Four times daily' }
    'q.i.d.' { return 'Four times daily' }
    default { return 'Not reported in source clinical table' }
  }
}

function Get-TableMetadata {
  param(
    [string]$Format,
    [string]$Entry,
    [string]$ExistingRoute,
    [string]$ExistingCyp
  )

  $metadata = [ordered]@{
    Route = $ExistingRoute
    Formulation = 'Not reported in source clinical table'
    DoseRegimen = 'Not reported in source clinical table'
    Population = 'Not reported in source clinical table'
    Sex = 'Not reported in source clinical table'
    CYP2D6Group = $ExistingCyp
  }

  switch ($Format) {
    'Pharmaceutics' {
      $match = [regex]::Match($Entry, '^(?<route>po|iv) \((?<details>[^)]*)\)\s+(?<dose>\d+(?:\.\d+)?)\s+(?<n>\d+)\s+(?<sex>\d+|-)')
      if ($match.Success) {
        $metadata.Route = $match.Groups['route'].Value.ToUpperInvariant()
        $parts = $match.Groups['details'].Value -split ',' | ForEach-Object { $_.Trim() }
        $metadata.Formulation = Convert-Formulation $parts[0]
        $regimenPart = $parts | Where-Object { $_ -match '^(sd|qd|bid|daily)$' } | Select-Object -First 1
        if ($regimenPart) {
          $metadata.DoseRegimen = Convert-Regimen $regimenPart
        }
        $sex = $match.Groups['sex'].Value
        if ($sex -ne '-') {
          $metadata.Sex = "$sex% female"
        }
      }
    }
    'Desipramine' {
      $match = [regex]::Match($Entry, '^(?<dose>\d+(?:\.\d+)?)(?:\s*\([^)]*\))?\s+(?<regimen>s\.d\.|q\.d\.)\s+(?<route>po|iv)(?:\s+\d+\s+min\s+inf)?\s+(?<n>\d+)\s+(?<population>European|American)\s+\[\d+\]\s+(?<sex>\d+|-)\b')
      if ($match.Success) {
        $metadata.Route = $match.Groups['route'].Value.ToUpperInvariant()
        $metadata.DoseRegimen = Convert-Regimen $match.Groups['regimen'].Value
        $metadata.Population = $match.Groups['population'].Value
        $sex = $match.Groups['sex'].Value
        if ($sex -ne '-') {
          $metadata.Sex = "$sex% female"
        }
      }
    }
    'Ketoconazole' {
      $match = [regex]::Match($Entry, '^(?<dose>\d+(?:\.\d+)?)\s+(?<formulation>sol|tab|cap)\s+(?<regimen>s\.d|m\.d)\s+(?<n>\d+)')
      if ($match.Success) {
        $metadata.Formulation = Convert-Formulation $match.Groups['formulation'].Value
        $metadata.DoseRegimen = Convert-Regimen "$($match.Groups['regimen'].Value)."
        $sexMatch = [regex]::Match($Entry, '\s(?<sex>\d+|-)\s+(?:training|test)\s+[A-Za-z]')
        if ($sexMatch.Success -and $sexMatch.Groups['sex'].Value -ne '-') {
          $metadata.Sex = "$($sexMatch.Groups['sex'].Value)% female"
        }
      }
    }
    'Quinidine' {
      $match = [regex]::Match($Entry, '^(?<salt>\S+)\s+(?<base>\S+)\s+(?<regimen>s\.d\.|t\.i\.d\.|q\.i\.d\.|s\.d\.\s+\+\s+q\.i\.d\.)\s+(?<route>po|iv)(?:\s+\d+\s+min\s+inf)?(?:\s+(?<formulation>tab|cap|sol))?\s+(?<n>\d+)\s+(?<population>European|American|Asian|Japanese)\s+\[\d+\]\s+(?<sex>\d+|-)')
      if ($match.Success) {
        $metadata.Route = $match.Groups['route'].Value.ToUpperInvariant()
        $metadata.Formulation = Convert-Formulation $match.Groups['formulation'].Value
        $metadata.DoseRegimen = Convert-Regimen $match.Groups['regimen'].Value
        $metadata.Population = $match.Groups['population'].Value
        $sex = $match.Groups['sex'].Value
        if ($sex -ne '-') {
          $metadata.Sex = "$sex% female"
        }
      }
    }
    'Clomiphene' {
      $match = [regex]::Match($Entry, 'po,\s*(?<formulation>tab|caps),\s*(?<regimen>s\.d\.|m\.d\.).*?\s(?<n>\d+)\s+(?<sex>\d+|-)\s')
      if ($match.Success) {
        $metadata.Route = 'PO'
        $metadata.Formulation = Convert-Formulation $match.Groups['formulation'].Value
        $metadata.DoseRegimen = Convert-Regimen $match.Groups['regimen'].Value
        $sex = $match.Groups['sex'].Value
        if ($sex -ne '-') {
          $metadata.Sex = "$sex% female"
        }
      }
    }
  }

  return [pscustomobject]$metadata
}

function Get-TableDose {
  param([string]$Format, [string]$Entry, [string]$ObservedDataId)

  switch ($Format) {
    'Quinidine' {
      if ($ObservedDataId -match 'quinidine base') {
        $match = [regex]::Match($Entry, '^\S+\s+(?<dose>\d+(?:\.\d+)?)')
      } else {
        $match = [regex]::Match($Entry, '^(?<dose>\d+(?:\.\d+)?)')
      }
    }
    default { $match = [regex]::Match($Entry, '^(?<dose>\d+(?:\.\d+)?)') }
  }
  if ($match.Success) {
    return [double]::Parse($match.Groups['dose'].Value, [Globalization.CultureInfo]::InvariantCulture)
  }
  return $null
}

function Test-TableCypMatch {
  param([string]$ObservedGroup, [string]$Entry)

  if ([string]::IsNullOrWhiteSpace($ObservedGroup) -or $ObservedGroup -eq 'Not declared') {
    return $false
  }

  $scoreMatch = [regex]::Match($ObservedGroup, '^AS=(?<score>\d+(?:\.\d+)?)$', 'IgnoreCase')
  if ($scoreMatch.Success) {
    $score = [regex]::Escape($scoreMatch.Groups['score'].Value)
    return $Entry -match "AS\s*=\s*$score(?:\*|\b)"
  }

  switch ($ObservedGroup.ToUpperInvariant()) {
    'PM' { return $Entry -match '\bPM\b' }
    'NM' { return $Entry -match '\bNM\b' }
    'EM' { return $Entry -match '\b(?:EM|NM)\b' }
    'IM' { return $Entry -match '\bIM\b' }
    'UM' { return $Entry -match '\bUM\b' }
    default { return $false }
  }
}

function Get-TableN {
  param([string]$Format, [string]$Entry)

  $patterns = switch ($Format) {
    'Pharmaceutics' { @('^(?:po|iv) \([^)]*\)\s+\d+(?:\.\d+)?\s+(?<n>\d+)') }
    'Desipramine' { @('(?:\bpo\b|\biv\b)(?:\s+\d+\s+min\s+inf)?\s+(?<n>\d+)\s+(?:European|American)') }
    'Ketoconazole' { @('^\d+(?:\.\d+)?\s+(?:sol|tab|cap)\s+(?:s\.d|m\.d)\s+(?<n>\d+)') }
    'Quinidine' { @('(?:\bpo\b|\biv\b)(?:\s+\d+\s+min\s+inf)?(?:\s+(?:tab|cap|sol))?\s+(?<n>\d+)\s+(?:European|American|Asian|Japanese)') }
    'Clomiphene' { @('po,\s*(?:tab|caps),\s*(?:s\.d\.|m\.d\.).*?\s(?<n>\d+)\s+(?:\d+|-)\s') }
  }
  foreach ($pattern in $patterns) {
    $match = [regex]::Match($Entry, $pattern)
    if ($match.Success) {
      return [int]$match.Groups['n'].Value
    }
  }
  return $null
}

function Write-Utf8LfCsv {
  param([string]$Path, [object[]]$Rows)

  $content = (($Rows | ConvertTo-Csv -NoTypeInformation) -join "`n") + "`n"
  [IO.File]::WriteAllText($Path, $content, [Text.UTF8Encoding]::new($false))
}

$results = @()
foreach ($configuration in $tableConfigurations) {
  $provenancePath = Join-Path $repositoryRoot "$($configuration.Repository)\Evaluation\review\observed-data-provenance.csv"
  $textPath = Join-Path $sourceTextRoot $configuration.TextFile
  $literaturePath = Join-Path $literatureRoot $configuration.LiteratureFile
  $allLines = Get-Content -LiteralPath $textPath
  $tableEntries = @(for ($lineIndex = $configuration.StartLine; $lineIndex -le $configuration.EndLine; $lineIndex++) {
    [pscustomobject]@{
      LineNumber = $lineIndex
      Text = $allLines[$lineIndex - 1].Trim()
    }
  }) | Where-Object { $_.Text -match '\d{4}' }
  $sourceHash = (Get-FileHash -LiteralPath $literaturePath -Algorithm SHA256).Hash
  $rows = @(Import-Csv -LiteralPath $provenancePath)

  foreach ($row in $rows) {
    if ($row.SourceFile -eq $configuration.LiteratureFile) {
      $row.SourceFile = ''
      $row.SourceSHA256 = ''
      $row.SourceLocation = ''
      $row.Analyte = ''
      $row.DoseRegimen = ''
      $row.Population = ''
      $row.Sex = ''
      $row.FedState = ''
      $row.ReviewStatus = 'Needs source and metadata confirmation'
    }

    $signature = Get-StudySignature ($row.StudyLabel)
    if (-not $signature) {
      $row.ReviewStatus = 'Source clinical-table match required'
      $results += [pscustomobject]@{ Repository = $configuration.Repository; ObservedDataId = $row.ObservedDataId; Match = 'No study signature'; SourceLocation = '' }
      continue
    }

    $candidates = @($tableEntries | Where-Object {
      $normalizedEntry = Normalize-Text ($_.Text)
      $normalizedEntry -match "\b$([regex]::Escape($signature.Author))\s+(?:et\s+al\s+)?$($signature.Year)\b"
    })
    if ($candidates.Count -eq 0) {
      $row.ReviewStatus = 'Source clinical-table match required'
      $results += [pscustomobject]@{ Repository = $configuration.Repository; ObservedDataId = $row.ObservedDataId; Match = 'No matching study'; SourceLocation = '' }
      continue
    }

    $discrepancies = [Collections.Generic.List[string]]::new()
    $observedDose = Get-ObservedDose ($row.ObservedDataId)
    if ($null -ne $observedDose) {
      $doseMatches = @($candidates | Where-Object {
        $tableDose = Get-TableDose $configuration.Format ($_.Text) ($row.ObservedDataId)
        $null -ne $tableDose -and [Math]::Abs($tableDose - $observedDose) -lt 0.001
      })
      if ($doseMatches.Count -gt 0) {
        $candidates = $doseMatches
      } elseif (@($candidates | Where-Object { $null -ne (Get-TableDose $configuration.Format ($_.Text) ($row.ObservedDataId)) }).Count -gt 0) {
        $discrepancies.Add('dose')
      }
    }

    $observedN = Get-ObservedN ($row.ObservedDataId)
    if ($null -ne $observedN) {
      $nMatches = @($candidates | Where-Object { (Get-TableN $configuration.Format ($_.Text)) -eq $observedN })
      if ($nMatches.Count -gt 0) {
        $candidates = $nMatches
      } elseif (@($candidates | Where-Object { $null -ne (Get-TableN $configuration.Format ($_.Text)) }).Count -gt 0) {
        $discrepancies.Add('sample size')
      }
    }

    $observedCyp = Get-ObservedCypGroup ($row.ObservedDataId) ($row.CYP2D6Group)
    $cypMatches = @($candidates | Where-Object { Test-TableCypMatch $observedCyp ($_.Text) })
    if ($cypMatches.Count -gt 0) {
      $candidates = $cypMatches
    }

    if ($candidates.Count -ne 1) {
      $row.ReviewStatus = 'Source clinical-table match required'
      $results += [pscustomobject]@{ Repository = $configuration.Repository; ObservedDataId = $row.ObservedDataId; Match = "Ambiguous ($($candidates.Count) candidate rows)"; SourceLocation = '' }
      continue
    }

    $candidate = $candidates[0]
    $metadata = Get-TableMetadata $configuration.Format ($candidate.Text) ($row.Route) ($row.CYP2D6Group)
    $row.SourceFile = $configuration.LiteratureFile
    $row.SourceSHA256 = $sourceHash
    $row.SourceLocation = "$($configuration.SourceLocation), text extract line $($candidate.LineNumber)"
    $row.Analyte = Get-Analyte $configuration.Repository ($row.ObservedDataId)
    $row.Route = $metadata.Route
    $row.Formulation = $metadata.Formulation
    $row.DoseRegimen = $metadata.DoseRegimen
    $row.Population = $metadata.Population
    $row.Sex = $metadata.Sex
    $row.FedState = Get-FedState ($row.ObservedDataId)
    $row.CYP2D6Group = Get-ObservedCypGroup ($row.ObservedDataId) ($metadata.CYP2D6Group)
    $observedFrequency = Get-ObservedFrequency ($row.ObservedDataId)
    if ($observedFrequency -and $metadata.DoseRegimen -notin @('Not reported in source clinical table', 'Multiple dose') -and $observedFrequency -ne $metadata.DoseRegimen) {
      $discrepancies.Add('dose frequency')
    }

    if ($discrepancies.Count -gt 0) {
      $row.ReviewStatus = "Clinical-table discrepancy: $($discrepancies -join ', ')"
      $results += [pscustomobject]@{ Repository = $configuration.Repository; ObservedDataId = $row.ObservedDataId; Match = "Discrepancy ($($discrepancies -join ', '))"; SourceLocation = $row.SourceLocation }
      continue
    }

    $row.ReviewStatus = 'Complete'
    $results += [pscustomobject]@{ Repository = $configuration.Repository; ObservedDataId = $row.ObservedDataId; Match = 'Matched'; SourceLocation = $row.SourceLocation }
  }

  if ($Apply) {
    Write-Utf8LfCsv -Path $provenancePath -Rows $rows
  }
}

$summary = $results | Group-Object Repository, Match | ForEach-Object {
  [pscustomobject]@{
    Repository = ($_.Group | Select-Object -First 1).Repository
    Match = ($_.Group | Select-Object -First 1).Match
    Rows = $_.Count
  }
}
$summary | Sort-Object Repository, Match | Format-Table -AutoSize

if (-not $Apply) {
  Write-Host 'Dry run only. Re-run with -Apply to update provenance CSV files.'
}
