# FRP GUI Client - Run Script
# Quick start application

# Change to script directory
Set-Location $PSScriptRoot

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  FRP GUI Client - Run Script" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check Flutter installation
Write-Host "[1/3] Checking Flutter environment..." -ForegroundColor Yellow
$flutterVersion = flutter --version 2>&1 | Select-String "Flutter"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Flutter not found, please install Flutter SDK first" -ForegroundColor Red
    Write-Host "Visit: https://flutter.dev/docs/get-started/install" -ForegroundColor Yellow
    pause
    exit 1
}
Write-Host "Flutter installed: $flutterVersion" -ForegroundColor Green
Write-Host ""

# Get dependencies
Write-Host "[2/3] Getting dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Failed to get dependencies" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "Dependencies installed successfully" -ForegroundColor Green
Write-Host ""

# Run application
Write-Host "[3/3] Starting application..." -ForegroundColor Yellow
Write-Host "Tip: Press Ctrl+C to stop" -ForegroundColor Cyan
Write-Host ""
flutter run -d windows

Write-Host ""
Write-Host "Application exited" -ForegroundColor Yellow
pause
