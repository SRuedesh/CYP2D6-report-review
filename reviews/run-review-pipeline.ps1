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
$residualClassificationFile = Join-Path $PSScriptRoot 'snapshot-residual-classifications.csv'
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
    [AllowNull()] [AllowEmptyString()] [string[]]$Lines = @()
  )

  $content = (@($Lines) -join "`n") + "`n"
  [System.IO.File]::WriteAllText($Path, $content, [System.Text.UTF8Encoding]::new($false))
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

function Get-OriginClassification {
  param([string]$SourceHint)

  if ($SourceHint -match '(?i)Source:\s*ParameterIdentification|Description:\s*Optimized') {
    return 'Optimized'
  }
  if ($SourceHint -match '(?i)Source:\s*Publication') {
    return 'Publication-derived'
  }
  if ($SourceHint -match '(?i)Source:\s*Database') {
    return 'Database-derived'
  }
  if ($SourceHint -match '(?i)Source:\s*Assumption|DataSource=ASSUMED') {
    return 'Assumed or implementation decision'
  }
  if ([string]::IsNullOrWhiteSpace($SourceHint)) {
    return 'No explicit origin'
  }
  return 'Other recorded origin'
}

function Get-ScopedNamedParameters {
  param(
    [object]$Node,
    [Parameter(Mandatory)] [string]$Scope,
    [Parameter(Mandatory)] [string]$Context,
    [string]$ProfileStatus = 'Default or unspecified'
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
  if ('IsDefault' -in $names) {
    $ProfileStatus = if ([bool]$Node.IsDefault) { 'Default profile' } else { 'Non-default override' }
  }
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
          OriginClassification = Get-OriginClassification -SourceHint (Get-SourceHint -Parameter $parameter)
          ProfileStatus = $ProfileStatus
        }
      }
    }
  }

  foreach ($property in $properties) {
    if ($property.Name -in @('Parameters', 'ValueOrigin')) {
      continue
    }
    $childScope = if ($property.Name -eq 'Processes') { 'Metabolism/transport pathway' } else { $Scope }
    Get-ScopedNamedParameters -Node $property.Value -Scope $childScope -Context "$nodeContext|$($property.Name)" -ProfileStatus $ProfileStatus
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

$residualClassifications = @{}
if (Test-Path -LiteralPath $residualClassificationFile) {
  Import-Csv -LiteralPath $residualClassificationFile | ForEach-Object {
    if ([string]::IsNullOrWhiteSpace($_.Repository) -or [string]::IsNullOrWhiteSpace($_.ParameterPath) -or [string]::IsNullOrWhiteSpace($_.Classification)) {
      throw "Snapshot residual classification has no repository, parameter path, or classification: $residualClassificationFile"
    }
    $key = "$($_.Repository)`n$($_.ParameterPath)"
    if ($residualClassifications.ContainsKey($key)) {
      throw "Duplicate snapshot residual classification: $($_.Repository) | $($_.ParameterPath)"
    }
    $residualClassifications[$key] = $_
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
  $snapshotParametersByPath = @{}
  foreach ($snapshotParameter in $snapshotParameters) {
    $snapshotParametersByPath[$snapshotParameter.ParameterPath] = $snapshotParameter
  }
  $hashByFile = @{}
  foreach ($hashRecord in $hashRecords) {
    $hashByFile[$hashRecord.SourceFile] = $hashRecord.SHA256
  }
  $tableRows = foreach ($sourceKey in @($sourceComparisons.Keys | Where-Object { $_.StartsWith("$($repository.Name)`n") } | Sort-Object)) {
    $source = $sourceComparisons[$sourceKey]
    $parameter = $snapshotParametersByPath[[string]$source.ParameterPath]
    $sourceFile = [string]$source.SourceFile
    $sourceHash = if ($hashByFile.ContainsKey($sourceFile)) { $hashByFile[$sourceFile] } else { '' }
    [pscustomobject]@{
      SourceParameterPath = [string]$source.ParameterPath
      SourceValue = [string]$source.SourceValue
      SourceUnit = [string]$source.SourceUnit
      SourceFile = $sourceFile
      SourceSHA256 = $sourceHash
      SourceLocation = [string]$source.SourceLocation
      SnapshotParameterPath = if ($parameter) { $parameter.ParameterPath } else { '' }
      SnapshotValue = if ($parameter) { $parameter.SnapshotValue } else { '' }
      SnapshotUnit = if ($parameter) { $parameter.SnapshotUnit } else { '' }
      ProfileStatus = if ($parameter) { $parameter.ProfileStatus } else { '' }
      SnapshotSourceHint = if ($parameter) { $parameter.SnapshotSourceHint } else { '' }
      ComparisonStatus = if ($parameter) { [string]$source.ComparisonStatus } else { 'Missing from snapshot' }
      Comment = [string]$source.Comment
    }
  }
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'table-to-snapshot-comparison.csv') -Lines ($tableRows | ConvertTo-Csv -NoTypeInformation)
  $mappedSnapshotPaths = @{}
  foreach ($tableRow in $tableRows | Where-Object { -not [string]::IsNullOrWhiteSpace($_.SnapshotParameterPath) }) {
    $mappedSnapshotPaths[$tableRow.SnapshotParameterPath] = $true
  }
  $inactiveReferenceRows = foreach ($classificationKey in @($residualClassifications.Keys | Where-Object { $_.StartsWith("$($repository.Name)`n") } | Sort-Object)) {
    $classification = $residualClassifications[$classificationKey]
    $parameter = $snapshotParametersByPath[[string]$classification.ParameterPath]
    if (-not $parameter) {
      throw "$($repository.Name): snapshot residual classification does not match a snapshot parameter: $($classification.ParameterPath)"
    }
    [pscustomobject]@{
      ParameterPath = $parameter.ParameterPath
      ProfileStatus = $parameter.ProfileStatus
      SnapshotValue = $parameter.SnapshotValue
      SnapshotUnit = $parameter.SnapshotUnit
      Classification = [string]$classification.Classification
      Rationale = [string]$classification.Rationale
    }
  }
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'snapshot-residual-classifications.csv') -Lines ($inactiveReferenceRows | ConvertTo-Csv -NoTypeInformation)
  $residualRows = foreach ($parameter in $snapshotParameters) {
    $classificationKey = "$($repository.Name)`n$($parameter.ParameterPath)"
    $isExplicitlyClassified = $parameter.OriginClassification -in @('Optimized', 'Database-derived', 'Assumed or implementation decision', 'Other recorded origin')
    if ($parameter.ProfileStatus -ne 'Non-default override' -or $mappedSnapshotPaths.ContainsKey($parameter.ParameterPath) -or $isExplicitlyClassified -or $residualClassifications.ContainsKey($classificationKey)) {
      continue
    }
    [pscustomobject]@{
      ParameterScope = $parameter.ParameterScope
      ParameterPath = $parameter.ParameterPath
      ProfileStatus = $parameter.ProfileStatus
      SnapshotValue = $parameter.SnapshotValue
      SnapshotUnit = $parameter.SnapshotUnit
      SnapshotSourceHint = $parameter.SnapshotSourceHint
      OriginClassification = $parameter.OriginClassification
      ResidualStatus = if ($parameter.OriginClassification -eq 'Publication-derived') { 'Publication-derived override not mapped from source table' } else { 'Override has no explicit origin or source-table mapping' }
    }
  }
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'snapshot-residuals.csv') -Lines ($residualRows | ConvertTo-Csv -NoTypeInformation)
  foreach ($obsoleteFile in @('snapshot-parameters.csv', 'parameter-comparison.csv', 'parameter-issues.md', 'table-mapping-candidates.csv', 'observed-data-provenance.csv', 'coverage.md')) {
    $obsoletePath = Join-Path $reviewRoot $obsoleteFile
    if (Test-Path -LiteralPath $obsoletePath) {
      Remove-Item -LiteralPath $obsoletePath -Force
    }
  }

  $exactMatches = @($tableRows | Where-Object { $_.ComparisonStatus -eq 'Exact match' }).Count
  $unitConvertedMatches = @($tableRows | Where-Object { $_.ComparisonStatus -eq 'Unit-converted match' }).Count
  $documentedOptimizations = @($tableRows | Where-Object { $_.ComparisonStatus -eq 'Documented optimization' })
  $unexplainedMismatches = @($tableRows | Where-Object { $_.ComparisonStatus -eq 'Unexplained mismatch' })
  $missingFromSnapshot = @($tableRows | Where-Object { $_.ComparisonStatus -eq 'Missing from snapshot' })
  $parameterIssueLines = @(
    "# Local Review: $($repository.BaseName -replace '-Model$', '')",
    '',
    'This is a source-table-first comparison. Snapshot-wide parameter enumeration is not an approval gate.',
    '',
    '## Source-table comparison',
    '',
    "1. Source-table rows: $($tableRows.Count)",
    "2. Exact matches: $exactMatches",
    "3. Unit-converted matches: $unitConvertedMatches",
    "4. Documented optimizations: $($documentedOptimizations.Count)",
    "5. Unexplained mismatches: $($unexplainedMismatches.Count)",
    "6. Source-table rows missing from snapshot: $($missingFromSnapshot.Count)",
    "7. Non-default snapshot residuals: $($residualRows.Count)",
    "8. Classified inactive reference values: $($inactiveReferenceRows.Count)"
  )
  if ($unexplainedMismatches.Count -gt 0) {
    $parameterIssueLines += @('', '## [Review] Parameter issues: source discrepancies', '')
    $issueNumber = 1
    foreach ($mismatch in $unexplainedMismatches) {
      $parameterIssueLines += @(
        "$issueNumber. ``$($mismatch.SourceParameterPath)``",
        "   - Source: $($mismatch.SourceValue) $($mismatch.SourceUnit) at $($mismatch.SourceLocation) in $($mismatch.SourceFile)",
        "   - Snapshot: $($mismatch.SnapshotValue) $($mismatch.SnapshotUnit)",
        "   - $($mismatch.Comment)"
      )
      $issueNumber++
    }
  }
  if ($missingFromSnapshot.Count -gt 0 -or $residualRows.Count -gt 0) {
    $parameterIssueLines += @('', '## [Review] Snapshot residuals', '', '1. See `snapshot-residuals.csv` for non-default active values that are neither source-table mapped nor explicitly classified.', '2. Issue route: Local review record.')
  }
  $parameterIssueLines += @('', '## Passed parameter checks', '', "1. $($exactMatches + $unitConvertedMatches) source-table rows match after permitted publication rounding or explicit unit conversion.")
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'parameter-review.md') -Lines $parameterIssueLines
}

& (Join-Path $PSScriptRoot 'strict-cross-repo-comparison.ps1') -RepositoryRoot $RepositoryRoot
& (Join-Path $PSScriptRoot 'check-rendered-plots.ps1') -RepositoryRoot $RepositoryRoot
& (Join-Path $PSScriptRoot 'check-snapshot-spelling.ps1') -RepositoryRoot $RepositoryRoot
