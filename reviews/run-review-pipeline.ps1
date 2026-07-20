[CmdletBinding()]
param(
  [string]$RepositoryRoot = (Join-Path (Split-Path $PSScriptRoot -Parent) 'repos'),
  [string]$PythonExecutable = $env:REVIEW_PYTHON
)

$ErrorActionPreference = 'Stop'
$workspaceRoot = Split-Path $PSScriptRoot -Parent
$literatureRoot = Join-Path $workspaceRoot 'literature'
$pdfExtractor = Join-Path $PSScriptRoot 'extract-pdf-text.py'
$parameterMappingFile = Join-Path $PSScriptRoot 'source-parameter-table-mappings.csv'
$sourceTextRoot = Join-Path (Join-Path $workspaceRoot 'tmp') 'review-source-text'
if ([string]::IsNullOrWhiteSpace($PythonExecutable)) {
  $python = Get-Command python -ErrorAction SilentlyContinue
  if ($python) {
    $PythonExecutable = $python.Source
  }
}

function Write-Utf8Lf {
  param(
    [Parameter(Mandatory)] [string]$Path,
    [Parameter(Mandatory)] [AllowEmptyString()] [string[]]$Lines
  )

  $content = ($Lines -join "`n") + "`n"
  [System.IO.File]::WriteAllText($Path, $content, [System.Text.UTF8Encoding]::new($false))
}

function Get-Route {
  param([string]$Label)

  if ($Label -match '(?i)(^|[\s,])-?iv([\s,]|$)') { return 'IV' }
  if ($Label -match '(?i)(^|[\s,])po([\s,]|$)|\boral\b') { return 'PO' }
  return 'Not declared'
}

function Get-Formulation {
  param([string]$Label)

  if ($Label -match '(?i)\bIR\b') { return 'IR' }
  if ($Label -match '(?i)\bCR\b') { return 'CR' }
  if ($Label -match '(?i)\btablet\b') { return 'Tablet' }
  if ($Label -match '(?i)\bcapsule\b') { return 'Capsule' }
  if ($Label -match '(?i)\bsolution\b') { return 'Solution' }
  return 'Not declared'
}

function Get-Phenotype {
  param([string]$Label)

  if ($Label -match '(?i)AS\s*=\s*([^,\s)]+)') { return "AS=$($Matches[1])" }
  if ($Label -match '(?i)(^|[\s,(])(PM|IM|NM|UM|EM)([\s,)]|$)') { return $Matches[2].ToUpperInvariant() }
  return 'Not declared'
}

function Get-SourceHint {
  param([object]$Parameter)

  $names = @($Parameter.PSObject.Properties.Name)
  if ('ValueOrigin' -notin $names -or $null -eq $Parameter.ValueOrigin) {
    return ''
  }

  @($Parameter.ValueOrigin.PSObject.Properties | ForEach-Object {
    if ($null -ne $_.Value -and -not [string]::IsNullOrWhiteSpace([string]$_.Value)) {
      "$($_.Name): $($_.Value)"
    }
  }) -join '; '
}

