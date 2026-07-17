# SetupSensorNetwork.ps1
# This script configures a secondary link-local IP on the Ethernet interface to connect to the Ouster LiDAR.

$interfaceName = "Ethernet"
$sensorIP = "169.254.224.225"
$computerIP = "169.254.1.10"

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "      OUSTER SENSOR ETHERNET CONNECT        " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# 1. Verify interface exists
$iface = Get-NetIPInterface -InterfaceAlias $interfaceName -AddressFamily IPv4 -ErrorAction SilentlyContinue
if (-not $iface) {
    Write-Host "[ERROR] Could not find an Ethernet interface named '$interfaceName'." -ForegroundColor Red
    Write-Host "Available IPv4 interfaces:" -ForegroundColor Yellow
    Get-NetIPInterface -AddressFamily IPv4 | Select-Object InterfaceAlias, InterfaceIndex, DHCP | Format-Table
    Write-Host "Press any key to exit..."
    [void]$Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit
}

Write-Host "[INFO] Found interface '$interfaceName' (Index: $($iface.InterfaceIndex))" -ForegroundColor Green

# 2. Check if a link-local (169.254.x.x) address already exists
$existing = Get-NetIPAddress -InterfaceIndex $iface.InterfaceIndex -AddressFamily IPv4 | Where-Object { $_.IPAddress -like "169.254.*" }
if ($existing) {
    Write-Host "[INFO] Interface already has a link-local IP configured: $($existing.IPAddress)" -ForegroundColor Green
} else {
    Write-Host "[INFO] Adding secondary link-local IP $computerIP to interface..." -ForegroundColor Yellow
    try {
        New-NetIPAddress -InterfaceIndex $iface.InterfaceIndex -IPAddress $computerIP -PrefixLength 16 -Confirm:$false -ErrorAction Stop | Out-Null
        Write-Host "[SUCCESS] Added IP $computerIP (Subnet Mask: 255.255.0.0)" -ForegroundColor Green
    } catch {
        Write-Host "[ERROR] Failed to configure IP address: $_" -ForegroundColor Red
        Write-Host "Press any key to exit..."
        [void]$Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        exit
    }
}

# 3. Open the sensor HTTP page
Write-Host "[INFO] Opening sensor dashboard at http://$sensorIP/..." -ForegroundColor Green
Start-Process "http://$sensorIP/"

Write-Host "[SUCCESS] Completed! You can close this window." -ForegroundColor Green
Start-Sleep -Seconds 3
