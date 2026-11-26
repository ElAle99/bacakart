param([string]$Godot = 'C:\Users\Eliel Alegria\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe')
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
New-Item -ItemType Directory -Path (Join-Path $projectRoot 'build') -Force | Out-Null
& $Godot --headless --path $projectRoot --export-release 'Windows Desktop' (Join-Path $projectRoot 'build/BacaKart_Magico.exe')
if ($LASTEXITCODE -ne 0) { throw 'La exportación falló.' }
Copy-Item -LiteralPath (Join-Path $projectRoot 'LICENSE.md') -Destination (Join-Path $projectRoot 'build/LICENSE.md')
Copy-Item -LiteralPath (Join-Path $projectRoot 'README.md') -Destination (Join-Path $projectRoot 'build/LEEME.md')