function Get-ScopedNamedParameters {
  param(
    [object]$Node,
    [Parameter(Mandatory)] [string]$Scope,
    [Parameter(Mandatory)] [string]$Context
  )

  if ($null -eq $Node -or $Node -is [string] -or $Node -is [ValueType]) {
    return
  }

  if ($Node -is [System.Collections.IEnumerable]) {
    foreach ($item in $Node) {
      Get-ScopedNamedParameters -Node $item -Scope $Scope -Context $Context
    }
    return
  }

  $properties = @($Node.PSObject.Properties)
  $names = @($properties.Name)
  $label = if ('Name' -in $names -and -not [string]::IsNullOrWhiteSpace([string]$Node.Name)) {
    [string]$Node.Name
  } elseif ('InternalName' -in $names -and -not [string]::IsNullOrWhiteSpace([string]$Node.InternalName)) {
    [string]$Node.InternalName
  } else {
    ''
  }
  $nodeContext = if ([string]::IsNullOrWhiteSpace($label)) { $Context } else { "$Context|$label" }
  foreach ($qualifierName in @('Molecule', 'DataSource')) {
    if ($qualifierName -in $names) {
      $qualifierValue = [string]$Node.$qualifierName
      if (-not [string]::IsNullOrWhiteSpace($qualifierValue)) {
        $nodeContext = "$nodeContext|$qualifierName=$qualifierValue"
      }
    }
  }

  if ('Parameters' -in $names) {
    foreach ($parameter in @($Node.Parameters)) {
      $parameterNames = @($parameter.PSObject.Properties.Name)
      if ('Name' -in $parameterNames -and 'Value' -in $parameterNames) {
        [pscustomobject]@{
          ParameterScope = $Scope
          ParameterPath = "$nodeContext|$($parameter.Name)"
          SnapshotValue = [string]$parameter.Value
          SnapshotUnit = if ('Unit' -in $parameterNames) { [string]$parameter.Unit } else { '' }
          SnapshotSourceHint = Get-SourceHint -Parameter $parameter
        }
      }
    }
  }

  foreach ($property in $properties) {
    if ($property.Name -in @('Parameters', 'ValueOrigin')) {
      continue
    }
    $childScope = if ($property.Name -eq 'Processes') { 'Metabolism/transport pathway' } else { $Scope }
    Get-ScopedNamedParameters -Node $property.Value -Scope $childScope -Context "$nodeContext|$($property.Name)"
  }
}

function Get-InScopeParameters {
  param([object]$Snapshot)

  foreach ($compound in @($Snapshot.Compounds)) {
    Get-ScopedNamedParameters -Node $compound -Scope 'Drug-dependent' -Context 'Compound'
  }

  foreach ($formulation in @($Snapshot.Formulations)) {
    Get-ScopedNamedParameters -Node $formulation -Scope 'Formulation' -Context 'Formulation'
  }
}

$hashRecords = @()
if (Test-Path -LiteralPath $literatureRoot) {
  $hashRecords = Get-ChildItem -LiteralPath $literatureRoot -Filter '*.pdf' -File |
    Sort-Object Name |
    ForEach-Object {
      [pscustomobject]@{
        SourceFile = $_.Name
        SHA256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
      }
    }
}

New-Item -ItemType Directory -Force -Path $sourceTextRoot | Out-Null
if (-not [string]::IsNullOrWhiteSpace($PythonExecutable) -and (Test-Path -LiteralPath $pdfExtractor)) {
  foreach ($source in Get-ChildItem -LiteralPath $literatureRoot -Filter '*.pdf' -File) {
    $target = Join-Path $sourceTextRoot "$($source.BaseName).txt"
    if (-not (Test-Path -LiteralPath $target)) {
      & $PythonExecutable $pdfExtractor $source.FullName $target
      if ($LASTEXITCODE -ne 0) {
        throw "Unable to extract source text from $($source.Name)"
      }
    }
  }
} else {
  Write-Warning 'Source text extraction skipped because Python or extract-pdf-text.py is unavailable'
}

$repositories = Get-ChildItem -LiteralPath $RepositoryRoot -Directory |
  Where-Object { $_.Name -match '^(Atomoxetine|Clomiphene|Desipramine|Ketoconazole|Metoprolol|Paroxetine|Quinidine|Risperidone)-Model$' }

$sourceComparisons = @{}
if (Test-Path -LiteralPath $parameterMappingFile) {
  Import-Csv -LiteralPath $parameterMappingFile | ForEach-Object {
    if ([string]::IsNullOrWhiteSpace($_.Repository) -or [string]::IsNullOrWhiteSpace($_.ParameterPath)) {
      throw "Source parameter mapping has no repository or parameter path: $parameterMappingFile"
    }
    $key = "$($_.Repository)`n$($_.ParameterPath)"
    if ($sourceComparisons.ContainsKey($key)) {
      throw "Duplicate source parameter mapping: $($_.Repository) | $($_.ParameterPath)"
    }
    $sourceComparisons[$key] = $_
  }
}

