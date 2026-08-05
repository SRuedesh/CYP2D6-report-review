[CmdletBinding()]
param(
  [string]$RepositoryRoot = (Join-Path $PSScriptRoot '..\..\..\repos')
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Write-Utf8Lf {
  param(
    [Parameter(Mandatory)] [string]$Path,
    [AllowNull()] [AllowEmptyString()] [string[]]$Lines = @()
  )

  [IO.File]::WriteAllText($Path, ((@($Lines) -join "`n") + "`n"), [Text.UTF8Encoding]::new($false))
}

function Get-NormalizedKey {
  param([string]$Value)

  $transliterated = $Value -replace '[øØ]', 'o' -replace '[æÆ]', 'ae' -replace '[ß]', 'ss'
  $transliterated = [regex]::Replace($transliterated.Normalize([Text.NormalizationForm]::FormD), '\p{Mn}', '')
  return ([regex]::Replace($transliterated.ToLowerInvariant(), '[^a-z0-9]', ''))
}

function Get-RenderedPlotKey {
  param([string]$ImageReference)

  $name = [IO.Path]::GetFileNameWithoutExtension($ImageReference)
  $name = $name -replace '^\d+_time_profile_plot_', ''
  return Get-NormalizedKey $name
}

$repositoryRoot = Resolve-Path $RepositoryRoot
$pdfToText = Get-Command pdftotext -ErrorAction SilentlyContinue
$repositories = Get-ChildItem -LiteralPath $repositoryRoot -Directory |
  Where-Object { $_.Name -match '^(Atomoxetine|Clomiphene|Desipramine|Ketoconazole|Metoprolol|Paroxetine|Quinidine|Risperidone)-Model$' }
$failedRepositories = [Collections.Generic.List[string]]::new()

foreach ($repository in $repositories) {
  $reviewRoot = Join-Path $repository.FullName 'Evaluation\review'
  $tempRoot = Join-Path $repository.FullName 'Evaluation\re_input\temp'
  if (-not (Test-Path -LiteralPath $tempRoot)) {
    Write-Warning "$($repository.Name): generated input directory is unavailable"
    continue
  }
  $mappingFile = Get-ChildItem -LiteralPath $tempRoot -Recurse -Filter 'mapping.json' -File |
    Select-Object -First 1
  if (-not $mappingFile) {
    Write-Warning "$($repository.Name): no generated mapping.json found"
    continue
  }

  $mapping = Get-Content -LiteralPath $mappingFile.FullName -Raw | ConvertFrom-Json
  $simulationKeys = @($mapping.SimulationMappings | ForEach-Object { Get-NormalizedKey "$($_.Project)$($_.Simulation)" })
  $plotCounts = @{}
  foreach ($plot in @($mapping.Plots)) {
    $key = Get-NormalizedKey "$($plot.Project)$($plot.Simulation)"
    $plotCounts[$key] = 1 + ($plotCounts[$key] ?? 0)
  }
  $mappingMissingPlots = @($simulationKeys | Where-Object { -not $plotCounts.ContainsKey($_) })
  $mappingDuplicatePlots = @($plotCounts.GetEnumerator() | Where-Object Value -ne 1)

  $markdownCandidates = @(
    (Join-Path $repository.FullName 'Evaluation\re_output\report.md'),
    (Join-Path $repository.FullName 'Evaluation\report\report.md')
  )
  $markdownPath = $markdownCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
  $markdownStatus = 'Report Markdown unavailable'
  $missingImages = @()
  $renderedMissingSimulations = @()
  $renderedDuplicatePlots = @()
  $unexpectedRenderedPlots = @()
  $renderedPlotCount = 0
  if ($markdownPath) {
    $markdownFiles = Get-ChildItem -LiteralPath (Split-Path $markdownPath -Parent) -Recurse -File -Filter '*.md'
    $imageReferences = @(
      foreach ($markdownFile in $markdownFiles) {
        $markdown = (Get-Content -LiteralPath $markdownFile.FullName -Raw) ?? ''
        foreach ($match in [regex]::Matches($markdown, '!\[[^\]]*\]\((?<path>[^)]+time_profile_plot_[^)]+\.png)\)', 'IgnoreCase')) {
          [pscustomobject]@{
            Path = $match.Groups['path'].Value
            MarkdownPath = $markdownFile.FullName
          }
        }
      }
    )
    $renderedPlotCount = $imageReferences.Count
    $missingImages = @($imageReferences | Where-Object { -not (Test-Path -LiteralPath (Join-Path (Split-Path $_.MarkdownPath -Parent) $_.Path)) })
    $renderedKeys = @($imageReferences | ForEach-Object { Get-RenderedPlotKey $_.Path })
    $renderedMissingSimulations = @($simulationKeys | Where-Object { $_ -notin $renderedKeys })
    $renderedDuplicatePlots = @($renderedKeys | Group-Object | Where-Object Count -ne 1)
    $unexpectedRenderedPlots = @($renderedKeys | Where-Object { $_ -notin $simulationKeys })
    $markdownStatus = if ($missingImages.Count -eq 0 -and $renderedMissingSimulations.Count -eq 0 -and $renderedDuplicatePlots.Count -eq 0 -and $unexpectedRenderedPlots.Count -eq 0) { 'Pass' } else { 'Fail' }
  }

  $pdfCandidates = @(
    (Join-Path $repository.FullName 'Evaluation\re_output\report.pdf'),
    (Join-Path $repository.FullName 'Evaluation\report\report.pdf')
  )
  $pdfPath = $pdfCandidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
  $pdfStatus = 'Report PDF unavailable'
  $pdfTimeProfileCount = ''
  if ($pdfPath -and $pdfToText) {
    $pdfText = @(& $pdfToText.Source -layout $pdfPath -) -join "`n"
    $pdfTimeProfileCount = ([regex]::Matches($pdfText, 'Time Profile Analysis', 'IgnoreCase')).Count
    $pdfStatus = if ($pdfTimeProfileCount -eq $simulationKeys.Count) { 'Pass' } else { 'Fail' }
  } elseif ($pdfPath) {
    $pdfStatus = 'PDF text extractor unavailable'
  }

  $checkFailed = $mappingMissingPlots.Count -gt 0 -or $mappingDuplicatePlots.Count -gt 0 -or $markdownStatus -eq 'Fail' -or $pdfStatus -eq 'Fail'
  $lines = @(
    "# $($repository.Name) Rendered Plot Check",
    '',
    "1. Simulations: $($simulationKeys.Count)",
    "2. Mapping plots: $($mapping.Plots.Count)",
    "3. Rendered Markdown time-profile plots: $renderedPlotCount",
    "4. Markdown check: $markdownStatus",
    "5. PDF check: $pdfStatus",
    "6. PDF time-profile captions: $pdfTimeProfileCount",
    '',
    '## Failures',
    '',
    "1. Simulations without a mapping plot: $($mappingMissingPlots.Count)",
    "2. Simulations with duplicate mapping plots: $($mappingDuplicatePlots.Count)",
    "3. Missing Markdown image files: $($missingImages.Count)",
    "4. Simulations without a Markdown plot: $($renderedMissingSimulations.Count)",
    "5. Duplicate Markdown plots: $($renderedDuplicatePlots.Count)",
    "6. Markdown plots without a simulation: $($unexpectedRenderedPlots.Count)"
  )
  Write-Utf8Lf -Path (Join-Path $reviewRoot 'rendered-plot-check.md') -Lines $lines
  if ($checkFailed) {
    $failedRepositories.Add($repository.Name)
  }
}

if ($failedRepositories.Count -gt 0) {
  throw "Rendered plot checks failed: $($failedRepositories -join ', ')"
}
