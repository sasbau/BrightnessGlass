# Writes the release notes of one version, taken from CHANGELOG.md, to a file.
#
#   ./tools/release-notes.ps1 -Tag v1.2.1 -Out obj/release-notes.md
#
# The section starts at "## 1.2.1" and ends before the next "## " heading.
# Exits with code 1 if CHANGELOG.md has no section for that version.
param(
    [Parameter(Mandatory)] [string]$Tag,
    [Parameter(Mandatory)] [string]$Out
)
$ErrorActionPreference = 'Stop'
$version = $Tag.TrimStart('v')
$changelog = Join-Path $PSScriptRoot '..\CHANGELOG.md'
$lines = [IO.File]::ReadAllLines($changelog, [Text.Encoding]::UTF8)

$start = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match "^## $([regex]::Escape($version))(\s|$)") { $start = $i + 1; break }
}
if ($start -lt 0) {
    Write-Host "CHANGELOG.md has no section for $version"
    exit 1
}
$end = $lines.Count
for ($i = $start; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^## ') { $end = $i; break }
}

$body = ($lines[$start..($end - 1)] -join "`n").Trim()
$Out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Out)  # .NET resolves relative paths elsewhere
$dir = Split-Path -Parent $Out
if ($dir) { New-Item -ItemType Directory -Force $dir | Out-Null }
[IO.File]::WriteAllText($Out, $body + "`n", (New-Object Text.UTF8Encoding($false)))
Write-Host "Release notes for $version written to $Out"
exit 0
