<#
.SYNOPSIS
    Extracts the release notes for a package version from CHANGELOG.md.

.DESCRIPTION
    A prerelease version (one with a suffix, such as 7.4.0-preview.1) takes the
    "In development" section. A stable version (such as 7.4.0) takes the
    "Version 7.4.0" section. Fails if the section is missing or empty.

.EXAMPLE
    ./build/Get-ReleaseNotes.ps1 -Version 7.4.0-preview.1 -OutFile notes.md
#>
param(
    [Parameter(Mandatory)]
    [string]$Version,

    [string]$Changelog,

    [string]$OutFile
)

$ErrorActionPreference = 'Stop'

if (-not $Changelog) { $Changelog = Join-Path $PSScriptRoot '../CHANGELOG.md' }

$heading = if ($Version.Contains('-')) { 'In development' } else { "Version $Version" }

$section = $null
foreach ($line in Get-Content -LiteralPath $Changelog) {
    if ($line -match '^####\s+\*\*(.+?)\*\*\s*$') {
        if ($null -ne $section) { break }
        if ($Matches[1].Trim() -eq $heading) { $section = [System.Collections.Generic.List[string]]::new() }
        continue
    }

    if ($null -ne $section) { $section.Add($line) }
}

$notes = if ($null -ne $section) { ($section -join "`n").Trim() } else { '' }
if (-not $notes) {
    Write-Error "CHANGELOG.md has no notes under '#### **$heading**' for version $Version."
    exit 1
}

if ($OutFile) {
    [System.IO.File]::WriteAllText($OutFile, $notes)
}
else {
    $notes
}
