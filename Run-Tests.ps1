# FRP GUI Client - Test Script
# Run unit and integration tests

# Change to script directory
Set-Location $PSScriptRoot

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  FRP GUI Client - Test Script" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check Flutter installation
Write-Host "[1/4] Checking Flutter environment..." -ForegroundColor Yellow
$flutterVersion = flutter --version 2>&1 | Select-String "Flutter"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Flutter not found, please install Flutter SDK first" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "Flutter installed" -ForegroundColor Green
Write-Host ""

# Get dependencies
Write-Host "[2/4] Getting dependencies..." -ForegroundColor Yellow
flutter pub get
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Failed to get dependencies" -ForegroundColor Red
    pause
    exit 1
}
Write-Host "Dependencies installed successfully" -ForegroundColor Green
Write-Host ""

# Run tests
Write-Host "[3/4] Running tests..." -ForegroundColor Yellow
flutter test --coverage
$testResult = $LASTEXITCODE

Write-Host ""
if ($testResult -eq 0) {
    Write-Host "[4/4] Tests passed!" -ForegroundColor Green
} else {
    Write-Host "[4/4] Tests failed" -ForegroundColor Red
}

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
if ($testResult -eq 0) {
    Write-Host "  All tests passed" -ForegroundColor Green
} else {
    Write-Host "  Some tests failed, please check output" -ForegroundColor Red
}
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

pause
exit $testResult
