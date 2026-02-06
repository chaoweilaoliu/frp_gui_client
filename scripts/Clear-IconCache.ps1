# Clear Windows Icon Cache
Write-Host "Clearing Windows icon cache..." -ForegroundColor Cyan

# 停止 Windows Explorer
Write-Host "Stopping Windows Explorer..." -ForegroundColor Yellow
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# 删除图标缓存文件
$iconCachePath = "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
$cacheFiles = @(
    "iconcache_*.db",
    "thumbcache_*.db"
)

foreach ($pattern in $cacheFiles) {
    $files = Get-ChildItem -Path $iconCachePath -Filter $pattern -ErrorAction SilentlyContinue
    foreach ($file in $files) {
        try {
            Remove-Item -Path $file.FullName -Force
            Write-Host "Deleted: $($file.Name)" -ForegroundColor Green
        } catch {
            Write-Host "Failed to delete: $($file.Name)" -ForegroundColor Red
        }
    }
}

# 重启 Windows Explorer
Write-Host "Restarting Windows Explorer..." -ForegroundColor Yellow
Start-Process explorer.exe

Write-Host ""
Write-Host "Icon cache cleared!" -ForegroundColor Green
Write-Host "Please rebuild the installer now." -ForegroundColor Cyan
