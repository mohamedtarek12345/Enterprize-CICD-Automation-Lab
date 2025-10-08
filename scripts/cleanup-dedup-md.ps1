<#
Removes consecutive duplicate lines in markdown files under the repository.
This is safe and idempotent: it only collapses repeated adjacent identical lines.

Usage:
  pwsh -NoProfile -NonInteractive -File ./scripts/cleanup-dedup-md.ps1
#>

param(
    [string]$Root = (Get-Location).Path,
    [switch]$Verbose
)

$changed = @()

# Exclude common backup or vendored folders
$excludePatterns = @('.git','node_modules','.backup')

function ShouldExclude([string]$path) {
    foreach ($p in $excludePatterns) {
        if ($path -like "*${p}*") { return $true }
    }
    return $false
}

$mdFiles = Get-ChildItem -Path $Root -Recurse -Include *.md -File -ErrorAction SilentlyContinue | Where-Object { -not (ShouldExclude $_.FullName) }

foreach ($f in $mdFiles) {
    try {
        $lines = Get-Content -LiteralPath $f.FullName -ErrorAction Stop
    } catch {
        Write-Warning "Failed to read $($f.FullName): $_"
        continue
    }

    if ($lines.Count -eq 0) { continue }

    $out = New-Object System.Collections.Generic.List[string]
    $prev = $null
    foreach ($line in $lines) {
        if ($null -eq $prev -or $line -ne $prev) {
            [void]$out.Add($line)
            $prev = $line
        }
    }

    if ($out.Count -ne $lines.Count) {
        # Backup original just in case
        $bak = "$($f.FullName).bak"
        Copy-Item -LiteralPath $f.FullName -Destination $bak -Force
        $out | Set-Content -LiteralPath $f.FullName -Encoding UTF8
        $changed += $f.FullName
        if ($Verbose) { Write-Host "Deduped $($f.FullName) (orig: $($lines.Count) -> $($out.Count))" }
    }
}

if ($changed.Count -eq 0) {
    Write-Host "No markdown files needed deduplication."
} else {
    Write-Host "Deduplicated files:`n"
    $changed | ForEach-Object { Write-Host " - $_" }
    Write-Host "Backups created with .bak suffix alongside originals."
}
