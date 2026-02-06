# PNG to ICO Converter
param(
    [Parameter(Mandatory=$true)]
    [string]$PngPath,
    
    [string]$OutputPath = "windows\runner\resources\app_icon.ico"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $PngPath)) {
    Write-Host "Error: PNG file not found: $PngPath" -ForegroundColor Red
    exit 1
}

Write-Host "Converting PNG to ICO..." -ForegroundColor Cyan
Write-Host "Input: $PngPath"
Write-Host "Output: $OutputPath"
Write-Host ""

# 使用 .NET 进行转换
Add-Type -AssemblyName System.Drawing

try {
    $png = [System.Drawing.Image]::FromFile((Resolve-Path $PngPath))
    
    # 创建多尺寸 ICO（256, 128, 64, 48, 32, 16）
    $sizes = @(256, 128, 64, 48, 32, 16)
    $icon = New-Object System.Drawing.Icon -ArgumentList $png, 256, 256
    
    # 保存为 ICO
    $outputDir = Split-Path $OutputPath -Parent
    if (-not (Test-Path $outputDir)) {
        New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
    }
    
    $fs = [System.IO.File]::Create((Join-Path $PSScriptRoot $OutputPath))
    $icon.Save($fs)
    $fs.Close()
    
    $png.Dispose()
    $icon.Dispose()
    
    Write-Host "Conversion completed!" -ForegroundColor Green
    Write-Host "Icon saved to: $OutputPath"
    
} catch {
    Write-Host "Error during conversion: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Alternative: Use online converter" -ForegroundColor Yellow
    Write-Host "1. Visit: https://convertio.co/zh/png-ico/" -ForegroundColor Cyan
    Write-Host "2. Upload your PNG file" -ForegroundColor Cyan
    Write-Host "3. Select ICO format with multiple sizes (256x256, 128x128, 64x64, 48x48, 32x32, 16x16)" -ForegroundColor Cyan
    Write-Host "4. Download and save to: $OutputPath" -ForegroundColor Cyan
    exit 1
}
