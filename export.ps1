param(
  [string]$Path
)

# =====================================
#  MHC Project Exporter (auto-detect root, safe, timestamped)
#  Zips core files (no node_modules, no .env)
# =====================================

$ErrorActionPreference = 'Stop'

Write-Host "📦 Packing MHC project..." -ForegroundColor Cyan

function Resolve-MhcRoot {
  param([string]$Path)

  # If caller provided a path, use it (normalize to directory if they gave a file)
  if ($Path) {
    $p = Resolve-Path -LiteralPath $Path -ErrorAction SilentlyContinue
    if ($p) {
      $full = $p.Path
      if (Test-Path $full -PathType Leaf) { $full = Split-Path -Parent $full }
      return $full
    }
  }

  $HOME = [Environment]::GetFolderPath('UserProfile')
  $pwdGuess = (Get-Location).Path

  # Common candidates
  $candidates = @(
    Join-Path $HOME 'mhc',
    Join-Path $HOME 'mhc\mhc',
    Join-Path $HOME 'Desktop\mhc',
    Join-Path $HOME 'Desktop\MHC',
    Join-Path $HOME 'Documents\mhc',
    Join-Path $HOME 'Downloads\mhc',
    $pwdGuess,
    (Join-Path $pwdGuess 'mhc')
  ) | Get-Unique

  # Helper: is this a JS app root?
  function Test-IsProjectRoot([string]$dir) {
    if (-not (Test-Path $dir -PathType Container)) { return $false }
    $pkg = Join-Path $dir 'package.json'
    if (Test-Path $pkg) { return $true }
    # Also accept vite config without package.json (edge)
    if (Get-ChildItem -Path $dir -Filter 'vite.config.*' -File -ErrorAction SilentlyContinue) { return $true }
    return $false
  }

  # 1) Direct candidates
  foreach ($cand in $candidates) {
    if (Test-IsProjectRoot $cand) { return $cand }
  }

  # 2) If $HOME\mhc exists, scan inside it for package.json (shallow-ish)
  $mhcTop = Join-Path $HOME 'mhc'
  if (Test-Path $mhcTop -PathType Container) {
    $pkgHits = Get-ChildItem -Path $mhcTop -Filter 'package.json' -File -Recurse -ErrorAction SilentlyContinue
    if ($pkgHits) {
      # Prefer ones whose path contains '\mhc\' or ends with '\mhc'
      $preferred = $pkgHits | Where-Object { $_.DirectoryName -match '\\mhc(\\|$)' } | Select-Object -First 1
      if (-not $preferred) { $preferred = $pkgHits | Select-Object -First 1 }
      return $preferred.DirectoryName
    }
  }

  return $null
}

$root = Resolve-MhcRoot -Path $Path
if (-not $root) {
  Write-Host "❌ Could not locate project root. Try: & `"$HOME\mhc\export.ps1`" -Path 'C:\path\to\\MHC'" -ForegroundColor Red
  exit 1
}

Write-Host "📁 Project root:" $root -ForegroundColor DarkCyan

$desktop = [Environment]::GetFolderPath('Desktop')
$stamp   = Get-Date -Format 'yyyy-MM-dd_HHmm'
$outFile = Join-Path $desktop "MHC-export_$stamp.zip"

# Include core project files; intentionally skip .env (use .env.example instead)
$includePatterns = @(
  'src',
  'public',
  'index.html',
  'package.json',
  'package-lock.json',
  'pnpm-lock.yaml',
  'yarn.lock',
  'vite.config.*',
  'tailwind.config.*',
  'postcss.config.*',
  'tsconfig.*',
  '.prettierrc*',
  '.eslintrc*',
  'README.md',
  'server.js',
  'index.js',
  '.env.example'
)

# Resolve patterns at repo root
$paths = @()
$missing = @()
foreach ($p in $includePatterns) {
  $candidate = Join-Path $root $p
  $resolved  = Get-ChildItem -Path $candidate -Force -ErrorAction SilentlyContinue
  if ($resolved) { $paths += $resolved.FullName } else { $missing += $p }
}

# Warn if .env exists (we intentionally skip it)
if (Test-Path (Join-Path $root '.env')) {
  Write-Host "⚠️  .env detected. Skipping for safety. Add sanitized .env.example if needed." -ForegroundColor Yellow
}

# Optional: include 'dist' if present (vite build)
$distPath = Join-Path $root 'dist'
if (Test-Path $distPath) {
  Write-Host "ℹ️  'dist' found — including build artifacts." -ForegroundColor DarkCyan
  $paths += $distPath
}

# If nothing matched, show a quick diagnosis
if ($paths.Count -eq 0) {
  Write-Host "❌ No exportable files matched under $root" -ForegroundColor Red
  Write-Host "   Quick check:" -ForegroundColor DarkGray
  Write-Host "   - package.json present?  " (Test-Path (Join-Path $root 'package.json'))
  Write-Host "   - src folder present?    " (Test-Path (Join-Path $root 'src'))
  Write-Host "   - public folder present? " (Test-Path (Join-Path $root 'public'))
  exit 1
}

if (Test-Path $outFile) { Remove-Item -Force $outFile }

Compress-Archive -Path $paths -CompressionLevel Optimal -DestinationPath $outFile

$sizeMB = [Math]::Round((Get-Item $outFile).Length / 1MB, 2)

Write-Host "✅ Done! Exported to:" -ForegroundColor Green
Write-Host "   $outFile  ($sizeMB MB)"
if ($missing.Count -gt 0) {
  Write-Host "ℹ️  Not found at root (skipped): $($missing -join ', ')" -ForegroundColor DarkGray
}

Start-Process explorer.exe "/select,`"$outFile`""
Write-Host ""
Write-Host "➡️  Next: open a NEW chat in ChatGPT and upload the ZIP." -ForegroundColor Yellow
Write-Host "    Then say: 'Here's my MHC project - restore the correct landing page with the jigsaw head intro.'"
