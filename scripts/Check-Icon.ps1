# Check ICO file sizes
param(
    [string]$IconPath = "windows\runner\resources\app_icon.ico"
)

if (-not (Test-Path $IconPath)) {
    Write-Host "Error: Icon file not found: $IconPath" -ForegroundColor Red
    exit 1
}

Write-Host "Checking icon file: $IconPath" -ForegroundColor Cyan
Write-Host ""

$iconFile = Get-Item $IconPath
Write-Host "File size: $([math]::Round($iconFile.Length / 1KB, 2)) KB" -ForegroundColor Yellow
Write-Host ""

# 使用 .NET 读取 ICO 文件
Add-Type -AssemblyName System.Drawing

try {
    $icon = [System.Drawing.Icon]::new($IconPath)
    
    Write-Host "Icon information:" -ForegroundColor Green
    Write-Host "  Width: $($icon.Width)px"
    Write-Host "  Height: $($icon.Height)px"
    Write-Host ""
    
    # 读取 ICO 文件的所有帧
    $bytes = [System.IO.File]::ReadAllBytes((Resolve-Path $IconPath))
    
    # ICO 文件头：前 6 字节
    # 0-1: 保留 (0)
    # 2-3: 类型 (1=ICO)
    # 4-5: 图像数量
    
    if ($bytes.Length -lt 6) {
        Write-Host "Error: Invalid ICO file" -ForegroundColor Red
        exit 1
    }
    
    $imageCount = [BitConverter]::ToUInt16($bytes, 4)
    Write-Host "Number of images in ICO: $imageCount" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "Image sizes:" -ForegroundColor Cyan
    
    # 每个图像目录条目 16 字节
    for ($i = 0; $i -lt $imageCount; $i++) {
        $offset = 6 + ($i * 16)
        
        $width = $bytes[$offset]
        $height = $bytes[$offset + 1]
        $colorCount = $bytes[$offset + 2]
        $bpp = [BitConverter]::ToUInt16($bytes, $offset + 6)
        $size = [BitConverter]::ToUInt32($bytes, $offset + 8)
        
        # 0 表示 256
        if ($width -eq 0) { $width = 256 }
        if ($height -eq 0) { $height = 256 }
        
        Write-Host "  [$($i+1)] ${width}x${height} - $bpp bpp - $([math]::Round($size / 1KB, 2)) KB"
    }
    
    Write-Host ""
    
    # 检查必需的尺寸
    $requiredSizes = @(16, 32, 48, 64, 128, 256)
    $missingSizes = @()
    
    for ($i = 0; $i -lt $imageCount; $i++) {
        $offset = 6 + ($i * 16)
        $width = $bytes[$offset]
        if ($width -eq 0) { $width = 256 }
        
        $requiredSizes = $requiredSizes | Where-Object { $_ -ne $width }
    }
    
    if ($requiredSizes.Count -gt 0) {
        Write-Host "Warning: Missing recommended sizes:" -ForegroundColor Yellow
        foreach ($size in $requiredSizes) {
            Write-Host "  - ${size}x${size}" -ForegroundColor Yellow
        }
        Write-Host ""
        Write-Host "Recommendation: Include sizes 16, 32, 48, 64, 128, 256 for best compatibility" -ForegroundColor Cyan
    } else {
        Write-Host "All recommended sizes present!" -ForegroundColor Green
    }
    
    $icon.Dispose()
    
} catch {
    Write-Host "Error reading icon: $_" -ForegroundColor Red
    exit 1
}
