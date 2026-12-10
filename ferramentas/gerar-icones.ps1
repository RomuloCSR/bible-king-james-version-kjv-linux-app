# King James Bible (KJV) - Linux app 1.0: makes the icon of this app from the icon of the KJV site
# (ui\imagens\icone.png, copied from bible-king-james-version-kjv\assets\imagens\icone.png, 256 x 256 px).
#   Linux: linux\bible-king-james-version-kjv.png (256 px, the same size as the model app) for the window and the menu.
# Run (in the repository folder): powershell -ExecutionPolicy Bypass -File ferramentas\gerar-icones.ps1
# Expected: the path of the icon and "256 x 256".
Add-Type -AssemblyName System.Drawing
$app = Split-Path -Parent $PSScriptRoot  # repository root
$origem = Join-Path $app 'ui\imagens\icone.png'
$destPng = Join-Path $app 'linux\bible-king-james-version-kjv.png'
New-Item -ItemType Directory -Force (Split-Path $destPng) | Out-Null
Copy-Item $origem $destPng -Force
$img = [Drawing.Image]::FromFile($destPng)
"$destPng"
"$($img.Width) x $($img.Height)"
$img.Dispose()
