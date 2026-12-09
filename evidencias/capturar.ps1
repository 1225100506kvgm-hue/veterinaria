# Corre cada ronda (rojo y verde) y toma la captura de la ventana donde se ejecuta.
param([string]$solo)  # opcional: repetir una sola ronda, ej. 04_rojo
$ErrorActionPreference = 'Stop'

# Desactivado: copiaba el codigo de las rondas 1 a 9 encima del actual.
Write-Host 'Este script ya no se usa. Para las rondas nuevas corre capturar_nuevas.bat'
exit
$evid = $PSScriptRoot
$proy = Split-Path $evid -Parent
Set-Location $proy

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

if (@('android','ios','web','windows') | Where-Object { -not (Test-Path $_) }) {
  flutter create --platforms=android,ios,web,windows --project-name veterinaria . | Out-Null
  if (Test-Path 'test\widget_test.dart') { Remove-Item 'test\widget_test.dart' }
}
flutter pub get

Write-Host ""
Write-Host "Maximiza VS Code, cierra el panel de Chat, no pongas el mouse en la barra de tareas, deja la terminal a media pantalla, presiona ENTER y no cambies de ventana (tarda unos minutos)."
[void](Read-Host)
$ventana = [Win]::GetForegroundWindow()
$resumen = @()
if (-not (Test-Path (Join-Path $evid 'rondas'))) {
  Expand-Archive (Join-Path $evid 'rondas.zip') -DestinationPath $evid
}
$rondas = Get-ChildItem (Join-Path $evid 'rondas') -Directory | Sort-Object Name

$n = 0
$anterior = @()
try {
  foreach ($r in $rondas) {
    if ($solo -and $r.Name -ne $solo) { $n++; continue }
    Copy-Item (Join-Path $r.FullName 'servicio_veterinaria.dart.txt') 'lib\logica\servicio_veterinaria.dart' -Force
    Copy-Item (Join-Path $r.FullName 'servicio_veterinaria_test.dart.txt') 'test\servicio_veterinaria_test.dart' -Force
    # fecha nueva para que Flutter no use la compilacion anterior
    (Get-Item 'lib\logica\servicio_veterinaria.dart').LastWriteTime = Get-Date
    (Get-Item 'test\servicio_veterinaria_test.dart').LastWriteTime = Get-Date

    # abre en el editor lo nuevo de la ronda: la prueba en rojo, el codigo en verde
    $esRojo = $r.Name -like '*rojo'
    $actual = @(Get-Content 'lib\logica\servicio_veterinaria.dart')
    if ($env:TERM_PROGRAM -eq 'vscode') {
      if ($esRojo -or $r.Name -like '*integracion') {
        $num = [int]$r.Name.Substring(0, 2)
        $patron = if ($num -eq 10) { "test\('Integracion" } else { "test\('R$($num):" }
        $linea = (Select-String -Path 'test\servicio_veterinaria_test.dart' -Pattern $patron | Select-Object -First 1).LineNumber
        code -r -g "test\servicio_veterinaria_test.dart:$linea"
      } else {
        $i = 0
        while ($i -lt $anterior.Count -and $i -lt $actual.Count -and $anterior[$i] -ceq $actual[$i]) { $i++ }
        code -r -g "lib\logica\servicio_veterinaria.dart:$($i + 1)"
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
    $ancho = $rc.Right - $rc.Left
    $alto = $rc.Bottom - $rc.Top
    $img = New-Object System.Drawing.Bitmap $ancho, $alto
    $g = [System.Drawing.Graphics]::FromImage($img)
    $g.CopyFromScreen($rc.Left, $rc.Top, 0, 0, $img.Size)
    $archivo = if ($n -eq 0) { 'image.png' } else { "image-$n.png" }
    $img.Save((Join-Path $proy $archivo), [System.Drawing.Imaging.ImageFormat]::Png)
    $n++
    $g.Dispose(); $img.Dispose()
  }
}
finally {
  $final = Join-Path $evid 'rondas\10_integracion'
  Copy-Item (Join-Path $final 'servicio_veterinaria.dart.txt') 'lib\logica\servicio_veterinaria.dart' -Force
  Copy-Item (Join-Path $final 'servicio_veterinaria_test.dart.txt') 'test\servicio_veterinaria_test.dart' -Force
}

if (-not $solo) { $resumen | Set-Content (Join-Path $evid 'resultados.txt') }
Write-Host ""
$resumen | ForEach-Object { Write-Host $_ }
Write-Host "Listo. Las capturas estan en la raiz del proyecto (image.png, image-1.png, ...)."
