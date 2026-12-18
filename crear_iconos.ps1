param(
    [string]$Archivo = ""
)

$ErrorActionPreference = "Stop"
$raiz = Get-Location

if ($Archivo -and (Test-Path $Archivo)) {
    $origen = (Resolve-Path $Archivo).Path
} elseif (Test-Path (Join-Path $raiz "icono.png")) {
    $origen = (Resolve-Path (Join-Path $raiz "icono.png")).Path
} elseif (Test-Path (Join-Path $raiz "icono.jpg")) {
    $origen = (Resolve-Path (Join-Path $raiz "icono.jpg")).Path
} elseif (Test-Path (Join-Path $raiz "icon.png")) {
    $origen = (Resolve-Path (Join-Path $raiz "icon.png")).Path
} else {
    Write-Host "ERROR: No se encontro icono.png ni icono.jpg en $raiz" -ForegroundColor Red
    exit 1
}

Write-Host "Usando imagen propia: $origen" -ForegroundColor Cyan

Add-Type -AssemblyName System.Drawing

function Generar-Png {
    param([string]$Entrada, [string]$Salida, [int]$Tamano)
    $carpeta = Split-Path -Parent $Salida
    if (-not (Test-Path $carpeta)) {
        New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
    }
    $img = [System.Drawing.Image]::FromFile($Entrada)
    $bmp = New-Object System.Drawing.Bitmap($Tamano, $Tamano)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($img, 0, 0, $Tamano, $Tamano)
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
    $img.Dispose()
    [System.IO.File]::WriteAllBytes($Salida, $ms.ToArray())
    $ms.Dispose()
    Write-Host "  [OK] $Salida ($Tamano x $Tamano px)" -ForegroundColor Green
}

Generar-Png -Entrada $origen -Salida (Join-Path $raiz "build\icon.png") -Tamano 512
Generar-Png -Entrada $origen -Salida (Join-Path $raiz "resources\icon.png") -Tamano 1024
Generar-Png -Entrada $origen -Salida (Join-Path $raiz "icon-192.png") -Tamano 192
Generar-Png -Entrada $origen -Salida (Join-Path $raiz "icon-512.png") -Tamano 512

if (Test-Path (Join-Path $raiz "android")) {
    Write-Host "Generando iconos mipmap-* para la APK..." -ForegroundColor Cyan
    npm install --save-dev @capacitor/assets
    npx capacitor-assets generate --android
    npx cap sync android
}

Write-Host "LISTO! Todos los iconos PNG validos han sido generados." -ForegroundColor Green
