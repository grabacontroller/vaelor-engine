<#
.SYNOPSIS
    Build an optimized Vaelor editor (and optionally export templates).
#>
param(
    [switch]$Templates,
    [int]$Jobs = [Environment]::ProcessorCount
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $repoRoot
try {
    Write-Host "Building optimized editor ($Jobs jobs)..."
    python -m SCons platform=windows target=editor production=yes lto=thin d3d12=no -j$Jobs

    if ($Templates) {
        Write-Host "Building release export templates..."
        python -m SCons platform=windows target=template_release production=yes lto=thin d3d12=no -j$Jobs
        Write-Host "Building debug export templates..."
        python -m SCons platform=windows target=template_debug d3d12=no -j$Jobs
    }

    Write-Host "Done. Output is in bin\."
} finally {
    Pop-Location
}
