# FRP Client Installer Builder
param(
    [string]$Version = "1.0.0"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Write-Host "========================================"
Write-Host "FRP Client Installer Builder v$Version"
Write-Host "========================================"
Write-Host ""

$ProjectRoot = $PSScriptRoot
$ISCC = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
$ISSFile = Join-Path $ProjectRoot "installer.iss"
$OutputDir = Join-Path $ProjectRoot "release"

if (-not (Test-Path $ISCC)) {
    Write-Host "Error: Inno Setup not found at $ISCC" -ForegroundColor Red
    pause
    exit 1
}

if (-not (Test-Path $ISSFile)) {
    Write-Host "Error: installer.iss not found" -ForegroundColor Red
    pause
    exit 1
}

Write-Host "[1/3] Building Flutter Release..."
Push-Location $ProjectRoot
flutter build windows --release
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Flutter build failed" -ForegroundColor Red
    Pop-Location
    pause
    exit 1
}
Pop-Location

Write-Host "[2/3] Copying frpc.exe..."
$BuildDir = Join-Path $ProjectRoot "build\windows\x64\runner\Release"
$FrpcSource = Join-Path $ProjectRoot "assets\frpc\windows\frpc.exe"
$FrpcDest = Join-Path $BuildDir "data\flutter_assets\assets\frpc\windows"
if (-not (Test-Path $FrpcDest)) {
    New-Item -ItemType Directory -Path $FrpcDest -Force | Out-Null
}
Copy-Item -Path $FrpcSource -Destination $FrpcDest -Force
Write-Host "  - frpc.exe copied"

Write-Host "[3/3] Creating installer..."
if (-not (Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

& $ISCC $ISSFile
if ($LASTEXITCODE -ne 0) {
    Write-Host "Error: Inno Setup compilation failed" -ForegroundColor Red
    pause
    exit 1
}

# 等待文件系统同步
Start-Sleep -Milliseconds 500

# 直接使用完整路径
$OutputExe = Join-Path $OutputDir "FRP客户端_v${Version}_安装包.exe"

if (Test-Path $OutputExe -PathType Leaf) {
    $hash = (Get-FileHash -Path $OutputExe -Algorithm SHA256).Hash
    $size = [math]::Round((Get-Item $OutputExe).Length / 1MB, 2)
    
    Write-Host ""
    Write-Host "Build completed!" -ForegroundColor Green
    Write-Host "Output: $OutputExe" -ForegroundColor Cyan
    Write-Host "Size: $size MB" -ForegroundColor Cyan
    Write-Host "SHA256: $hash" -ForegroundColor Cyan
    
    $hashFile = Join-Path $OutputDir "FRP客户端_v${Version}_安装包.exe.sha256"
    "$hash  FRP客户端_v${Version}_安装包.exe" | Out-File -FilePath $hashFile -Encoding UTF8
} else {
    Write-Host "Warning: Could not access output file" -ForegroundColor Yellow
    Write-Host "Expected: $OutputExe" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Files in release directory:" -ForegroundColor Yellow
    Get-ChildItem -Path $OutputDir | ForEach-Object { 
        Write-Host "  - $($_.Name) ($([math]::Round($_.Length / 1MB, 2)) MB)" -ForegroundColor Cyan 
    }
}

Write-Host ""
pause
