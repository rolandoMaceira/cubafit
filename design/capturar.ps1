# Captura las pantallas del diseño como PNG en design/referencias/.
# Uso: .\design\capturar.ps1            (todas)
#      .\design\capturar.ps1 Main Plato (solo esas)
param([string[]]$Pantallas)

$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$base = Join-Path $PSScriptRoot 'pantallas'
$out = Join-Path $PSScriptRoot 'referencias'
New-Item -ItemType Directory -Force $out | Out-Null

if (-not $Pantallas) {
  $Pantallas = Get-ChildItem $base -Filter *.dc.html | ForEach-Object { $_.Name -replace '\.dc\.html$', '' }
}

foreach ($p in $Pantallas) {
  $url = 'file:///' + ((Join-Path $base "$p.dc.html") -replace '\\', '/')
  $png = Join-Path $out "$p.png"
  Start-Process -FilePath $edge -Wait -WindowStyle Hidden -ArgumentList @(
    '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=2',
    '--window-size=390,844', '--virtual-time-budget=4000', '--allow-file-access-from-files',
    "--screenshot=`"$png`"", $url)
  Write-Output "$p -> $png"
}
