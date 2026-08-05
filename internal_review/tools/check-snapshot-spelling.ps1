[CmdletBinding()]
param(
  [string]$RepositoryRoot = (Join-Path $PSScriptRoot '..\..\..\repos'),
  [string[]]$RepositoryNames = @(),
  [switch]$SkipSpellcheck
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

function Test-HumanReadableText {
  param([string]$Value)

  $text = $Value.Trim()
  if ([string]::IsNullOrWhiteSpace($text) -or $text.Length -lt 3) {
    return $false
  }
  if ($text -match '^(?i:https?://|doi:|urn:|file:)') {
    return $false
  }
  if ($text -match '^[0-9.+\-eE]+(?:\s*[A-Za-zµ/_^0-9-]+)?$') {
    return $false
  }
  if ($text -match '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$') {
    return $false
  }
  if ($text -match '[\\/]') {
    return $false
  }
  return $true
}

function Get-HumanReadableSnapshotText {
  param(
    [AllowNull()] [object]$Node,
    [string]$Path = '$'
  )

  if ($null -eq $Node -or $Node -is [ValueType]) {
    return
  }
  if ($Node -is [string]) {
    return
  }
  if ($Node -is [System.Collections.IEnumerable]) {
    $index = 0
    foreach ($item in $Node) {
      Get-HumanReadableSnapshotText -Node $item -Path "$Path[$index]"
      $index++
    }
    return
  }

  foreach ($property in @($Node.PSObject.Properties)) {
    $propertyPath = "$Path.$($property.Name)"
    if ($property.Value -is [string] -and $property.Name -match '^(Name|Description|Title|Caption|Label|Comment)$') {
      $value = ([string]$property.Value).Trim()
      if (Test-HumanReadableText -Value $value) {
        [pscustomobject]@{
          Path = $propertyPath
          Text = $value
        }
      }
      continue
    }
    Get-HumanReadableSnapshotText -Node $property.Value -Path $propertyPath
  }
}

function Invoke-SnapshotSpellcheck {
  param(
    [Parameter(Mandatory)] [string]$RepositoryPath,
    [Parameter(Mandatory)] [string]$ReviewFile
  )

  $docker = Get-Command docker -ErrorAction SilentlyContinue
  if (-not $docker) {
    throw "Docker is required for snapshot spell checking: $RepositoryPath"
  }
  $wordlist = Join-Path $RepositoryPath '.github/workflows/wordlist.txt'
  if (-not (Test-Path -LiteralPath $wordlist)) {
    throw "Repository wordlist is unavailable: $wordlist"
  }
  $configPath = Join-Path $RepositoryPath '.spellcheck.yml'
  $globalWordlistPath = Join-Path $RepositoryPath 'wordlist_osp_global.txt'
  $configLines = @(
    'matrix:',
    '- name: Snapshot text',
    '  aspell:',
    '    lang: en',
    '  dictionary:',
    '    wordlists:',
    '    - .github/workflows/wordlist.txt',
    '    - ./wordlist_osp_global.txt',
    '    encoding: utf-8',
    '  pipeline:',
    '  - pyspelling.filters.markdown:',
    '  - pyspelling.filters.html:',
    '      comments: false',
    '      ignores:',
    '      - code',
    '      - pre',
    '  sources:',
    '  - Evaluation/review/snapshot-spelling.md',
    '  default_encoding: utf-8'
  )
  Write-Utf8Lf -Path $configPath -Lines $configLines
  try {
    Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/Open-Systems-Pharmacology/Workflows/main/Data/wordlist_osp_global.txt' -OutFile $globalWordlistPath
    $output = docker run --rm -v "${RepositoryPath}:/github/workspace" -w /github/workspace jonasbn/github-action-spellcheck:0.35.0 2>&1
    $output
    if (($LASTEXITCODE -ne 0) -or (($output -join "`n") -match 'Spelling check failed|Misspelled words|::error')) {
      throw "Snapshot spell check failed: $RepositoryPath"
    }
  } finally {
    Remove-Item -LiteralPath $configPath, $globalWordlistPath -Force -ErrorAction SilentlyContinue
  }
}

$repositoryRoot = Resolve-Path $RepositoryRoot
$repositories = Get-ChildItem -LiteralPath $repositoryRoot -Directory |
  Where-Object { $_.Name -match '^(Atomoxetine|Clomiphene|Desipramine|Ketoconazole|Metoprolol|Paroxetine|Quinidine|Risperidone)-Model$' }
if ($RepositoryNames.Count -gt 0) {
  $repositories = @($repositories | Where-Object { $_.Name -in $RepositoryNames })
  if ($repositories.Count -ne $RepositoryNames.Count) {
    throw 'One or more requested repositories are not eligible snapshot spell-check targets.'
  }
}

foreach ($repository in $repositories) {
  $snapshotFile = Get-ChildItem -LiteralPath $repository.FullName -Filter '*.json' -File |
    Where-Object { $_.Name -notmatch '^dictionary' } |
    Select-Object -First 1
  if (-not $snapshotFile) {
    throw "$($repository.Name): model snapshot JSON was not found"
  }
  $reviewRoot = Join-Path $repository.FullName 'Evaluation/review'
  New-Item -ItemType Directory -Force -Path $reviewRoot | Out-Null
  $snapshot = Get-Content -LiteralPath $snapshotFile.FullName -Raw | ConvertFrom-Json
  $allEntries = @(Get-HumanReadableSnapshotText -Node $snapshot)
  $entries = @($allEntries |
    Group-Object Text |
    Sort-Object Name |
    ForEach-Object {
      [pscustomobject]@{
        Path = $_.Group[0].Path
        Text = $_.Name
        Occurrences = $_.Count
      }
    })
  $reviewLines = @(
    "# $($repository.Name) Snapshot Spelling Check",
    '',
    "1. Snapshot: ``$($snapshotFile.Name)``",
    "2. Human-readable fields found: $($allEntries.Count)",
    "3. Unique text values checked: $($entries.Count)",
    '4. Included fields: `Name`, `Description`, `Title`, `Caption`, `Label`, and `Comment`.',
    '5. Excluded values: identifiers, paths, URLs, units, and numerical values.',
    '',
    '## Extracted text',
    ''
  )
  foreach ($entry in $entries) {
    $escapedText = $entry.Text -replace '\|', '\\|'
    $reviewLines += "- ``$($entry.Path)`` ($($entry.Occurrences) occurrence(s)): $escapedText"
  }
  $reviewFile = Join-Path $reviewRoot 'snapshot-spelling.md'
  Write-Utf8Lf -Path $reviewFile -Lines $reviewLines
  if (-not $SkipSpellcheck) {
    Invoke-SnapshotSpellcheck -RepositoryPath $repository.FullName -ReviewFile $reviewFile
  }
}
