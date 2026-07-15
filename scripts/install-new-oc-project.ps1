#requires -version 5.1

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "new-oc-project.ps1"
if (-not (Test-Path -LiteralPath $scriptPath)) {
  throw "Missing script: $scriptPath"
}

$profilePath = $PROFILE
$profileDir = Split-Path -Path $profilePath -Parent
if (-not (Test-Path -LiteralPath $profileDir)) {
  New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
}

$functionBlock = @"

function new-oc-project {
  param(
    [Parameter(Position = 0)][string]`$Path = ".",
    [switch]`$Force,
    [switch]`$WithEvals
  )
  & "$scriptPath" -Path `$Path -Force:`$Force -WithEvals:`$WithEvals
}
"@

if (-not (Test-Path -LiteralPath $profilePath)) {
  New-Item -ItemType File -Path $profilePath -Force | Out-Null
}

$existing = Get-Content -LiteralPath $profilePath -Raw
if ($existing -notmatch "function\s+new-oc-project") {
  Add-Content -LiteralPath $profilePath -Value $functionBlock
  "Installed function 'new-oc-project' into $profilePath"
}
else {
  "Function 'new-oc-project' already exists in $profilePath"
}

"Reload your shell or run: . `"$profilePath`""
