<#
.SYNOPSIS
    Create a new Vaelor project from a built-in template.

.EXAMPLE
    powershell -File tools/new_vaelor_project.ps1 -Path C:\Projects\MyGame -Template racer -Name "My Game"
#>
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Path,
    [ValidateSet("racer", "citybuilder", "actionrpg", "platformer", "fps")][string]$Template = "racer",
    [string]$Name = ""
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$templateDir = Join-Path $repoRoot "templates\$Template"

if (-not (Test-Path $templateDir)) {
    throw "Template not found: $Template"
}
if (Test-Path $Path) {
    throw "Destination already exists: $Path"
}

Copy-Item -Path $templateDir -Destination $Path -Recurse

if ([string]::IsNullOrWhiteSpace($Name)) {
    $Name = Split-Path -Leaf $Path
}

$projectFile = Join-Path $Path "project.godot"
$content = Get-Content $projectFile -Raw
$content = $content -replace 'config/name="[^"]*"', ('config/name="' + $Name + '"')
Set-Content -Path $projectFile -Value $content -NoNewline

Write-Host "Created '$Name' at $Path using the $Template template."
Write-Host "Open it with: vaelor.exe --path `"$Path`""