foreach ($repository in $repositories) {
  $reviewRoot = Join-Path $repository.FullName 'Evaluation/review'
  New-Item -ItemType Directory -Force -Path $reviewRoot | Out-Null

  $mappingFile = Get-ChildItem -LiteralPath (Join-Path $repository.FullName 'Evaluation/re_input/temp') -Recurse -Filter 'mapping.json' -File |
    Select-Object -First 1
  if (-not $mappingFile) {
    Write-Warning "$($repository.Name): no generated mapping.json found"
    continue
  }

  $mapping = Get-Content -LiteralPath $mappingFile.FullName -Raw | ConvertFrom-Json
  $provenanceFile = Join-Path $reviewRoot 'observed-data-provenance.csv'
  if (-not (Test-Path -LiteralPath $provenanceFile)) {
    $provenanceRows = foreach ($entry in $mapping.ObservedDataMappings) {
      $label = $entry.Id
      [pscustomobject]@{
        ObservedDataFile = Split-Path $entry.Path -Leaf
        ObservedDataId = $label
        StudyLabel = ($label -split ',')[0].Trim()
        SourceFile = ''
        SourceSHA256 = ''
        SourceLocation = ''
        Analyte = ''
        Route = Get-Route $label
        Formulation = Get-Formulation $label
        DoseRegimen = ''
        Population = ''
        Sex = ''
        FedState = ''
        CYP2D6Group = Get-Phenotype $label
        MappingIdentifier = $entry.Path
        ReviewStatus = 'Needs source and metadata confirmation'
      }
    }
    Write-Utf8Lf -Path $provenanceFile -Lines ($provenanceRows | ConvertTo-Csv -NoTypeInformation)
  }

  Write-Utf8Lf -Path (Join-Path $reviewRoot 'source-hashes.csv') -Lines ($hashRecords | ConvertTo-Csv -NoTypeInformation)

  $snapshotFile = Get-ChildItem -LiteralPath $repository.FullName -Filter '*.json' -File |
    Where-Object { $_.Name -notmatch '^dictionary' } |
    Select-Object -First 1
  if (-not $snapshotFile) {
    throw "$($repository.Name): model snapshot JSON was not found"
  }
  $snapshot = Get-Content -LiteralPath $snapshotFile.FullName -Raw | ConvertFrom-Json
  $snapshotParameters = @(Get-InScopeParameters -Snapshot $snapshot |
    Sort-Object ParameterScope, ParameterPath, SnapshotValue, SnapshotUnit)
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'snapshot-parameters.csv') -Lines ($snapshotParameters | ConvertTo-Csv -NoTypeInformation)

  $snapshotPaths = @{}
  foreach ($snapshotParameter in $snapshotParameters) {
    $snapshotPaths[$snapshotParameter.ParameterPath] = $true
  }
  foreach ($sourceKey in @($sourceComparisons.Keys | Where-Object { $_.StartsWith("$($repository.Name)`n") })) {
    $sourceParameterPath = $sourceKey.Substring($repository.Name.Length + 1)
    if (-not $snapshotPaths.ContainsKey($sourceParameterPath)) {
      throw "$($repository.Name): source parameter mapping does not match a snapshot parameter: $sourceParameterPath"
    }
  }

  $comparisonFile = Join-Path $reviewRoot 'parameter-comparison.csv'
  $existingComparisons = @{}
  if (Test-Path -LiteralPath $comparisonFile) {
    Import-Csv -LiteralPath $comparisonFile | ForEach-Object {
      $existingComparisons[$_.ParameterPath] = $_
    }
  }
  $hashByFile = @{}
  foreach ($hashRecord in $hashRecords) {
    $hashByFile[$hashRecord.SourceFile] = $hashRecord.SHA256
  }
  $comparisonRows = foreach ($parameter in $snapshotParameters) {
    $sourceKey = "$($repository.Name)`n$($parameter.ParameterPath)"
    $hasSourceComparison = $sourceComparisons.ContainsKey($sourceKey)
    $existing = if ($hasSourceComparison) {
      $sourceComparisons[$sourceKey]
    } else {
      $existingComparisons[$parameter.ParameterPath]
    }
    $sourceFile = if ($existing) { [string]$existing.SourceFile } else { '' }
    $sourceHash = if ($existing) { [string]$existing.SourceSHA256 } else { '' }
    if (-not [string]::IsNullOrWhiteSpace($sourceFile) -and $hashByFile.ContainsKey($sourceFile)) {
      $sourceHash = $hashByFile[$sourceFile]
    }
    [pscustomobject]@{
      ParameterScope = $parameter.ParameterScope
      ParameterPath = $parameter.ParameterPath
      SourceValue = if ($existing) { [string]$existing.SourceValue } else { '' }
      SourceUnit = if ($existing) { [string]$existing.SourceUnit } else { '' }
      SourceFile = $sourceFile
      SourceSHA256 = $sourceHash
      SourceLocation = if ($existing) { [string]$existing.SourceLocation } else { '' }
      SnapshotValue = $parameter.SnapshotValue
      SnapshotUnit = $parameter.SnapshotUnit
      SnapshotSourceHint = $parameter.SnapshotSourceHint
      ComparisonStatus = if ($hasSourceComparison) {
        [string]$existing.ComparisonStatus
      } elseif ($parameter.SnapshotSourceHint -match 'Source: ParameterIdentification') {
        'Optimized'
      } elseif ($existing) {
        [string]$existing.ComparisonStatus
      } else {
        'Needs source extraction'
      }
      Comment = if ($existing) { [string]$existing.Comment } else { '' }
    }
  }
  Write-Utf8Lf -Path $comparisonFile -Lines ($comparisonRows | ConvertTo-Csv -NoTypeInformation)

  $provenance = Import-Csv -LiteralPath $provenanceFile
  $resultFiles = Get-ChildItem -LiteralPath (Join-Path $repository.FullName 'Evaluation/re_output/SimulationResults') -Filter '*.csv' -File
  $coverageLines = @(
    "# $($repository.Name) Review Coverage",
    '',
    "1. Observed-data files: $($provenance.Count)",
    "2. Simulation mappings: $($mapping.SimulationMappings.Count)",
    "3. Simulation result files: $($resultFiles.Count)",
    "4. Distinct study labels: $(@($provenance.StudyLabel | Sort-Object -Unique).Count)",
    "5. Snapshot parameters: $($snapshotParameters.Count)",
    "6. Parameters requiring source extraction: $(@($comparisonRows | Where-Object { $_.ComparisonStatus -eq 'Needs source extraction' }).Count)",
    '',
    '## Route coverage',
    '',
    '| Route | Observed-data files |',
    '| --- | ---: |'
  )
  $coverageLines += $provenance | Group-Object Route | Sort-Object Name | ForEach-Object { "| $($_.Name) | $($_.Count) |" }
  $coverageLines += @('', '## Formulation coverage', '', '| Formulation | Observed-data files |', '| --- | ---: |')
  $coverageLines += $provenance | Group-Object Formulation | Sort-Object Name | ForEach-Object { "| $($_.Name) | $($_.Count) |" }
  $coverageLines += @('', '## CYP2D6 coverage', '', '| Group | Observed-data files |', '| --- | ---: |')
  $coverageLines += $provenance | Group-Object CYP2D6Group | Sort-Object Name | ForEach-Object { "| $($_.Name) | $($_.Count) |" }
  $unresolved = @($provenance | Where-Object { $_.ReviewStatus -ne 'Complete' }).Count
  $coverageLines += @('', '## Provenance completion', '', "Rows still requiring source or metadata confirmation: $unresolved")
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'coverage.md') -Lines $coverageLines

  $exactMatches = @($comparisonRows | Where-Object { $_.ComparisonStatus -eq 'Exact match' }).Count
  $unitConvertedMatches = @($comparisonRows | Where-Object { $_.ComparisonStatus -eq 'Unit-converted match' }).Count
  $documentedOptimizations = @($comparisonRows | Where-Object { $_.ComparisonStatus -eq 'Documented optimization' })
  $optimizedParameters = @($comparisonRows | Where-Object { $_.ComparisonStatus -in @('Optimized', 'Documented optimization') })
  $unexplainedMismatches = @($comparisonRows | Where-Object { $_.ComparisonStatus -eq 'Unexplained mismatch' })
  $parameterUnresolved = @($comparisonRows | Where-Object { $_.ComparisonStatus -eq 'Needs source extraction' }).Count
  $parameterIssueLines = @(
    "# Local Review Issues: $($repository.BaseName -replace '-Model$', '')",
    '',
    'GitHub posting is not permitted for this review. These are local issue drafts only.',
    '',
    '## Parameter-comparison status',
    '',
    "1. In-scope parameters: $($comparisonRows.Count)",
    "2. Exact matches: $exactMatches",
    "3. Unit-converted matches: $unitConvertedMatches",
    "4. Optimized parameters: $($optimizedParameters.Count)",
    "5. Unexplained mismatches: $($unexplainedMismatches.Count)",
    "6. Still needing source extraction: $parameterUnresolved"
  )
  if ($documentedOptimizations.Count -gt 0) {
    $parameterIssueLines += @('', '## Optimized parameters with a literature comparison', '')
    $issueNumber = 1
    foreach ($optimization in $documentedOptimizations) {
      $parameterIssueLines += @(
        "$issueNumber. ``$($optimization.ParameterPath)``",
        "   - Literature starting value: $($optimization.SourceValue) $($optimization.SourceUnit) at $($optimization.SourceLocation) in $($optimization.SourceFile)",
        "   - Optimized snapshot value: $($optimization.SnapshotValue) $($optimization.SnapshotUnit)",
        "   - $($optimization.Comment)"
      )
      $issueNumber++
    }
  }
  if ($unexplainedMismatches.Count -gt 0) {
    $parameterIssueLines += @('', '## [Review] Parameter issues: source discrepancies', '')
    $issueNumber = 1
    foreach ($mismatch in $unexplainedMismatches) {
      $parameterIssueLines += @(
        "$issueNumber. ``$($mismatch.ParameterPath)``",
        "   - Source: $($mismatch.SourceValue) $($mismatch.SourceUnit) at $($mismatch.SourceLocation) in $($mismatch.SourceFile)",
        "   - Snapshot: $($mismatch.SnapshotValue) $($mismatch.SnapshotUnit)",
        "   - $($mismatch.Comment)"
      )
      $issueNumber++
    }
  }
  if ($parameterUnresolved -gt 0) {
    $parameterIssueLines += @(
      '',
      '## [Review] Traceability: remaining source extraction',
      '',
      "1. $parameterUnresolved in-scope values are not yet linked to a table or other stable publication location.",
      '2. This is a traceability gap. It is not, by itself, evidence of a numerical discrepancy.',
      '3. Issue route: Local review record.'
    )
  }
  if ($unresolved -gt 0) {
    $parameterIssueLines += @(
      '',
      '## [Review] Traceability: observed-data provenance',
      '',
      "1. $unresolved observed-data records still need source locations or structured study metadata.",
      '2. Issue route: Local review record.'
    )
  }
  $parameterIssueLines += @('', '## Passed parameter checks', '', "1. $($exactMatches + $unitConvertedMatches) table-backed parameter values match after permitted publication rounding or explicit unit conversion.", "2. $($optimizedParameters.Count) parameter value(s) are labelled as optimized. A literature source comparison is included only when one is available.")
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'parameter-issues.md') -Lines $parameterIssueLines
}

& (Join-Path $PSScriptRoot 'strict-cross-repo-comparison.ps1') -RepositoryRoot $RepositoryRoot
