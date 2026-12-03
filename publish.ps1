# Publish an HTML report into .\generated, refresh index.html at repo root, and git push.
# After GitHub Pages is enabled, the report is live at a fixed URL:
#   https://doris-ji.github.io/nubeqa-reports/
# Usage:
#   .\publish.ps1 path\to\report.html
#   .\publish.ps1 path\to\report.html -Name weekly-summary
#   .\publish.ps1 path\to\report.html -Name weekly -NoPush   (local only, no git push)

param(
  [Parameter(Mandatory = $true, Position = 0)]
  [string]$Source,
  [string]$Name,
  [switch]$NoPush
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$GeneratedDir = Join-Path $Root "generated"
$SiteConfigPath = Join-Path $Root "site.json"

$Slug = "nubeqa"
$Title = "NUBEQA Reports"
if (Test-Path -LiteralPath $SiteConfigPath) {
  $cfg = Get-Content -LiteralPath $SiteConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($cfg.slug)  { $Slug  = [string]$cfg.slug }
  if ($cfg.title) { $Title = [string]$cfg.title }
}
$Slug = ($Slug.Trim().Trim("/").ToLower())

if (-not (Test-Path -LiteralPath $Source -PathType Leaf)) {
  throw "Source file not found: $Source"
}
if (-not (Test-Path -LiteralPath $GeneratedDir)) {
  New-Item -ItemType Directory -Path $GeneratedDir | Out-Null
}

# 1. Copy report into generated/ with a timestamped name
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
if ([string]::IsNullOrWhiteSpace($Name)) {
  $base = [System.IO.Path]::GetFileNameWithoutExtension($Source)
  $destName = "$base-$stamp.html"
} else {
  $safe = ($Name -replace '[^\w\-]+', '-').Trim('-')
  if ([string]::IsNullOrWhiteSpace($safe)) { $safe = "report" }
  $destName = "$safe-$stamp.html"
}
$dest = Join-Path $GeneratedDir $destName
Copy-Item -LiteralPath $Source -Destination $dest -Force

# 2. Update LATEST.txt pointer
$latestPointer = Join-Path $GeneratedDir "LATEST.txt"
Set-Content -LiteralPath $latestPointer -Value $destName -Encoding UTF8

# 3. Refresh index.html at repo root -> auto-redirects to the latest report
$indexPath = Join-Path $Root "index.html"
$indexHtml = @"
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta http-equiv="refresh" content="0; url=generated/$destName">
<title>$Title</title>
</head>
<body>
<p>Redirecting to the latest report:
<a href="generated/$destName">generated/$destName</a></p>
</body>
</html>
"@
Set-Content -LiteralPath $indexPath -Value $indexHtml -Encoding UTF8

Write-Host "Published: $dest"
Write-Host "index.html now points to generated/$destName"

# 4. Commit and push so GitHub Pages serves the new report
if (-not $NoPush) {
  Push-Location $Root
  try {
    git add -- "generated/$destName" "generated/LATEST.txt" "index.html"
    git commit -m "Publish report $destName" | Out-Null
    git push
    Write-Host "Pushed to GitHub. Fixed URL will show the new report within ~1 minute:"
    Write-Host "  https://doris-ji.github.io/nubeqa-reports/"
  } catch {
    Write-Warning "git push failed: $_  (files are published locally; run 'git push' later)"
  } finally {
    Pop-Location
  }
}
