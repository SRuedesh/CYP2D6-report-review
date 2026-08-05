[CmdletBinding()]
param(
  [string]$RepositoryRoot = (Join-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent) 'repos'),
  [string]$OutputFile = (Join-Path $PSScriptRoot 'cross-repository-expression-profile-comparison.csv')
)

$ErrorActionPreference = 'Stop'
$repositories = Get-ChildItem -LiteralPath $RepositoryRoot -Directory |
  Where-Object { $_.Name -match '^(Atomoxetine|Clomiphene|Desipramine|Ketoconazole|Metoprolol|Paroxetine|Quinidine|Risperidone)-Model$' }

$records = foreach ($repository in $repositories) {
  $snapshotFile = Get-ChildItem -LiteralPath $repository.FullName -Filter '*.json' -File |
    Where-Object { $_.Name -notmatch '^dictionary' } |
    Select-Object -First 1
  $snapshot = Get-Content -LiteralPath $snapshotFile.FullName -Raw | ConvertFrom-Json
  foreach ($profile in @($snapshot.ExpressionProfiles)) {
    foreach ($parameter in @($profile.Parameters)) {
      if ($null -ne $parameter.Path -and $null -ne $parameter.Value) {
        [pscustomobject]@{
          Repository = $repository.Name
          Molecule = [string]$profile.Molecule
          Category = [string]$profile.Category
          ParameterPath = [string]$parameter.Path
          Unit = if ($null -ne $parameter.Unit) { [string]$parameter.Unit } else { '' }
          Value = [string]$parameter.Value
        }
      }
    }
  }
}

$comparison = foreach ($group in $records | Group-Object Molecule, Category, ParameterPath, Unit) {
  $values = @($group.Group.Value | Sort-Object -Unique)
  $repos = @($group.Group.Repository | Sort-Object -Unique)
  [pscustomobject]@{
    Molecule = $group.Group[0].Molecule
    Category = $group.Group[0].Category
    ParameterPath = $group.Group[0].ParameterPath
    Unit = $group.Group[0].Unit
    Repositories = $repos -join '; '
    RepositoryCount = $repos.Count
    Values = $values -join '; '
    ValueCount = $values.Count
    StrictStatus = if ($repos.Count -lt 2) { 'Not comparable' } elseif ($values.Count -eq 1) { 'Consistent' } else { 'Strict mismatch' }
  }
}

$content = $comparison | Sort-Object Molecule, Category, ParameterPath, Unit | ConvertTo-Csv -NoTypeInformation
[System.IO.File]::WriteAllText($OutputFile, ($content -join "`n") + "`n", [System.Text.UTF8Encoding]::new($false))
if (@($comparison | Where-Object StrictStatus -eq 'Strict mismatch').Count -gt 0) {
  throw 'Strict cross-repository expression-profile mismatches were detected'
}
