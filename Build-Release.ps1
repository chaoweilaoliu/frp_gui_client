# FRP GUI Client - Build Release Script
# Build Windows release version

# Change to script directory
Set-Location $PSScriptRoot

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  FRP GUI Client - Build Release" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check Flutter installation
Write-Host "[1/5] Checking Flutter environment..." -ForegroundColor Yellow
$flutterVersion = flutter --version 2>&1 | Select-String "Flutter"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Flutter not found, please install Flutter SDK first" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "Flutter installed" -ForegroundColor Green
Write-Host ""

# Clean old build
Write-Host "[2/5] Cleaning old build..." -ForegroundColor Yellow
flutter clean
flutter pub get
Write-Host "Clean completed" -ForegroundColor Green
Write-Host ""

# Build Windows release
Write-Host "[3/5] Building Windows release..." -ForegroundColor Yellow
flutter build windows --release
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Build failed" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "Build successful" -ForegroundColor Green
Write-Host ""

# Copy frpc binary
Write-Host "[4/5] Copying frpc binary..." -ForegroundColor Yellow
$buildDir = "build\windows\x64\runner\Release"
$frpcSource = "frp_0.65.0\frpc.exe"
$frpcDest = "$buildDir\frpc.exe"

if (Test-Path $frpcSource) {
    Copy-Item $frpcSource $frpcDest -Force
    Write-Host "frpc.exe copied to build directory" -ForegroundColor Green
} else {
    Write-Host "Warning: frpc.exe not found, please copy manually" -ForegroundColor Yellow
}
Write-Host ""

# Show build result
Write-Host "[5/5] Build completed!" -ForegroundColor Green
Write-Host ""
Write-Host "Build output directory: $buildDir" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next step: Run Build-Installer.ps1 to create installer" -ForegroundColor Yellow
Write-Host ""

pause
