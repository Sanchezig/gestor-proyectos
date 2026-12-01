# Deploy script for Gestor Proyectos to GitHub Pages
# Usage: .\deploy.ps1

$ErrorActionPreference = "Stop"
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$deployFiles = @(
	"index.html",
	"app.js",
	"config.js",
	"styles.css",
	"calendar.ico",
	"logo.png",
	"logo.svg",
	"deploy.ps1",
	".github/workflows/deploy-pages.yml"
)

Write-Host "🚀 Deploying Gestor Proyectos..." -ForegroundColor Cyan

# Versionar app.js, config.js y styles.css en index.html para que el navegador no use copias antiguas en caché
$version = Get-Date -Format "yyyyMMddHHmmss"
$indexPath = (Resolve-Path "index.html").Path
$html = [IO.File]::ReadAllText($indexPath)
$html = [regex]::Replace($html, '(src|href)="(app\.js|config\.js|styles\.css)(\?v=[^"]*)?"', "`$1=`"`$2?v=$version`"")
[IO.File]::WriteAllText($indexPath, $html, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "✓ Versión de recursos: $version" -ForegroundColor Green

# Sincronizar index.html → HTML legacy para mantener ambos alineados
Copy-Item "index.html" "PROD - Gestor Proyectos.html" -Force -ErrorAction Stop
Write-Host "✓ Sincronizado index.html → PROD - Gestor Proyectos.html" -ForegroundColor Green

# Commit only website files, leaving unrelated staged and unstaged changes untouched.
$commitMsg = "Deploy: $timestamp"
git commit -m $commitMsg --only -- $deployFiles
if ($LASTEXITCODE -ne 0) {
	throw "No se pudo crear el commit de despliegue (git exit code $LASTEXITCODE)."
}
Write-Host "✓ Committed: $commitMsg" -ForegroundColor Green

# Push to main
git push origin main
if ($LASTEXITCODE -ne 0) {
	throw "No se pudo subir el despliegue (git exit code $LASTEXITCODE)."
}
Write-Host "✓ Pushed to GitHub" -ForegroundColor Green

Write-Host ""
Write-Host "✅ Deployed successfully!" -ForegroundColor Cyan
Write-Host "🌐 Live at: https://sanchezig.github.io/gestor-proyectos/" -ForegroundColor Yellow
Write-Host ""
Write-Host "GitHub Pages deployment typically takes 1-3 minutes." -ForegroundColor Gray
