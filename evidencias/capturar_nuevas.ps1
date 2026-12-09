# Corre las rondas nuevas (rojo y verde) y toma la captura de la ventana donde se ejecuta.
param([string]$solo)  # opcional: repetir una sola ronda, ej. 11_rojo
$ErrorActionPreference = 'Stop'
$evid = $PSScriptRoot
$proy = Split-Path $evid -Parent
Set-Location $proy

$servicio = 'lib\logica\servicio_veterinaria.dart'
$prueba = 'test\administracion_veterinario_test.dart'
$resp = Join-Path $evid 'respaldo'

function Restaurar {
  if (Test-Path (Join-Path $resp 'prueba.txt')) {
    Copy-Item (Join-Path $resp 'servicio.txt') $servicio -Force
    Copy-Item (Join-Path $resp 'prueba.txt') $prueba -Force
    (Get-Item $servicio).LastWriteTime = Get-Date
    (Get-Item $prueba).LastWriteTime = Get-Date
    Remove-Item $resp -Recurse -Force
  }
}

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public struct RECT { public int Left, Top, Right, Bottom; }
public static class Win {
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
[void][Win]::SetProcessDPIAware()

# si una corrida anterior se corto a la mitad, primero regresa tu codigo
Restaurar
flutter pub get

$rondas = Join-Path $env:TEMP 'veterinaria_nuevas'
if (Test-Path $rondas) { Remove-Item $rondas -Recurse -Force }
Expand-Archive (Join-Path $evid 'nuevas.zip') -DestinationPath $rondas

Write-Host ""
Write-Host "Maximiza VS Code, cierra el Chat, deja la terminal a media pantalla, presiona ENTER y no cambies de ventana (tarda unos minutos)."
[void](Read-Host)
$ventana = [Win]::GetForegroundWindow()

New-Item -ItemType Directory $resp -Force | Out-Null
Copy-Item $servicio (Join-Path $resp 'servicio.txt') -Force
Copy-Item $prueba (Join-Path $resp 'prueba.txt') -Force

$resumen = @()
$n = 20
$anterior = @(Get-Content $servicio)
try {
  foreach ($r in (Get-ChildItem $rondas -Directory | Sort-Object Name)) {
    if ($solo -and $r.Name -ne $solo) { $n++; continue }
    Copy-Item (Join-Path $r.FullName 'servicio.txt') $servicio -Force
    Copy-Item (Join-Path $r.FullName 'prueba.txt') $prueba -Force
    # fecha nueva para que Flutter no use la compilacion anterior
    (Get-Item $servicio).LastWriteTime = Get-Date
    (Get-Item $prueba).LastWriteTime = Get-Date

    # abre en el editor lo nuevo de la ronda: la prueba en rojo, el codigo en verde
    $esRojo = $r.Name -like '*rojo'
    $actual = @(Get-Content $servicio)
    if ($env:TERM_PROGRAM -eq 'vscode') {
      if ($esRojo) {
        $num = $r.Name.Substring(0, 2)
        $linea = (Select-String -Path $prueba -Pattern "test\('R$($num):" | Select-Object -First 1).LineNumber
        code -r -g "${prueba}:$linea"
      } else {
        $i = 0
        while ($i -lt $anterior.Count -and $i -lt $actual.Count -and $anterior[$i] -ceq $actual[$i]) { $i++ }
        code -r -g "${servicio}:$($i + 1)"
      }
      Start-Sleep -Seconds 2
    }
    $anterior = $actual

    Clear-Host
    Write-Host "flutter test" -ForegroundColor Yellow
    flutter --color test
    $codigo = $LASTEXITCODE
    if ($codigo -ne 0) { $estado = 'ROJO' } else { $estado = 'VERDE' }
    $ok = ($esRojo -and $codigo -ne 0) -or (-not $esRojo -and $codigo -eq 0)
    $resumen += "$($r.Name): $estado" + $(if ($ok) { '' } else { '  <-- NO ERA LO ESPERADO' })

    Start-Sleep -Seconds 2
    while ([Win]::GetForegroundWindow() -ne $ventana) {
      [Console]::Beep()
      Start-Sleep -Seconds 2
    }
    $rc = New-Object RECT
    [void][Win]::GetWindowRect($ventana, [ref]$rc)
    $img = New-Object System.Drawing.Bitmap ($rc.Right - $rc.Left), ($rc.Bottom - $rc.Top)
    $g = [System.Drawing.Graphics]::FromImage($img)
    $g.CopyFromScreen($rc.Left, $rc.Top, 0, 0, $img.Size)
    $img.Save((Join-Path $proy "image-$n.png"), [System.Drawing.Imaging.ImageFormat]::Png)
    $n++
    $g.Dispose(); $img.Dispose()
  }
}
finally {
  Restaurar
}

if (-not $solo) { $resumen | Set-Content (Join-Path $evid 'resultados_nuevas.txt') }
Write-Host ""
$resumen | ForEach-Object { Write-Host $_ }
Write-Host "Listo. Tu codigo quedo como estaba."
