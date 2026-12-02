<#
.SYNOPSIS
  Resize + convert images under static/images (or a given path) to .webp
  before committing, to keep raw screenshots out of git history.

.USAGE
  .\scripts\optimize-images.ps1
  .\scripts\optimize-images.ps1 -Path static/images/htb-lame
  .\scripts\optimize-images.ps1 -MaxWidth 1600 -Quality 85
  .\scripts\optimize-images.ps1 -KeepOriginal
#>

param(
    [string]$Path = "static/images",
    [int]$MaxWidth = 1400,
    [int]$Quality = 82,
    [switch]$KeepOriginal
)

$magick = Get-Command magick -ErrorAction SilentlyContinue
if (-not $magick) {
    $fallback = Get-ChildItem "C:\Program Files" -Filter "magick.exe" -Recurse -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty FullName
    if (-not $fallback) {
        Write-Error "ImageMagick (magick.exe) not found. Install it first: winget install ImageMagick.ImageMagick"
        exit 1
    }
    $magick = $fallback
} else {
    $magick = $magick.Source
}

if (-not (Test-Path $Path)) {
    Write-Error "Path not found: $Path"
    exit 1
}

if (Test-Path $Path -PathType Leaf) {
    $images = Get-Item $Path
} else {
    $images = Get-ChildItem -Path $Path -Recurse -Include *.png, *.jpg, *.jpeg -File
}

if ($images.Count -eq 0) {
    Write-Output "No .png/.jpg/.jpeg files found under '$Path'."
    exit 0
}

foreach ($img in $images) {
    $webpPath = [System.IO.Path]::ChangeExtension($img.FullName, "webp")

    if ((Test-Path $webpPath) -and ((Get-Item $webpPath).LastWriteTime -ge $img.LastWriteTime)) {
        continue
    }

    & $magick $img.FullName -auto-orient -resize "${MaxWidth}x>" -quality $Quality $webpPath

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Failed to convert: $($img.FullName)"
        continue
    }

    $before = [math]::Round($img.Length / 1KB, 1)
    $after  = [math]::Round((Get-Item $webpPath).Length / 1KB, 1)
    Write-Output "$($img.Name) -> $(Split-Path $webpPath -Leaf)  (${before}KB -> ${after}KB)"

    if (-not $KeepOriginal) {
        Remove-Item $img.FullName -Force
    }
}

Write-Output ""
Write-Output "Done. Remember to update image references in your .md files to the .webp filenames."
