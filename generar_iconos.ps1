param(
    [string]$Origen = "icon.png"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $Origen)) {
    $candidato = Get-ChildItem -File | Where-Object { $_.Extension -match '^\.(png|jpg|jpeg|bmp)$' } | Select-Object -First 1
    if ($candidato) {
        $Origen = $candidato.Name
        Write-Host "No se encontro 'icon.png', usando '$Origen'..." -ForegroundColor Yellow
    } else {
        Write-Host "ERROR: No hay ninguna imagen (.png, .jpg, .jpeg, .bmp) en C:\camstream." -ForegroundColor Red
        exit 1
    }
}

$rutaOrigen = (Resolve-Path $Origen).Path
Write-Host "Procesando imagen origen: $rutaOrigen" -ForegroundColor Cyan

Add-Type -AssemblyName System.Drawing

function Guardar-PngValido {
    param(
        [string]$InputPath,
        [string]$OutputPath,
        [int]$Size
    )
    $dir = Split-Path -Parent $OutputPath
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }

    $img = [System.Drawing.Image]::FromFile($InputPath)
    $bmp = New-Object System.Drawing.Bitmap($Size, $Size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)
    $g.DrawImage($img, 0, 0, $Size, $Size)

    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)

    $g.Dispose()
    $bmp.Dispose()
    $img.Dispose()

    [System.IO.File]::WriteAllBytes($OutputPath, $ms.ToArray())
    $ms.Dispose()
    Write-Host "  [OK] Generado: $OutputPath ($Size x $Size px)" -ForegroundColor Green
}

Guardar-PngValido -InputPath $rutaOrigen -OutputPath (Join-Path (Get-Location) "build\icon.png") -Size 512
Guardar-PngValido -InputPath $rutaOrigen -OutputPath (Join-Path (Get-Location) "resources\icon.png") -Size 1024
Guardar-PngValido -InputPath $rutaOrigen -OutputPath (Join-Path (Get-Location) "icon-192.png") -Size 192
Guardar-PngValido -InputPath $rutaOrigen -OutputPath (Join-Path (Get-Location) "icon-512.png") -Size 512

if (Test-Path "android") {
    Write-Host "Generando todos los tamanos de iconos para la APK (Android)..." -ForegroundColor Cyan
    npm install --save-dev @capacitor/assets
    npx capacitor-assets generate --android
    npx cap sync android
    Write-Host "  [OK] Iconos de Android generados y sincronizados." -ForegroundColor Green
}

Write-Host "LISTO! Iconos generados para PC (build\icon.png), APK (resources\icon.png) y Web." -ForegroundColor Green
