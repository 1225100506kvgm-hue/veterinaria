# Prende un emulador de Android (si no hay uno prendido) y corre la app.
Set-Location $PSScriptRoot

$sdk = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk", "$env:USERPROFILE\.android\Sdk") |
  Where-Object { $_ -and (Test-Path "$_\platform-tools\adb.exe") } | Select-Object -First 1
if (-not $sdk) { Write-Host "No encontre el SDK de Android. Corre: flutter doctor"; exit 1 }
$adb = "$sdk\platform-tools\adb.exe"
$emulador = "$sdk\emulator\emulator.exe"
$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk
flutter config --android-sdk "$sdk"

if (@('android','ios','web','windows') | Where-Object { -not (Test-Path $_) }) {
  flutter create --platforms=android,ios,web,windows --project-name veterinaria .
  if (Test-Path 'test\widget_test.dart') { Remove-Item 'test\widget_test.dart' }
}
flutter pub get

function Buscar-Emulador {
  & $adb devices | Select-String '^(emulator-\d+)\s+device' |
    ForEach-Object { $_.Matches[0].Groups[1].Value } | Select-Object -First 1
}

$id = Buscar-Emulador
if (-not $id) {
  $avd = & $emulador -list-avds | Where-Object { $_ -and $_ -notmatch '\s' } | Select-Object -First 1
  if (-not $avd) {
    $abi = Get-ChildItem "$sdk\system-images\*\*\*" -Directory | Select-Object -First 1
    if (-not $abi) { Write-Host "No hay imagen de Android en el SDK."; exit 1 }
    $imagen = 'system-images;' + $abi.Parent.Parent.Name + ';' + $abi.Parent.Name + ';' + $abi.Name
    Write-Host "No hay emuladores, creando uno con $imagen ..."
    'no' | & "$sdk\cmdline-tools\latest\bin\avdmanager.bat" create avd -n veterinaria -k $imagen -d pixel_5
    $avd = & $emulador -list-avds | Where-Object { $_ -eq 'veterinaria' }
    if (-not $avd) { Write-Host "No se pudo crear el emulador, manda una foto de esta ventana."; exit 1 }
  }
  Write-Host "Prendiendo el emulador $avd ..."
  Start-Process $emulador -ArgumentList '-avd', $avd

  $limite = (Get-Date).AddMinutes(5)
  do {
    Start-Sleep -Seconds 5
    $id = Buscar-Emulador
    $listo = if ($id) { "$(& $adb -s $id shell getprop sys.boot_completed)".Trim() } else { '' }
  } while ($listo -ne '1' -and (Get-Date) -lt $limite)
  if ($listo -ne '1') { Write-Host "El emulador tardo demasiado en prender."; exit 1 }
}

flutter run -d $id
