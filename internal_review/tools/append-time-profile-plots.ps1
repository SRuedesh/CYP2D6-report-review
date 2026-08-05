[CmdletBinding()]
param(
  [Parameter(Mandatory)] [string]$RepositoryPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-NormalizedKey {
  param([string]$Value)

  $transliterated = $Value -replace '[øØ]', 'o' -replace '[æÆ]', 'ae' -replace '[ß]', 'ss'
  $transliterated = [regex]::Replace($transliterated.Normalize([Text.NormalizationForm]::FormD), '\p{Mn}', '')
  return ([regex]::Replace($transliterated.ToLowerInvariant(), '[^a-z0-9]', ''))
}

$repository = Resolve-Path $RepositoryPath
$outputRoot = Join-Path $repository 'Evaluation\re_output'
$mappingPath = Get-ChildItem -LiteralPath (Join-Path $repository 'Evaluation\re_input\temp') -Recurse -File -Filter 'mapping.json' |
  Select-Object -First 1 -ExpandProperty FullName
$reportPath = Join-Path $outputRoot 'report.md'
if (-not $mappingPath -or -not (Test-Path -LiteralPath $reportPath)) {
  throw 'Generated mapping.json or report.md is unavailable.'
}

$mapping = Get-Content -LiteralPath $mappingPath -Raw | ConvertFrom-Json
$images = Get-ChildItem -LiteralPath $outputRoot -Recurse -File -Filter '*time_profile_plot_*.png'
$imageByKey = @{}
foreach ($image in $images) {
  $name = [IO.Path]::GetFileNameWithoutExtension($image.Name) -replace '^\d+_time_profile_plot_', ''
  $key = Get-NormalizedKey $name
  if ($imageByKey.ContainsKey($key)) {
    throw "Duplicate rendered time-profile image for key '$key'."
  }
  $imageByKey[$key] = $image
}

$report = (Get-Content -LiteralPath $reportPath -Raw) ?? ''
$report = [regex]::Replace($report, '(?ms)\r?\n## Rendered time-profile plots\r?\n.*\z', '')
if ([regex]::IsMatch($report, '!\[[^\]]*\]\([^)]+time_profile_plot_[^)]+\.png\)', 'IgnoreCase')) {
  [IO.File]::WriteAllText($reportPath, ($report.TrimEnd() + "`n"), [Text.UTF8Encoding]::new($false))
  return
}

$lines = [Collections.Generic.List[string]]::new()
$lines.Add('')
$lines.Add('## Rendered time-profile plots')
foreach ($plot in $mapping.Plots) {
  $key = Get-NormalizedKey "$($plot.Project)$($plot.Simulation)"
  if (-not $imageByKey.ContainsKey($key)) {
    throw "No rendered time-profile image for '$($plot.Project) / $($plot.Simulation)'."
  }
  $relativePath = [IO.Path]::GetRelativePath((Split-Path $reportPath -Parent), $imageByKey[$key].FullName).Replace('\', '/')
  $lines.Add('')
  $lines.Add("### $($plot.Simulation)")
  $lines.Add('')
  $lines.Add("![]($relativePath)")
}

[IO.File]::WriteAllText($reportPath, ($report.TrimEnd() + "`n" + ($lines -join "`n") + "`n"), [Text.UTF8Encoding]::new($false))
