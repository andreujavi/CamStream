==========================================================Script PowerShell para empaquetar CamStream Pro en PC (EXE)usando Electron y electron-builder==========================================================$ErrorActionPreference = "Stop"Write-Host "" -ForegroundColor Cyan
Write-Host " Empaquetando CamStream Pro para Windows (.exe)" -ForegroundColor Cyan
Write-Host "" -ForegroundColor Cyan
Write-Host ""Write-Host "1) Comprobando archivos base..." -ForegroundColor Cyan
if (-not (Test-Path "index.html") -and (Test-Path "www\index.html")) {
Copy-Item -Path "www\index.html" -Destination "index.html" -Force
}if (-not (Test-Path "index.html")) {
Write-Host "ERROR: No se encontro index.html en esta carpeta." -ForegroundColor Red
Write-Host "Asegurate de estar en C:\camstream y tener index.html ahi." -ForegroundColor Yellow
exit 1
}if (-not (Test-Path "electron-main.js")) {
Write-Host "ERROR: No se encontro electron-main.js en esta carpeta." -ForegroundColor Red
exit 1
}Write-Host "2) Comprobando Node.js y package.json..." -ForegroundColor Cyan
if (-not (Test-Path "package.json")) {
npm init -y
}Write-Host "3) Configurando package.json para Electron..." -ForegroundColor Cyan
$pkg = Get-Content "package.json" -Raw | ConvertFrom-Json
$pkg.name = "camstream-pro"
$pkg.main = "electron-main.js"
if (-not $pkg.scripts) {$pkg | Add-Member -MemberType NoteProperty -Name "scripts" -Value (@{})
}
$pkg.scripts | Add-Member -MemberType NoteProperty -Name "start" -Value "electron ." -Force
$pkg.scripts | Add-Member -MemberType NoteProperty -Name "build:pc" -Value "electron-builder --win" -Force$buildConfig = @{
appId = "com.camstream.pro"
productName = "CamStream Pro"
files = @("index.html", "manifest.json", "electron-main.js", "icon.png")
win = @{
target = "nsis"
}
}
if (Test-Path "icon.png") {
$buildConfig.win.icon = "icon.png"
Write-Host "   Se usara icon.png como icono del ejecutable." -ForegroundColor Green
}$pkg | Add-Member -MemberType NoteProperty -Name "build" -Value $buildConfig -Force$pkg | ConvertTo-Json -Depth 10 | Set-Content "package.json" -Encoding UTF8Write-Host "4) Instalando Electron y electron-builder (puede tardar unos minutos)..." -ForegroundColor Cyan
npm install --save-dev electron electron-builderWrite-Host "5) Compilando ejecutable (.exe) para Windows..." -ForegroundColor Cyan
npm run build:pcWrite-Host ""
Write-Host "" -ForegroundColor Green
Write-Host " LISTO! El instalador .exe se ha generado en la carpeta:" -ForegroundColor Green
Write-Host "   .\dist" -ForegroundColor White
Write-Host "" -ForegroundColor Green
